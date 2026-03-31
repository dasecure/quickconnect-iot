# QuickConnect IoT

![Platform](https://img.shields.io/badge/platform-Raspberry%20Pi-red)
![iOS](https://img.shields.io/badge/iOS-16.0%2B-blue)
![License](https://img.shields.io/badge/license-MIT-green)

**QuickConnect IoT** is a professional solution for seamlessly provisioning and managing Raspberry Pi and other IoT devices. Configure your devices wirelessly using your iPhone with support for both Bluetooth Low Energy (BLE) and Wi-Fi hotspot provisioning.

![QuickConnect Demo](https://via.placeholder.com/800x400.png?text=QuickConnect+IoT+Demo)

---

## ✨ Features

- 🔵 **BLE Provisioning** - Fast, seamless setup without disconnecting from Wi-Fi
- 🟢 **Wi-Fi Hotspot** - Classic provisioning method for universal compatibility
- 📱 **Native iOS App** - Beautiful, intuitive interface following Apple HIG
- 🖥️ **Built-in SSH Terminal** - Manage your devices directly from the app
- 🔍 **Network Discovery** - Automatically find devices on your network
- 💾 **Device Management** - Save and organize multiple IoT devices
- 🔒 **Secure** - All credentials stay local, no cloud required

---

## 🚀 Quick Start

### One-Line Installation

SSH into your Raspberry Pi and run:

```bash
curl -sSL https://raw.githubusercontent.com/YOUR_USERNAME/quickconnect-iot/main/install.sh | sudo bash
```

Or with wget:

```bash
wget -qO- https://raw.githubusercontent.com/YOUR_USERNAME/quickconnect-iot/main/install.sh | sudo bash
```

That's it! QuickConnect will be installed and running.

---

## 📋 Prerequisites

### Raspberry Pi

- **Hardware**: Raspberry Pi 3, 4, 5, or Zero 2 W (models with Wi-Fi and Bluetooth)
- **OS**: Raspberry Pi OS Lite (64-bit) - Latest version recommended
- **Storage**: 8GB+ microSD card
- **Network**: 2.4GHz Wi-Fi network (5GHz not supported by most IoT devices)

### iOS Device

- **OS**: iOS 16.0 or later
- **Device**: iPhone or iPad
- **Requirements**: Bluetooth 4.0+ for BLE provisioning

---

## 💻 Installation Methods

### Method 1: Automated Installation (Recommended) ⭐

```bash
# SSH into your Raspberry Pi
ssh pi@raspberrypi.local

# Run the installer
curl -sSL https://raw.githubusercontent.com/YOUR_USERNAME/quickconnect-iot/main/install.sh | sudo bash

# The script will:
# ✅ Install all dependencies
# ✅ Download server files
# ✅ Configure services
# ✅ Start QuickConnect automatically
```

### Method 2: Manual Installation

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/quickconnect-iot.git
cd quickconnect-iot

# Run the setup script
sudo bash install.sh

# Or install manually:
sudo apt update && sudo apt install -y python3-pip bluez hostapd dnsmasq
sudo pip3 install --break-system-packages flask bluepy
sudo cp -r server /opt/quickconnect
sudo cp server/systemd/quickconnect.service /etc/systemd/system/
sudo systemctl enable quickconnect
sudo systemctl start quickconnect
```

### Method 3: From Source

```bash
# Clone repository
git clone https://github.com/YOUR_USERNAME/quickconnect-iot.git
cd quickconnect-iot/server

# Install dependencies
sudo apt update
sudo apt install -y python3-pip python3-dev bluez libbluetooth-dev \
                    hostapd dnsmasq git

# Install Python packages
sudo pip3 install --break-system-packages -r requirements.txt

# Create installation directory
sudo mkdir -p /opt/quickconnect
sudo cp *.py /opt/quickconnect/
sudo cp config.json.example /opt/quickconnect/config.json

# Install systemd service
sudo cp systemd/quickconnect.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable quickconnect
sudo systemctl start quickconnect
```

---

## 🎮 Usage

### Step 1: Prepare Your Raspberry Pi

1. Flash Raspberry Pi OS Lite using [Raspberry Pi Imager](https://www.raspberrypi.com/software/)
2. **Important**: Enable SSH in advanced settings (⚙️ icon)
3. Set username and password
4. Boot your Pi

### Step 2: Install QuickConnect

```bash
# SSH into your Pi
ssh pi@raspberrypi.local

# Run one-line installer
curl -sSL https://raw.githubusercontent.com/YOUR_USERNAME/quickconnect-iot/main/install.sh | sudo bash
```

### Step 3: Choose Provisioning Mode

**For BLE Mode** (Recommended):
```bash
sudo systemctl stop quickconnect
sudo nano /etc/systemd/system/quickconnect.service
# Change: --mode hotspot to --mode ble
sudo systemctl daemon-reload
sudo systemctl start quickconnect
```

**For Hotspot Mode** (Default):
```bash
# Already configured! No changes needed.
```

### Step 4: Use the iOS App

1. Download **QuickConnect IoT** from the App Store
2. Choose provisioning mode:
   - **BLE Setup**: Stay connected to Wi-Fi, faster setup
   - **Wi-Fi Hotspot**: Connect to "QuickConnect-Pi" hotspot
3. Enter your Wi-Fi credentials
4. Done! Your Pi is on your network

---

## 📱 iOS App

### Download

[Download on the App Store](https://apps.apple.com/app/quickconnect-iot/id123456789) *(Coming Soon)*

### Building from Source

```bash
# Clone repository
git clone https://github.com/YOUR_USERNAME/quickconnect-iot.git

# Open Xcode project
cd quickconnect-iot/ios
open QuickConnectIoT.xcodeproj

# Build and run
```

---

## 🔧 Configuration

### Server Configuration

Edit `/opt/quickconnect/config.json`:

```json
{
  "mode": "ble",
  "ble": {
    "service_uuid": "6E400001-B5A3-F393-E0A9-E50E24DCCA9E",
    "device_name": "QuickConnect-Pi"
  },
  "hotspot": {
    "ssid": "QuickConnect-Pi",
    "ip": "192.168.4.1",
    "interface": "wlan0"
  }
}
```

### Service Management

```bash
# Check status
sudo systemctl status quickconnect

# View logs
sudo journalctl -u quickconnect -f

# Restart service
sudo systemctl restart quickconnect

# Stop service
sudo systemctl stop quickconnect

# Disable service
sudo systemctl disable quickconnect
```

---

## 🐛 Troubleshooting

### BLE Not Working

```bash
# Check Bluetooth status
sudo systemctl status bluetooth

# Enable Bluetooth
sudo systemctl enable bluetooth
sudo systemctl start bluetooth

# Make discoverable
sudo hciconfig hci0 piscan

# Check BLE device
sudo hcitool dev
```

### Hotspot Not Visible

```bash
# Check hostapd
sudo systemctl status hostapd

# Check interface
ip addr show wlan0

# Restart services
sudo systemctl restart hostapd
sudo systemctl restart dnsmasq
```

### Can't Connect to Wi-Fi

```bash
# Check wpa_supplicant
cat /etc/wpa_supplicant/wpa_supplicant.conf

# Verify network
sudo wpa_cli status

# Restart networking
sudo systemctl restart dhcpcd
```

For more troubleshooting, see [TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)

---

## 📚 Documentation

- [Quick Start Guide](docs/QUICK_START.md) - Get started in 5 minutes
- [Troubleshooting](docs/TROUBLESHOOTING.md) - Common issues and solutions
- [API Documentation](docs/API.md) - Server API reference
- [SSH Integration](ios/SSH_INTEGRATION_GUIDE.md) - iOS SSH terminal guide

---

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- Built with ❤️ for the IoT community
- Inspired by the need for easier Raspberry Pi provisioning
- Uses standard Bluetooth and Wi-Fi protocols

---

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/YOUR_USERNAME/quickconnect-iot/issues)
- **Discussions**: [GitHub Discussions](https://github.com/YOUR_USERNAME/quickconnect-iot/discussions)
- **Email**: support@yoursite.com

---

## 🗺️ Roadmap

- [x] BLE provisioning
- [x] Wi-Fi hotspot provisioning
- [x] iOS app with native SSH terminal
- [x] Network discovery
- [ ] Android app
- [ ] ESP32/ESP8266 support
- [ ] Web interface
- [ ] Multi-language support
- [ ] OTA updates

---

## ⭐ Star History

If you find this project useful, please consider giving it a star! ⭐

---

**Made with ❤️ for the maker community**

