# QuickConnect IoT - CLI Installation Guide

Complete command-line instructions for installing QuickConnect on your Raspberry Pi.

---

## 🚀 Quick Installation (Recommended)

### One-Line Install

```bash
curl -sSL https://raw.githubusercontent.com/YOUR_USERNAME/quickconnect-iot/main/install.sh | sudo bash
```

Alternative with wget:
```bash
wget -qO- https://raw.githubusercontent.com/YOUR_USERNAME/quickconnect-iot/main/install.sh | sudo bash
```

**What this does:**
- ✅ Updates system packages
- ✅ Installs all dependencies (Python, Bluetooth, networking tools)
- ✅ Downloads QuickConnect server files
- ✅ Creates and enables systemd service
- ✅ Configures Bluetooth
- ✅ Starts the service automatically

---

## 📋 Prerequisites

Before starting, ensure you have:

1. **Raspberry Pi** with Raspberry Pi OS Lite (64-bit)
2. **SSH enabled** (configured during SD card flashing)
3. **Internet connection** (via Ethernet or pre-configured Wi-Fi)
4. **Terminal access** to your Pi

---

## 🔧 Installation Methods

### Method 1: One-Line Install ⭐

```bash
# SSH into your Pi
ssh pi@raspberrypi.local

# Run installer
curl -sSL https://raw.githubusercontent.com/YOUR_USERNAME/quickconnect-iot/main/install.sh | sudo bash

# Done! QuickConnect is now running
```

---

### Method 2: Git Clone + Install

```bash
# SSH into your Pi
ssh pi@raspberrypi.local

# Clone repository
git clone https://github.com/YOUR_USERNAME/quickconnect-iot.git

# Navigate to directory
cd quickconnect-iot

# Run installer
sudo bash install.sh

# Service will start automatically
```

---

### Method 3: Manual Step-by-Step

If you prefer to see each step:

```bash
# 1. Update system
sudo apt update && sudo apt upgrade -y

# 2. Install system dependencies
sudo apt install -y python3 python3-pip python3-dev \
                    bluez libbluetooth-dev \
                    hostapd dnsmasq \
                    git curl wget

# 3. Install Python packages
sudo pip3 install --break-system-packages flask bluepy

# 4. Clone repository
cd ~
git clone https://github.com/YOUR_USERNAME/quickconnect-iot.git
cd quickconnect-iot

# 5. Create installation directory
sudo mkdir -p /opt/quickconnect

# 6. Copy server files
sudo cp server/*.py /opt/quickconnect/
sudo cp server/requirements.txt /opt/quickconnect/
sudo cp server/config.json.example /opt/quickconnect/config.json

# 7. Set permissions
sudo chmod +x /opt/quickconnect/*.py

# 8. Create systemd service
sudo cp server/systemd/quickconnect.service /etc/systemd/system/

# 9. Enable and start service
sudo systemctl daemon-reload
sudo systemctl enable quickconnect
sudo systemctl start quickconnect

# 10. Check status
sudo systemctl status quickconnect
```

---

## ⚙️ Configuration

### Choose Provisioning Mode

**BLE Mode** (Recommended for faster setup):
```bash
# Stop service
sudo systemctl stop quickconnect

# Edit service file
sudo nano /etc/systemd/system/quickconnect.service

# Change this line:
# FROM: ExecStart=/usr/bin/python3 /opt/quickconnect/quickconnect_server.py --mode hotspot
# TO:   ExecStart=/usr/bin/python3 /opt/quickconnect/quickconnect_server.py --mode ble

# Save (Ctrl+X, Y, Enter)

# Reload and restart
sudo systemctl daemon-reload
sudo systemctl start quickconnect
```

**Hotspot Mode** (Default - Already configured):
```bash
# No changes needed!
# Service runs in hotspot mode by default
```

### Edit Configuration File

```bash
# Open config file
sudo nano /opt/quickconnect/config.json

# Customize settings:
# - Hotspot name (SSID)
# - Hotspot IP address
# - BLE device name
# - Server port

# Save and restart
sudo systemctl restart quickconnect
```

