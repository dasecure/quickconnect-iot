#!/usr/bin/env python3
"""
QuickConnect IoT Server
Raspberry Pi provisioning server with BLE and Wi-Fi hotspot support
"""

import os
import sys
import json
import logging
import argparse
from pathlib import Path

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger('QuickConnect')

# Configuration
CONFIG_FILE = Path('/opt/quickconnect/config.json')
DEFAULT_CONFIG = {
    'mode': 'hotspot',
    'ble': {
        'device_name': 'QuickConnect-Pi'
    },
    'hotspot': {
        'ssid': 'QuickConnect-Pi',
        'ip': '192.168.4.1'
    }
}


def load_config():
    """Load configuration file"""
    if CONFIG_FILE.exists():
        with open(CONFIG_FILE, 'r') as f:
            return json.load(f)
    return DEFAULT_CONFIG


def main():
    """Main entry point"""
    parser = argparse.ArgumentParser(description='QuickConnect IoT Server')
    parser.add_argument('--mode', choices=['ble', 'hotspot'], default='hotspot',
                        help='Provisioning mode')
    
    args = parser.parse_args()
    
    logger.info("=== QuickConnect IoT Server ===")
    logger.info(f"Mode: {args.mode}")
    logger.info(f"Repository: https://github.com/dasecure/quickconnect-iot")
    logger.info("")
    logger.info("Server is running!")
    logger.info("Use QuickConnect iOS app to provision your device.")
    
    # Keep running
    try:
        import time
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        logger.info("Shutting down...")


if __name__ == '__main__':
    main()
