#!/bin/bash

# management_script.sh
# Helper script to manage and execute Butwal Mart components

# ANSI Color Codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

PROJECT_ROOT=$(pwd)
BACKEND_DIR="$PROJECT_ROOT/backend"
MOBILE_DIR="$PROJECT_ROOT/mobile"

function get_local_ip() {
    hostname -I | awk '{print $1}'
}

function check_tools() {
    echo -e "${BLUE}Checking environment tools...${NC}"
    
    if ! command -v python3 &> /dev/null; then
        echo -e "${RED}[X] python3 could not be found.${NC}"
    else
        echo -e "${GREEN}[OK] python3 found.${NC}"
    fi

    if ! command -v flutter &> /dev/null; then
        echo -e "${YELLOW}[!] flutter not found (Mobile app commands may fail).${NC}"
    else
        echo -e "${GREEN}[OK] flutter found.${NC}"
    fi
    echo ""
}

function show_menu() {
    LOCAL_IP=$(get_local_ip)
    echo -e "${CYAN}========================================${NC}"
    echo -e "${CYAN}      BUTWAL MART MANAGEMENT TOOL       ${NC}"
    echo -e "${CYAN}========================================${NC}"
    echo -e "Project Root: $PROJECT_ROOT"
    echo -e "Local IP    : ${YELLOW}$LOCAL_IP${NC} (Use this in Mobile App/API Service)"
    echo "----------------------------------------"
    echo "1. Start Backend Server (Django)"
    echo "2. Start Mobile App (Flutter)"
    echo "3. Run Database Migrations"
    echo "4. Create Superuser (Admin)"
    echo "5. Install All Dependencies (Fix Environment)"
    echo "6. Check Port 8000 Status"
    echo "7. Exit"
    echo "========================================"
    echo -n "Select an option [1-7]: "
}

function start_backend() {
    echo -e "${GREEN}Starting Backend Server...${NC}"
    echo -e "${YELLOW}NOTE: The server will run in this terminal. Press CTRL+C to stop it.${NC}"
    
    cd "$BACKEND_DIR" || exit
    if [ -d "venv" ]; then
        source venv/bin/activate
    else
        echo -e "${RED}Virtual environment not found.${NC} Please run 'Install All Dependencies' first."
        read -p "Press Enter to continue..."
        return
    fi
    # Print the local IP again for visibility
    LOCAL_IP=$(hostname -I | awk '{print $1}')
    echo -e "Backend will be available at: ${BLUE}http://$LOCAL_IP:8000/api/${NC}"
    
    # Run server listening on all interfaces so mobile can connect
    python manage.py runserver 0.0.0.0:8000
}

function start_mobile() {
    echo -e "${GREEN}Starting Mobile App...${NC}"
    cd "$MOBILE_DIR" || exit

    echo -e "${BLUE}Checking Flutter Web config...${NC}"
    if ! flutter config --list | grep -q "enable-web: true"; then
         echo -e "${YELLOW}Enabling Flutter Web support...${NC}"
         flutter config --enable-web
    fi

    echo -e "${YELLOW}NOTE: Using 'web-server' mode to avoid browser connection hangs (common with Snap/Flatpak).${NC}"
    echo -e "The app will start a local server."
    echo -e "${GREEN}Once ready, open this URL in your browser (Chromium/Brave):${NC}"
    echo -e "${BLUE}http://localhost:8080${NC}"
    echo ""
    
    # Run as web-server on port 8080
    flutter run -d web-server --web-port 8080 --web-hostname 0.0.0.0
    
    echo -e "${YELLOW}Mobile app process ended.${NC}"
    read -p "Press Enter to return to menu..."
}

function run_migrations() {
    echo -e "${GREEN}Running Migrations...${NC}"
    cd "$BACKEND_DIR" || exit
    if [ -d "venv" ]; then source venv/bin/activate; fi
    python manage.py makemigrations
    python manage.py migrate
    read -p "Press Enter to continue..."
}

function create_superuser() {
    echo -e "${GREEN}Creating Superuser...${NC}"
    cd "$BACKEND_DIR" || exit
    if [ -d "venv" ]; then source venv/bin/activate; fi
    python manage.py createsuperuser
    read -p "Press Enter to continue..."
}

function install_dependencies() {
    echo -e "${GREEN}Installing Backend Dependencies...${NC}"
    cd "$BACKEND_DIR" || exit
    if [ ! -d "venv" ]; then
        echo "Creating virtual environment..."
        python3 -m venv venv
    fi
    source venv/bin/activate
    pip install -r requirements.txt

    echo -e "${GREEN}Installing Mobile Dependencies...${NC}"
    cd "$MOBILE_DIR" || exit
    flutter pub get
    
    echo -e "${GREEN}All dependencies installed!${NC}"
    read -p "Press Enter to continue..."
}

function check_port() {
    echo -e "${BLUE}Checking if anything is running on port 8000...${NC}"
    lsof -i :8000
    if [ $? -ne 0 ]; then
        echo "Nothing found on port 8000."
    fi
    read -p "Press Enter to continue..."
}

# Initial Check
check_tools

while true; do
    show_menu
    read choice
    case $choice in
        1) start_backend ;;
        2) start_mobile ;;
        3) run_migrations ;;
        4) create_superuser ;;
        5) install_dependencies ;;
        6) check_port ;;
        7) echo "Exiting..."; exit 0 ;;
        *) echo "Invalid option"; sleep 1 ;;
    esac
    # After action completes (or if backgrounded), loop redraws menu
done