---

## 🎮 Service Management

### Check Status

```bash
# View service status
sudo systemctl status quickconnect

# Should show:
# ● quickconnect.service - QuickConnect IoT Provisioning Service
#    Loaded: loaded
#    Active: active (running)
```

### View Logs

```bash
# Live logs (follow mode)
sudo journalctl -u quickconnect -f

# Last 50 lines
sudo journalctl -u quickconnect -n 50

# Logs with timestamps
sudo journalctl -u quickconnect --since "10 minutes ago"

# All logs
sudo journalctl -u quickconnect
```

### Control Service

```bash
# Start service
sudo systemctl start quickconnect

# Stop service
sudo systemctl stop quickconnect

# Restart service
sudo systemctl restart quickconnect

# Enable on boot
sudo systemctl enable quickconnect

# Disable on boot
sudo systemctl disable quickconnect
```

---

## 🔍 Verification

### Verify Installation

```bash
# 1. Check if files exist
ls -la /opt/quickconnect/

# Should show:
# quickconnect_server.py
# ble_server.py (if using BLE)
# wifi_hotspot.py (if using hotspot)
# config.json

# 2. Check service is loaded
systemctl list-units | grep quickconnect

# 3. Check Python packages
pip3 list | grep -E "flask|bluepy"

# 4. Test Bluetooth (if using BLE mode)
sudo hcitool dev
sudo systemctl status bluetooth

# 5. Test network interfaces
ip addr show wlan0
```

### Test BLE Mode

```bash
# Check Bluetooth is running
sudo systemctl status bluetooth

# Check BLE device is advertising
sudo hcitool lescan

# View QuickConnect logs
sudo journalctl -u quickconnect -f

# Should see: "BLE server started" or similar
```

### Test Hotspot Mode

```bash
# Check hostapd status
sudo systemctl status hostapd

# Check dnsmasq status
sudo systemctl status dnsmasq

# Verify wlan0 has correct IP
ip addr show wlan0 | grep 192.168.4.1

# View QuickConnect logs
sudo journalctl -u quickconnect -f

# Should see: "Hotspot started" or similar
```

---

## 🐛 Troubleshooting

### Installation Failed

```bash
# Check installation log
cat /var/log/quickconnect-install.log

# Re-run installer
curl -sSL https://raw.githubusercontent.com/YOUR_USERNAME/quickconnect-iot/main/install.sh | sudo bash
```

### Service Won't Start

```bash
# Check for errors
sudo journalctl -u quickconnect -p err

# Try running manually
sudo python3 /opt/quickconnect/quickconnect_server.py --mode hotspot

# Check Python syntax
python3 -m py_compile /opt/quickconnect/quickconnect_server.py
```

### Bluetooth Issues

```bash
# Restart Bluetooth
sudo systemctl restart bluetooth

# Make discoverable
sudo hciconfig hci0 piscan

# Check Bluetooth devices
sudo hcitool dev

# Should show:
# Devices:
#   hci0    B8:27:EB:XX:XX:XX
```

### Hotspot Not Working

```bash
# Check hostapd logs
sudo journalctl -u hostapd -n 50

# Check dnsmasq logs
sudo journalctl -u dnsmasq -n 50

# Manually start hostapd
sudo hostapd /etc/hostapd/hostapd.conf

# Check for errors
```

### Network Issues

```bash
# Check wpa_supplicant
cat /etc/wpa_supplicant/wpa_supplicant.conf

# Test network connectivity
ping -c 3 8.8.8.8

# Check routing
ip route

# Reset networking
sudo systemctl restart dhcpcd
```

---

## 🔄 Updating QuickConnect

### Update from Git

```bash
# Navigate to repo
cd ~/quickconnect-iot

# Pull latest changes
git pull origin main

# Copy updated files
sudo cp server/*.py /opt/quickconnect/
sudo cp server/systemd/quickconnect.service /etc/systemd/system/

# Reload and restart
sudo systemctl daemon-reload
sudo systemctl restart quickconnect
```

