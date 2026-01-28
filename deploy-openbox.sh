#!/bin/sh
# Автоматическая установка Openbox в VM

echo "Копирование скрипта в VM..."
scp -P 2222 install-openbox.sh alex@localhost:~/

echo ""
echo "Теперь выполните в VM:"
echo "  chmod +x ~/install-openbox.sh"
echo "  sudo ~/install-openbox.sh"
echo ""
echo "После установки запустите GUI:"
echo "  sudo rc-service lightdm start"
echo ""
echo "Или подключитесь к VM и запустите вручную:"
echo "  ssh -p 2222 alex@localhost"
