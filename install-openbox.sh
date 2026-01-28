#!/bin/sh
# Установка Openbox GUI окружения на Alpine Linux

set -e

echo "=================================="
echo "Установка Openbox GUI на Alpine"
echo "=================================="
echo ""

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

info() {
    echo "${GREEN}[INFO]${NC} $1"
}

warn() {
    echo "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo "${RED}[ERROR]${NC} $1"
    exit 1
}

# Проверка что запущено с правами root
if [ "$(id -u)" -ne 0 ]; then
    error "Скрипт должен быть запущен с правами root (используйте sudo)"
fi

# Обновление репозиториев
info "Обновление репозиториев..."
apk update

# Установка Xorg и драйверов
info "Установка X.Org сервера..."
apk add xorg-server xf86-input-libinput \
    mesa-dri-gallium xf86-video-fbdev 2>/dev/null || \
apk add xorg-server xf86-input-libinput mesa-dri-gallium

# Установка udev и evdev для работы устройств ввода
info "Установка eudev и evdev для устройств ввода..."
apk add eudev xf86-input-evdev


# Установка Openbox и базовых компонентов
info "Установка Openbox..."
apk add openbox openbox-doc

# Определение пользователя для настройки
USER_NAME="${SUDO_USER:-alex}"
USER_HOME=$(getent passwd "$USER_NAME" | cut -d: -f6)

if [ -z "$USER_HOME" ] || [ "$USER_HOME" = "/" ]; then
    USER_HOME="/home/$USER_NAME"
fi

info "Настройка будет выполнена для пользователя: $USER_NAME ($USER_HOME)"

# Установка менеджера отображения (LightDM)
info "Установка LightDM..."
apk add lightdm lightdm-gtk-greeter

# Настройка автологина LightDM
info "Настройка автологина LightDM..."
cat > /etc/lightdm/lightdm.conf << LIGHTDMCONF
[LightDM]

[Seat:*]
autologin-user=$USER_NAME
autologin-user-timeout=0
user-session=openbox
greeter-session=lightdm-gtk-greeter
LIGHTDMCONF

# Добавить .bash_profile на случай если понадобится консольный автологин
if ! grep -q "startx" "$USER_HOME/.bash_profile" 2>/dev/null; then
    cat >> "$USER_HOME/.bash_profile" << 'PROFILE'

# Автозапуск X на tty1 (если LightDM не работает)
if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
    exec startx
fi
PROFILE
    chown "$USER_NAME:$USER_NAME" "$USER_HOME/.bash_profile"
fi

# Добавить автозапуск X в .profile
if ! grep -q "startx" "$USER_HOME/.profile" 2>/dev/null; then
    cat >> "$USER_HOME/.profile" << 'PROFILE'

# Автозапуск X на tty1
if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
    exec startx
fi
PROFILE
    chown "$USER_NAME:$USER_NAME" "$USER_HOME/.profile"
fi

# Установка GTK темы для правильного отображения окон
info "Установка GTK темы..."
apk add adwaita-gtk2-theme adwaita-icon-theme gtk+3.0


# Установка терминалов
info "Установка терминалов..."
apk add xterm alacritty

# Установка файлового менеджера
info "Установка PCManFM (файловый менеджер)..."
apk add pcmanfm

# Установка панели задач и системного трея
info "Установка tint2 (панель задач)..."
apk add tint2

# Установка меню приложений
info "Установка menu генератора..."
apk add menu-cache || true

# Установка обоев и настроек рабочего стола
info "Установка feh (для обоев)..."
apk add feh

# Установка базовых приложений
info "Установка базовых GUI приложений..."
apk add \
    firefox-esr \
    mousepad \
    font-dejavu \
    font-noto \
    font-noto-emoji \
    ttf-liberation

# Опциональные пакеты
apk add galculator 2>/dev/null || warn "galculator недоступен"

# Установка звука
info "Установка PulseAudio..."
apk add pulseaudio pulseaudio-alsa alsa-utils
apk add pavucontrol 2>/dev/null || warn "pavucontrol недоступен"

