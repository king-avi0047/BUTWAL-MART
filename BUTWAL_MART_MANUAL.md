# Butwal Mart Application Usage & Management Manual

## 1. Project Overview

**Butwal Mart** is a full-stack e-commerce solution consisting of two main components:

- **Backend**: Built with Django (Python) & Django REST Framework, serving as the API and administrative core.
- **Mobile App**: Built with Flutter, providing the customer-facing mobile interface.

---

## 2. Prerequisites

Before running the application, ensure the following software is installed on your system:

- **Python 3.10+** (for the backend)
- **flutter SDK** (for the mobile app)
- **PostgreSQL** (Database server)
- **Git** (Version control)

## 3. Quick Start (Management Script)

We have included a helper script to simplify managing the project.
To use it, run the following command in the root directory:

```bash
./manage_project.sh
```

This interactive tool allows you to start servers, install dependencies, and manage the database without remembering verify specific commands.

---

## 4. Directory Structure

The project is organized into two primary directories:

- `/backend` - Contains the Django project source code.
  - `butwal_mart/` - Project configuration settings.
  - `store/` - Main application logic (products, orders, users).
  - `manage.py` - Command-line utility for administrative tasks.
- `/mobile` - Contains the Flutter application source code.
  - `lib/` - Dart source files.
  - `pubspec.yaml` - Flutter dependencies.

---

## 5. Backend Management (Django)

### Initial Setup

1. **Navigate to the backend folder**:

   ```bash
   cd backend
   ```

2. **Create & Activate Virtual Environment**:
   It is recommended to use a virtual environment to manage dependencies.

   ```bash
   python3 -m venv venv
   source venv/bin/activate
   ```

3. **Install Dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

### Database Configuration

1. Ensure your PostgreSQL server is running.
2. Create a database named `butwal_mart_db` (or as configured in `settings.py`).
3. Verify database credentials in `backend/butwal_mart/settings.py` match your local setup.

### Database initialization

Apply migrations to set up the database schema:

```bash
python manage.py makemigrations
python manage.py migrate
```

### Administrative Access

Create an admin user to access the Django built-in dashboard:

```bash
python manage.py createsuperuser
```

Follow the prompts to set a username and password.

### Running the Server

Start the development server:

```bash
python manage.py runserver
```

- The API will be available at: `http://127.0.0.1:8000/api/`
- The Admin Panel will be at: `http://127.0.0.1:8000/admin/`

---

## 6. Mobile App Management (Flutter)

### Initial Setup

1. **Navigate to the mobile folder**:

   ```bash
   cd mobile
   ```

2. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

### Running the App

1. **Launch an Emulator** or connect a physical device via USB (ensure USB Debugging is on).
2. **Run the application**:
   ```bash
   flutter run
   ```

### API Connection Note

- If running on an **Android Emulator**, use `10.0.2.2:8000` to access the localhost backend.
- If running on a **Physical Device**, ensure both device and computer are on the same Wi-Fi network, and use your computer's local IP address (e.g., `192.168.1.x:8000`) in the api service configuration.

---

## 7. Common Troubleshooting

### "Connection Refused" (Mobile App)

- Ensure the backend server is running (`python manage.py runserver`).
- Check the API URL in `mobile/lib/services/api_service.dart`.
  - Emulator: `http://10.0.2.2:8000/api/`
  - Physical Device: `http://<YOUR_LOCAL_IP>:8000/api/`

### "PostgreSQL connection failed" (Backend)

- Verify the PostgreSQL service is active (`sudo service postgresql status`).
- Check credentials in `settings.py` (name, user, password, port).

### Static Files Not Loading

- If images or styles are missing in the Admin panel, check `DEBUG = True` in settings or run:
  ```bash
  python manage.py collectstatic
  ```
