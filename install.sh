#!/bin/bash

set -e

echo "==============================="
echo " Waveshare LCD Driver Installer"
echo "==============================="

# Root kontrolü
if [ "$EUID" -ne 0 ]; then
  echo "Lütfen scripti sudo ile çalıştırın."
  exit 1
fi

WORKDIR="/tmp/waveshare_lcd"
mkdir -p $WORKDIR
cd $WORKDIR

echo "Ekran modelinizi seçin:"
echo "1) LCD4A"
echo "2) LCD3.5"
echo "3) LCD5"
echo "4) Çıkış"

read -p "Seçiminiz: " choice

case $choice in
  1)
    MODEL="LCD4A"
    DTBO_URL="https://example.com/lcd4a.dtbo"
    ;;
  2)
    MODEL="LCD3.5"
    DTBO_URL="https://example.com/lcd35.dtbo"
    ;;
  3)
    MODEL="LCD5"
    DTBO_URL="https://example.com/lcd5.dtbo"
    ;;
  *)
    echo "Çıkılıyor..."
    exit 0
    ;;
esac

echo "Seçilen model: $MODEL"

echo "Sistem güncelleniyor..."
apt update
apt install -y git wget xinput

echo "DTBO indiriliyor..."
wget -O ${MODEL}.dtbo $DTBO_URL

echo "DTBO kopyalanıyor..."
cp ${MODEL}.dtbo /boot/overlays/

echo "config.txt düzenleniyor..."
sed -i '/dtoverlay=/d' /boot/config.txt
echo "dtoverlay=${MODEL}" >> /boot/config.txt

if ! grep -q "dtparam=spi=on" /boot/config.txt; then
  echo "dtparam=spi=on" >> /boot/config.txt
fi

# =========================
# XINPUT SCRIPT (DINAMIK)
# =========================

echo "Dinamik touchscreen scripti oluşturuluyor..."

cat <<'EOF' > /usr/local/bin/xinput-touch-rotate.sh
#!/bin/bash

# Aktif kullanıcıyı bul
USER_NAME=$(logname)

# X ortamı değişkenleri
export DISPLAY=:0
export XAUTHORITY="/home/$USER_NAME/.Xauthority"

# X açılana kadar bekle
for i in {1..20}; do
    sleep 1
    xinput list >/dev/null 2>&1 && break
done

# Touchscreen cihazını bul
TOUCH_DEVICE=$(xinput list | grep -iE 'touch|ADS7846|waveshare' | grep -i pointer | head -n1 | sed -n 's/.*id=\([0-9]*\).*/\1/p')

if [ -n "$TOUCH_DEVICE" ]; then
    xinput set-prop $TOUCH_DEVICE "Coordinate Transformation Matrix" -1 0 1 0 1 0 0 0 1
fi

exit 0
EOF

chmod +x /usr/local/bin/xinput-touch-rotate.sh

# =========================
# SYSTEMD SERVICE
# =========================

echo "Systemd servisi oluşturuluyor..."

cat <<EOF > /etc/systemd/system/xinput-touch.service
[Unit]
Description=Dynamic Touchscreen Rotation Fix
After=graphical.target

[Service]
Type=simple
ExecStart=/usr/local/bin/xinput-touch-rotate.sh

[Install]
WantedBy=graphical.target
EOF

systemctl daemon-reload
systemctl enable xinput-touch.service

echo "Kurulum tamamlandı."
echo "Sistemi yeniden başlatmanız gerekiyor."

read -p "Şimdi reboot edilsin mi? (e/h): " reboot_choice

if [[ "$reboot_choice" == "e" ]]; then
  reboot
else
  echo "Daha sonra manuel reboot yapın."
fi
