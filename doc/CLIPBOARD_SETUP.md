# Настройка двунаправленного буфера обмена для QEMU VM

## Что было изменено

Скрипты `create-qemu.sh` и `run-qemu.sh` обновлены для поддержки двунаправленного буфера обмена через SPICE:

### Добавленные параметры:
- `-device virtio-serial-pci` - виртуальный последовательный контроллер
- `-device virtserialport,chardev=spicechannel0,name=com.redhat.spice.0` - SPICE порт
- `-chardev spicevmc,id=spicechannel0,name=vdagent` - SPICE vdagent для clipboard
- `-device virtio-vga` - видеокарта с SPICE поддержкой (заменяет virtio-gpu-pci)
- `-spice port=5930,addr=127.0.0.1,disable-ticketing=on,gl=off` - SPICE сервер
- `-device usb-tablet` - для лучшей синхронизации курсора мыши

## Требования

### 1. Установка SPICE клиента на macOS:
```bash
brew install virt-viewer
```

### 2. Установка spice-vdagent внутри виртуальной машины

#### Для Alpine Linux:
```bash
# Внутри VM
apk add spice-vdagent
rc-update add spice-vdagent default
rc-service spice-vdagent start
```

#### Для Debian/Ubuntu:
```bash
sudo apt-get update
sudo apt-get install spice-vdagent
sudo systemctl enable spice-vdagentd
sudo systemctl start spice-vdagentd
```

#### Для Fedora/RHEL/CentOS:
```bash
sudo dnf install spice-vdagent
sudo systemctl enable spice-vdagentd
sudo systemctl start spice-vdagentd
```

## Использование

### Вариант 1: Подключение через SPICE клиент (рекомендуется для clipboard)

1. Запустите VM как обычно:
```bash
./run-qemu.sh
```

2. В отдельном терминале подключитесь через SPICE:
```bash
remote-viewer spice://127.0.0.1:5930
```

Теперь буфер обмена будет работать двунаправленно между macOS и VM!

### Вариант 2: Использование встроенного VNC (без clipboard)

QEMU также предоставляет встроенный VNC, но через него clipboard работать не будет.

## Проверка работы

1. Скопируйте текст на macOS (Cmd+C)
2. Вставьте в VM (Ctrl+V или Shift+Insert)
3. Скопируйте текст в VM
4. Вставьте на macOS (Cmd+V)

## Troubleshooting

### Clipboard не работает:
- Убедитесь, что spice-vdagent запущен в VM: `ps aux | grep spice-vdagent`
- Проверьте логи: `dmesg | grep -i spice`
- Перезапустите vdagent: `rc-service spice-vdagent restart` (Alpine) или `systemctl restart spice-vdagentd` (systemd)

### SPICE не подключается:
- Проверьте, что порт 5930 не занят: `lsof -i :5930`
- Убедитесь, что QEMU запущен и SPICE сервер работает

### Альтернатива - SSH с X11 forwarding:
Если SPICE не подходит, можно использовать SSH для обмена через X11:
```bash
ssh -X -p 2222 user@localhost
# Требует установки xclip/xsel в VM
```
