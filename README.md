# Butwal Mart Full Stack Application

This project contains a **Django** backend and a **Flutter** mobile application.

## Prerequisites

- **Python 3.10+**
- **PostgreSQL** (running locally)
- **Flutter SDK**

## 1. Backend Setup (Django)

1.  Navigate to the backend directory:

    ```bash
    cd backend
    ```

2.  Create a virtual environment:

    ```bash
    python3 -m venv venv
    source venv/bin/activate  # On Windows: venv\Scripts\activate
    ```

3.  Install dependencies:

    ```bash
    pip install -r requirements.txt
    ```

4.  **Database Configuration**:
    - Ensure PostgreSQL is running.
    - Create a database named `butwal_mart_db`.
    - Update `butwal_mart/settings.py` with your database credentials (lines 60-68).

5.  Run Migrations:

    ```bash
    python manage.py makemigrations
    python manage.py migrate
    ```

6.  Create a Superuser (Admin):

    ```bash
    python manage.py createsuperuser
    ```

7.  Run the Server:

    ```bash
    python manage.py runserver
    ```

    - Admin Panel: http://127.0.0.1:8000/admin/
    - API Root: http://127.0.0.1:8000/api/

## 2. Mobile App Setup (Flutter)

1.  Navigate to the mobile directory:

    ```bash
    cd ../mobile
    ```

2.  Get dependencies:

    ```bash
    flutter pub get
    ```

3.  Run the app:
    ```bash
    flutter run
    ```

## Architecture

- **Backend**: Django REST Framework.
- **Database**: PostgreSQL.
- **Frontend**: Flutter (Mobile/Web).
- **Admin**: Built-in Django Admin Interface.
