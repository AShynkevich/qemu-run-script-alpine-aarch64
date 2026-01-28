#!/bin/sh
# Скрипт для восстановления LightDM с автологином
# Запускать в VM от root: su - root, затем ./fix-lightdm.sh

echo "=== Восстановление LightDM с автологином ==="

# Проверка что скрипт запущен от root
if [ "$(id -u)" -ne 0 ]; then
    echo "ОШИБКА: Скрипт должен быть запущен от root"
    echo "Выполните: su -"
    echo "Затем: /home/alex/fix-lightdm.sh"
    exit 1
fi

# Остановить wrapper цикл
echo "Остановка wrapper скрипта..."
killall autologin-startx xinit startx Xorg 2>/dev/null

# Восстановить обычный getty на tty1
echo "Восстановление getty на tty1..."
sed -i 's|^tty1::.*|tty1::respawn:/sbin/getty 38400 tty1|' /etc/inittab

# Установить LightDM если не установлен
if ! command -v lightdm >/dev/null 2>&1; then
    echo "Установка LightDM..."
    apk add lightdm lightdm-gtk-greeter
fi

# Настройка автологина LightDM
echo "Создание конфига LightDM с автологином..."
cat > /etc/lightdm/lightdm.conf << 'EOF'
[LightDM]

[Seat:*]
autologin-user=alex
autologin-user-timeout=0
user-session=openbox
greeter-session=lightdm-gtk-greeter
EOF

echo "✓ Конфигурация LightDM обновлена"

# Добавить в автозагрузку
echo "Добавление LightDM в автозагрузку..."
rc-update add lightdm default

# Перезагрузить init
echo "Перезагрузка init..."
kill -HUP 1

# Запустить LightDM
echo "Запуск LightDM..."
rc-service lightdm start

echo ""
echo "✓ Готово! LightDM запущен с автологином."
echo "✓ GUI должен запуститься автоматически."
echo ""
echo "Если остались проблемы, перезагрузите VM: reboot"