# Установка сетевых инструментов GUI
info "Установка Network Manager..."
apk add networkmanager network-manager-applet
apk add networkmanager-wifi 2>/dev/null || warn "networkmanager-wifi недоступен"

# Установка композитора для эффектов
info "Установка picom (compositor)..."
apk add picom 2>/dev/null || warn "picom недоступен, пропускаем (эффекты прозрачности не будут работать)"

# Создание конфигурации Openbox для пользователя
info "Создание конфигурации Openbox..."


# Создание директорий конфигурации
sudo -u "$USER_NAME" mkdir -p "$USER_HOME/.config/openbox"
sudo -u "$USER_NAME" mkdir -p "$USER_HOME/.config/tint2"

# Копирование базовой конфигурации Openbox
if [ ! -f "$USER_HOME/.config/openbox/rc.xml" ]; then
    sudo -u "$USER_NAME" cp /etc/xdg/openbox/rc.xml "$USER_HOME/.config/openbox/"
    sudo -u "$USER_NAME" cp /etc/xdg/openbox/menu.xml "$USER_HOME/.config/openbox/"
    sudo -u "$USER_NAME" cp /etc/xdg/openbox/autostart "$USER_HOME/.config/openbox/" 2>/dev/null || true
fi

# Создание autostart скрипта для Openbox
info "Создание autostart скрипта..."
cat > "$USER_HOME/.config/openbox/autostart" << 'AUTOSTART'
#!/bin/sh