### Manual Update

```bash
# Download latest install script
wget https://raw.githubusercontent.com/YOUR_USERNAME/quickconnect-iot/main/install.sh

# Run installer (will update existing installation)
sudo bash install.sh
```

---

## 🗑️ Uninstallation

### Remove QuickConnect

```bash
# Stop and disable service
sudo systemctl stop quickconnect
sudo systemctl disable quickconnect

# Remove service file
sudo rm /etc/systemd/system/quickconnect.service

# Remove installation directory
sudo rm -rf /opt/quickconnect

# Reload systemd
sudo systemctl daemon-reload

# (Optional) Remove dependencies
sudo apt remove --purge python3-pip bluez hostapd dnsmasq
sudo apt autoremove
```

---

## 📊 Advanced Configuration

### Custom Hotspot Name

```bash
# Edit config
sudo nano /opt/quickconnect/config.json

# Change:
{
  "hotspot": {
    "ssid": "MyCustomName"
  }
}

# Restart
sudo systemctl restart quickconnect
```

### Custom Port

```bash
# Edit config
sudo nano /opt/quickconnect/config.json

# Change:
{
  "server": {
    "port": 9090
  }
}

# Restart
sudo systemctl restart quickconnect
```

### Enable Debug Logging

```bash
# Edit config
sudo nano /opt/quickconnect/config.json

# Change:
{
  "logging": {
    "level": "DEBUG"
  }
}

# Restart and view logs
sudo systemctl restart quickconnect
sudo journalctl -u quickconnect -f
```

---

## 🔐 Security Hardening

### Change Default SSH Password

```bash
passwd
```

### Disable Password Authentication (Use SSH Keys)

```bash
# On your computer, generate key
ssh-keygen -t ed25519

# Copy to Pi
ssh-copy-id pi@raspberrypi.local

# Test key authentication
ssh pi@raspberrypi.local

# Disable password auth
sudo nano /etc/ssh/sshd_config
# Set: PasswordAuthentication no

sudo systemctl restart sshd
```

### Enable Firewall

```bash
# Install UFW
sudo apt install ufw

# Allow SSH
sudo ufw allow 22

# Allow QuickConnect (if needed)
sudo ufw allow 8080

# Enable firewall
sudo ufw enable
```

---

## 📝 Quick Reference

### Essential Commands

```bash
# Status check
sudo systemctl status quickconnect

# View logs
sudo journalctl -u quickconnect -f

# Restart service
sudo systemctl restart quickconnect

# Edit config
sudo nano /opt/quickconnect/config.json

# Check Bluetooth
sudo hcitool dev

# Check network
ip addr show wlan0
```

### Common Paths

```
/opt/quickconnect/              # Installation directory
/opt/quickconnect/config.json   # Configuration file
/etc/systemd/system/quickconnect.service  # Service file
/var/log/quickconnect.log       # Log file (if configured)
```

---

## 📚 Additional Resources

- [Main Documentation](../README.md)
- [Troubleshooting Guide](TROUBLESHOOTING.md)
- [API Reference](API.md)
- [GitHub Repository](https://github.com/YOUR_USERNAME/quickconnect-iot)

---

## 💡 Tips & Tricks

1. **Keep logs clean**: Rotate logs regularly
   ```bash
   sudo journalctl --vacuum-time=7d
   ```

2. **Monitor in real-time**: Use `watch` for continuous updates
   ```bash
   watch -n 1 sudo systemctl status quickconnect
   ```

3. **Quick restart**: Create an alias
   ```bash
   echo "alias qc-restart='sudo systemctl restart quickconnect'" >> ~/.bashrc
   source ~/.bashrc
   # Now use: qc-restart
   ```

4. **Auto-update on boot**: Add to crontab
   ```bash
   @reboot cd /home/pi/quickconnect-iot && git pull
   ```

---

**Happy provisioning!** 🎉

For support, visit: https://github.com/YOUR_USERNAME/quickconnect-iot/issues

