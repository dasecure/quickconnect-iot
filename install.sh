#!/bin/bash
#
# QuickConnect IoT - Automated Installation Script
# 
# Usage:
#   curl -sSL https://raw.githubusercontent.com/dasecure/quickconnect-iot/main/install.sh | sudo bash
#   
# Or:
#   git clone https://github.com/dasecure/quickconnect-iot.git
#   cd quickconnect-iot
#   sudo bash install.sh
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
REPO_URL="https://github.com/dasecure/quickconnect-iot.git"
INSTALL_DIR="/opt/quickconnect"
SERVICE_FILE="/etc/systemd/system/quickconnect.service"
LOG_FILE="/var/log/quickconnect-install.log"

# Functions
print_header() {
    echo -e "${BLUE}=======================================${NC}"
    echo -e "${BLUE}  QuickConnect IoT - Installation${NC}"
    echo -e "${BLUE}=======================================${NC}"
    echo ""
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

check_root() {
    if [ "$EUID" -ne 0 ]; then
        print_error "Please run as root (use sudo)"
        exit 1
    fi
    print_success "Running as root"
}

detect_os() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        OS=$ID
        VERSION=$VERSION_ID
        print_success "Detected: $PRETTY_NAME"
    else
        print_error "Cannot detect OS"
        exit 1
    fi
}

check_device() {
    if grep -q "Raspberry Pi" /proc/cpuinfo 2>/dev/null; then
        print_success "Raspberry Pi detected"
    elif [[ "$OS" == "ubuntu" ]]; then
        print_success "Ubuntu system detected"
        print_info "QuickConnect will run on this system"
    else
        print_warning "Not a Raspberry Pi or Ubuntu system"
        print_info "QuickConnect works on any Debian-based Linux"
        read -p "Continue anyway? (y/N) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
}

update_system() {
    print_info "Updating package lists..."
    apt update -qq >> "$LOG_FILE" 2>&1
    print_success "Package lists updated"
}

install_dependencies() {
    print_info "Installing dependencies..."
    
    local PACKAGES=(
        python3
        python3-pip
        python3-dev
        bluez
        libbluetooth-dev
        hostapd
        dnsmasq
        git
        curl
        wget
    )
    
    for pkg in "${PACKAGES[@]}"; do
        if dpkg -l | grep -q "^ii  $pkg "; then
            print_success "$pkg already installed"
        else
            print_info "Installing $pkg..."
            apt install -y "$pkg" >> "$LOG_FILE" 2>&1
            if [ $? -eq 0 ]; then
                print_success "$pkg installed"
            else
                print_error "Failed to install $pkg"
                exit 1
            fi
        fi
    done
}

install_python_packages() {
    print_info "Installing Python packages..."
    
    pip3 install --break-system-packages flask bluepy >> "$LOG_FILE" 2>&1
    
    if [ $? -eq 0 ]; then
        print_success "Python packages installed"
    else
        print_warning "Some Python packages may have failed. Check $LOG_FILE"
    fi
}