# Установка фона
# Сначала пробуем найти картинку
WALLPAPER_SET=0
for img in /usr/share/pixmaps/*.png /usr/share/pixmaps/*.jpg /usr/share/backgrounds/*.png /usr/share/backgrounds/*.jpg; do
    if [ -f "$img" ]; then
        feh --bg-fill "$img" 2>/dev/null && WALLPAPER_SET=1 && break
    fi
done

# Если картинка не найдена, устанавливаем однотонный синий фон
if [ $WALLPAPER_SET -eq 0 ]; then
    xsetroot -solid "#2d5d8f" &
fi

# Запуск панели задач
tint2 &

# Запуск композитора для прозрачности и теней (если установлен)
which picom >/dev/null 2>&1 && picom -b &

# Запуск NetworkManager applet
nm-applet &

# Запуск PulseAudio
pulseaudio --start --exit-idle-time=-1 2>/dev/null &
AUTOSTART

chmod +x "$USER_HOME/.config/openbox/autostart"
chown "$USER_NAME:$USER_NAME" "$USER_HOME/.config/openbox/autostart"

# Создание базовой конфигурации tint2
info "Создание конфигурации tint2..."
cat > "$USER_HOME/.config/tint2/tint2rc" << 'TINT2RC'
# Tint2 config

# Background
background_color = #000000 60
border_width = 0
background_color_hover = #000000 80
border_color_hover = #000000 60

# Panel
panel_items = LTSC
panel_size = 100% 32
panel_margin = 0 0
panel_padding = 4 2 4
panel_background_id = 1
wm_menu = 1
panel_dock = 0
panel_position = bottom center horizontal
panel_layer = top
strut_policy = follow_size

# Taskbar
taskbar_mode = multi_desktop
taskbar_hide_if_empty = 0
taskbar_padding = 4 2 4
taskbar_background_id = 1
taskbar_active_background_id = 1

# Task
task_icon = 1
task_text = 1
task_centered = 1
task_maximum_size = 200 32
task_padding = 4 4 4
task_background_id = 0
task_active_background_id = 0
task_font = sans 9
task_font_color = #FFFFFF 80
task_active_font_color = #FFFFFF 100

# System tray
systray = 1
systray_padding = 4 2 4
systray_background_id = 1
systray_icon_size = 24
systray_icon_asb = 100 0 0

# Clock
time1_format = %H:%M
time1_font = sans Bold 9
clock_font_color = #FFFFFF 100
clock_padding = 8 4
clock_background_id = 1
clock_rclick_command = gsimplecal

# Launcher
launcher_item_app = /usr/share/applications/firefox-esr.desktop
launcher_item_app = /usr/share/applications/pcmanfm.desktop
launcher_item_app = /usr/share/applications/xterm.desktop
launcher_item_app = /usr/share/applications/alacritty.desktop
launcher_icon_size = 24
launcher_padding = 4 2 4
launcher_background_id = 1
TINT2RC

chown "$USER_NAME:$USER_NAME" "$USER_HOME/.config/tint2/tint2rc"

# Создание конфигурации X.Org для устройств ввода
info "Создание конфигурации X.Org для устройств ввода..."
mkdir -p /etc/X11/xorg.conf.d
cat > /etc/X11/xorg.conf.d/10-input.conf << 'XORGINPUT'
Section "InputClass"
    Identifier "libinput keyboard catchall"
    MatchIsKeyboard "on"
    Driver "libinput"
EndSection

Section "InputClass"
    Identifier "libinput pointer catchall"
    MatchIsPointer "on"
    Driver "libinput"
EndSection

Section "InputClass"
    Identifier "libinput tablet catchall"
    MatchIsTablet "on"
    Driver "libinput"
EndSection
XORGINPUT

# Создание .xinitrc для запуска X вручную
info "Создание .xinitrc..."
cat > "$USER_HOME/.xinitrc" << 'XINITRC'
#!/bin/sh

# Загрузка ресурсов X
[ -f ~/.Xresources ] && xrdb -merge ~/.Xresources

# Запуск Openbox
exec openbox-session
XINITRC

chmod +x "$USER_HOME/.xinitrc"
chown "$USER_NAME:$USER_NAME" "$USER_HOME/.xinitrc"

# Включение служб
info "Включение служб..."
rc-update add udev sysinit
rc-update add dbus default
rc-update add lightdm default
rc-update add networkmanager default

# Запуск udev если еще не запущен
if ! rc-service udev status >/dev/null 2>&1; then
    info "Запуск udev..."
    rc-service udev start
fi

# Триггер udev для обнаружения устройств ввода
info "Триггер udev для обнаружения устройств..."
udevadm trigger
udevadm settle

# Создание скрипта для автоматического триггера udev при загрузке
info "Создание скрипта автозапуска udev trigger..."
cat > /etc/local.d/udev-trigger.start << 'UDEVTRIGGER'
#!/bin/sh
# Триггер udev для обнаружения устройств ввода при загрузке
/sbin/udevadm trigger
/sbin/udevadm settle
UDEVTRIGGER

chmod +x /etc/local.d/udev-trigger.start

# Включение local service если не включен
if ! rc-status default | grep -q local 2>/dev/null; then
    rc-update add local default
fi

# Запуск dbus если еще не запущен
if ! rc-service dbus status >/dev/null 2>&1; then
    info "Запуск dbus..."
    rc-service dbus start
fi

# Запуск NetworkManager
if ! rc-service networkmanager status >/dev/null 2>&1; then
    info "Запуск NetworkManager..."
    rc-service networkmanager start
fi

echo ""
echo "=================================="
info "Установка завершена успешно!"
echo "=================================="
echo ""
echo "Важно: Перезапустите udev для правильной работы устройств ввода:"
echo "   sudo udevadm trigger && sudo udevadm settle"
echo ""
echo "Варианты запуска GUI:"
echo ""
echo "1. Автоматический запуск при загрузке (LightDM):"
echo "   sudo rc-service lightdm start"
echo "   или перезагрузите систему: sudo reboot"
echo ""
echo "2. Запуск вручную из терминала:"
echo "   startx"
echo ""
echo "После входа в систему:"
echo "  - ПКМ на рабочем столе -> меню приложений"
echo "  - Alt+F2 -> запуск приложений"
echo "  - Панель задач внизу экрана"
echo ""
echo "Установленные приложения:"
echo "  - Firefox ESR (браузер)"
echo "  - PCManFM (файловый менеджер)"
echo "  - Mousepad (текстовый редактор)"
echo "  - Alacritty/XTerm (терминалы)"
echo "  - Galculator (калькулятор)"
echo ""
