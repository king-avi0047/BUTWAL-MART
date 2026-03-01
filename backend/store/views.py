from rest_framework import viewsets
from rest_framework.decorators import action
from rest_framework.response import Response
from django.db.models import Count, Q
from .models import Category, Product, Order, OrderItem
from .serializers import CategorySerializer, ProductSerializer, OrderSerializer

class CategoryViewSet(viewsets.ModelViewSet):
    queryset = Category.objects.all()
    serializer_class = CategorySerializer

class ProductViewSet(viewsets.ModelViewSet):
    queryset = Product.objects.filter(is_active=True)
    serializer_class = ProductSerializer
    search_fields = ['name', 'description']

    @action(detail=False, methods=['get'])
    def recommendations(self, request):
        email = request.query_params.get('email')
        
        # If email is provided, get categories from past orders
        if email:
            # 1. Categories frequently ordered by this user
            user_categories = OrderItem.objects.filter(
                order__customer_email=email
            ).values_list('product__category', flat=True).distinct()
            
            if user_categories:
                # 2. Products from those categories, excluding ones they've already ordered maybe?
                # Actually, let's keep it simple: top products in those categories they might like.
                recommended = Product.objects.filter(
                    is_active=True,
                    category__id__in=user_categories
                ).distinct().order_by('?')[:10] # Randomized for freshness
                
                if recommended.exists():
                    serializer = self.get_serializer(recommended, many=True)
                    return Response(serializer.data)

        # Fallback: Best deals or newest items
        fallback = Product.objects.filter(is_active=True).order_by('-discount_price', '-created_at')[:10]
        serializer = self.get_serializer(fallback, many=True)
        return Response(serializer.data)

class OrderViewSet(viewsets.ModelViewSet):
    serializer_class = OrderSerializer

    def get_queryset(self):
        queryset = Order.objects.all().order_by('-created_at')
        email = self.request.query_params.get('email')
        if email:
            queryset = queryset.filter(customer_email=email)
        return queryset
