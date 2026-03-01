from rest_framework import serializers
from .models import Category, Product, Order, OrderItem
from django.db import transaction

class CategorySerializer(serializers.ModelSerializer):
    class Meta:
        model = Category
        fields = '__all__'

class ProductSerializer(serializers.ModelSerializer):
    category_name = serializers.CharField(source='category.name', read_only=True)

    class Meta:
        model = Product
        fields = '__all__'

class OrderItemSerializer(serializers.ModelSerializer):
    product = ProductSerializer(read_only=True)

    class Meta:
        model = OrderItem
        fields = ['product', 'quantity', 'price']

class OrderSerializer(serializers.ModelSerializer):
    items = OrderItemSerializer(many=True, read_only=True)
    cart_items = serializers.ListField(
        child=serializers.DictField(),
        write_only=True,
        help_text="List of items: [{'product_id': 1, 'quantity': 2}]"
    )

    class Meta:
        model = Order
        fields = '__all__'
        read_only_fields = ('total_amount', 'status')

    def create(self, validated_data):
        cart_items_data = validated_data.pop('cart_items')
        
        # 1. Calculate Total and Validate Stock
        total_amount = 0
        products_to_update = []
        order_items_to_create = []

        # We first check all items to ensure stock is sufficient before creating anything
        for item_data in cart_items_data:
            product_id = item_data.get('product_id')
            quantity = item_data.get('quantity', 1)
            
            try:
                product = Product.objects.get(id=product_id)
            except Product.DoesNotExist:
                raise serializers.ValidationError(f"Product with id {product_id} does not exist")

            if not product.is_active:
                raise serializers.ValidationError(f"Product {product.name} is not available")

            if product.stock < quantity:
                raise serializers.ValidationError(f"Insufficient stock for {product.name}. Only {product.stock} available.")

            total_amount += product.price * quantity
            
            # Prepare data for later save
            products_to_update.append((product, quantity))
            order_items_to_create.append({
                'product': product,
                'quantity': quantity,
                'price': product.price
            })

        # 2. Atomic Transaction: Create Order, Items, and Update Stock
        with transaction.atomic():
            order = Order.objects.create(total_amount=total_amount, **validated_data)
            
            for item in order_items_to_create:
                OrderItem.objects.create(order=order, **item)
            
            # Decrement stock
            for product, qty in products_to_update:
                product.stock -= qty
                product.save()

        return order
