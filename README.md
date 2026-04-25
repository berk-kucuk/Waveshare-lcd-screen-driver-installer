# Waveshare LCD Auto Installer for Raspberry Pi

This script automates the installation of Waveshare SPI LCD drivers (such as LCD4A) on Raspberry Pi running Raspberry Pi OS.

It also configures touchscreen rotation automatically and ensures it runs on every boot.

---

## Features

* One-command installation
* Interactive display selection menu
* Automatic DTBO download and setup
* Automatic configuration of `/boot/config.txt`
* Touchscreen rotation fix (auto-detected)
* Runs automatically at system startup (systemd service)
* Works on any user (fully dynamic setup)

---

## Supported Displays

* LCD4A
* LCD3.5
* LCD5

Note: You can easily add more models by editing the script.

---

## Installation

1. Clone the repository:

```bash
git clone https://github.com/yourusername/waveshare-lcd-installer.git
cd waveshare-lcd-installer
```

2. Make the script executable:

```bash
chmod +x install_waveshare_lcd.sh
```

3. Run the installer:

```bash
sudo ./install_waveshare_lcd.sh
```

---

## Installation Flow

During installation:

1. Select your display model
2. Required files are downloaded
3. System configuration is updated
4. Touchscreen auto-fix is installed
5. Reboot is requested

---

## Touchscreen Rotation Fix

The script dynamically:

* Detects the touchscreen device
* Works even if the device ID changes
* Waits until the X session is ready
* Applies the following transformation:

```bash
xinput set-prop <ID> "Coordinate Transformation Matrix" -1 0 1 0 1 0 0 0 1
```

This ensures touch input aligns correctly with the display orientation.

---

## Systemd Service

The installer creates the following service:

```
/etc/systemd/system/xinput-touch.service
```

Check service status:

```bash
systemctl status xinput-touch.service
```

---

## Customization

### Change Rotation

Modify the transformation matrix inside the script:

```bash
-1 0 1 0 1 0 0 0 1
```

Common rotations:

| Rotation | Matrix              |
| -------- | ------------------- |
| 0°       | 1 0 0 0 1 0 0 0 1   |
| 90°      | 0 -1 1 1 0 0 0 0 1  |
| 180°     | -1 0 1 0 -1 1 0 0 1 |
| 270°     | 0 1 0 -1 0 1 0 0 1  |

---

## Notes

* Touchscreen names may vary across systems
* Requires X11 (not Wayland)
* The script includes wait logic for X session readiness

---

## Troubleshooting

### Check touchscreen devices:

```bash
xinput list
```

### Restart the service:

```bash
sudo systemctl restart xinput-touch.service
```

---

## Future Improvements

* Display rotation selection menu
* Touch calibration tool integration
* Wayland support
* Integration with official Waveshare drivers

---

## License

MIT License

---

## Contributing

Pull requests are welcome.