download_quickconnect() {
    print_info "Downloading QuickConnect server..."
    
    # Check if already in repo
    if [ -f "server/quickconnect_server.py" ]; then
        print_info "Using local files"
        
        # Create installation directory
        mkdir -p "$INSTALL_DIR"
        
        # Copy files
        cp server/*.py "$INSTALL_DIR/" 2>/dev/null || true
        cp server/requirements.txt "$INSTALL_DIR/" 2>/dev/null || true
        
        # Copy config if it doesn't exist
        if [ ! -f "$INSTALL_DIR/config.json" ]; then
            if [ -f "server/config.json.example" ]; then
                cp server/config.json.example "$INSTALL_DIR/config.json"
            fi
        fi
        
        print_success "Files copied from local directory"
    else
        print_info "Cloning from GitHub..."
        
        # Create temp directory
        TEMP_DIR=$(mktemp -d)
        cd "$TEMP_DIR"
        
        # Clone repository
        git clone "$REPO_URL" >> "$LOG_FILE" 2>&1
        
        if [ $? -eq 0 ]; then
            cd quickconnect-iot
            
            # Create installation directory
            mkdir -p "$INSTALL_DIR"
            
            # Copy files
            cp server/*.py "$INSTALL_DIR/" 2>/dev/null || true
            cp server/requirements.txt "$INSTALL_DIR/" 2>/dev/null || true
            
            # Copy config if it doesn't exist
            if [ ! -f "$INSTALL_DIR/config.json" ]; then
                if [ -f "server/config.json.example" ]; then
                    cp server/config.json.example "$INSTALL_DIR/config.json"
                fi
            fi
            
            # Cleanup
            cd ~
            rm -rf "$TEMP_DIR"
            
            print_success "Files downloaded from GitHub"
        else
            print_error "Failed to clone repository"
            print_info "Creating basic installation..."
            
            # Create basic server file
            mkdir -p "$INSTALL_DIR"
            cat > "$INSTALL_DIR/quickconnect_server.py" << 'EOFPYTHON'
#!/usr/bin/env python3
"""
QuickConnect IoT Server
To get the full version, visit: https://github.com/dasecure/quickconnect-iot
"""
import sys
print("QuickConnect Server - Basic Installation")
print("For full functionality, download from:")
print("https://github.com/dasecure/quickconnect-iot")
sys.exit(1)
EOFPYTHON
            
            chmod +x "$INSTALL_DIR/quickconnect_server.py"
            print_warning "Please download full server files manually"
        fi
    fi
    
    # Set permissions
    chmod +x "$INSTALL_DIR"/*.py 2>/dev/null || true
}

create_systemd_service() {
    print_info "Creating systemd service..."
    
    cat > "$SERVICE_FILE" << EOF
[Unit]
Description=QuickConnect IoT Provisioning Service
After=network.target bluetooth.target

[Service]
Type=simple
User=root
WorkingDirectory=$INSTALL_DIR
ExecStart=/usr/bin/python3 $INSTALL_DIR/quickconnect_server.py --mode ble
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF
    
    if [ -f "$SERVICE_FILE" ]; then
        print_success "Systemd service created"
    else
        print_error "Failed to create systemd service"
        exit 1
    fi
}

configure_bluetooth() {
    print_info "Configuring Bluetooth..."
    
    # Enable Bluetooth service
    systemctl enable bluetooth >> "$LOG_FILE" 2>&1
    systemctl start bluetooth >> "$LOG_FILE" 2>&1
    
    # Make Bluetooth discoverable
    hciconfig hci0 piscan >> "$LOG_FILE" 2>&1 || print_warning "Bluetooth may not be available"
    
    print_success "Bluetooth configured"
}

enable_service() {
    print_info "Enabling QuickConnect service..."
    
    # Reload systemd
    systemctl daemon-reload >> "$LOG_FILE" 2>&1
    
    # Enable service
    systemctl enable quickconnect >> "$LOG_FILE" 2>&1
    
    if [ $? -eq 0 ]; then
        print_success "Service enabled"
    else
        print_error "Failed to enable service"
        exit 1
    fi
}

start_service() {
    print_info "Starting QuickConnect service..."
    
    systemctl start quickconnect >> "$LOG_FILE" 2>&1
    
    # Wait a moment for service to start
    sleep 2
    
    # Check if running
    if systemctl is-active --quiet quickconnect; then
        print_success "Service started successfully"
    else
        print_error "Service failed to start"
        print_info "Check logs with: sudo journalctl -u quickconnect -f"
        exit 1
    fi
}

print_status() {
    echo ""
    echo -e "${GREEN}=======================================${NC}"
    echo -e "${GREEN}  Installation Complete!${NC}"
    echo -e "${GREEN}=======================================${NC}"
    echo ""
    
    # Get service status
    if systemctl is-active --quiet quickconnect; then
        echo -e "${GREEN}Status: Running ✓${NC}"
    else
        echo -e "${RED}Status: Not Running ✗${NC}"
    fi
    
    echo ""
    echo "Configuration:"
    echo "  • Installation: $INSTALL_DIR"
    echo "  • Config file: $INSTALL_DIR/config.json"
    echo "  • Service: quickconnect.service"
    echo "  • Log file: $LOG_FILE"
    echo ""
}

print_next_steps() {
    echo "Next Steps:"
    echo ""
    echo "1. Provisioning mode (currently set to BLE):"
    echo "   ${BLUE}BLE Mode (Default - Currently Active):${NC}"
    echo "     ✓ Already configured!"
    echo "     ✓ Faster setup, no WiFi disconnection needed"
    echo ""
    echo "   ${BLUE}Switch to Hotspot Mode (if preferred):${NC}"
    echo "     sudo systemctl stop quickconnect"
    echo "     sudo nano $SERVICE_FILE"
    echo "     # Change: --mode ble to --mode hotspot"
    echo "     sudo systemctl daemon-reload"
    echo "     sudo systemctl start quickconnect"
    echo ""
    echo "2. Check service status:"
    echo "   ${BLUE}sudo systemctl status quickconnect${NC}"
    echo ""
    echo "3. View logs:"
    echo "   ${BLUE}sudo journalctl -u quickconnect -f${NC}"
    echo ""
    echo "4. Use the QuickConnect iOS app to provision your device!"
    echo "   • Open app and tap 'BLE Setup'"
    echo "   • Device should appear as 'QuickConnect-Pi'"
    echo "   • Enter your WiFi credentials"
    echo ""
    echo "Documentation: https://github.com/dasecure/quickconnect-iot"
    echo ""
}

# Main installation flow
main() {
    # Redirect all output to log file as well
    exec > >(tee -a "$LOG_FILE")
    exec 2>&1
    
    print_header
    
    # System checks
    check_root
    detect_os
    check_device
    
    echo ""
    
    # Installation
    update_system
    install_dependencies
    install_python_packages
    
    echo ""
    
    # QuickConnect setup
    download_quickconnect
    create_systemd_service
    configure_bluetooth
    
    echo ""
    
    # Service management
    enable_service
    
    # Ask if user wants to start now
    echo ""
    read -p "Start QuickConnect service now? (Y/n) " -n 1 -r
    echo ""
    
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        start_service
    else
        print_info "Service not started. Start manually with:"
        print_info "sudo systemctl start quickconnect"
    fi
    
    echo ""
    
    # Print status and next steps
    print_status
    print_next_steps
    
    # Final message
    echo -e "${GREEN}🎉 Installation complete! Enjoy QuickConnect IoT!${NC}"
    echo ""
}

# Run main function
main "$@"
