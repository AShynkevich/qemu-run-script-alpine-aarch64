# Настройка двунаправленного буфера обмена для QEMU VM

## Решение через qemu-vdagent

Скрипты `create-qemu.sh` и `run-qemu.sh` настроены для двунаправленного обмена буфером обмена через **qemu-vdagent** - встроенный механизм QEMU для clipboard sharing.

### Что добавлено в скрипты:

```bash
-device virtio-serial-pci \
-chardev qemu-vdagent,id=ch1,name=vdagent,clipboard=on \
-device virtserialport,chardev=ch1,id=ch1,name=com.redhat.spice.0 \
-display cocoa,show-cursor=on
```

**Как работает:**
- `qemu-vdagent` - chardev для обмена clipboard между хостом и гостем
- `clipboard=on` - включает двунаправленный буфер обмена
- `virtserialport` - виртуальный последовательный порт для связи с vdagent
- Работает через нативное окно Cocoa на macOS

## Установка в гостевой системе

### Для Alpine Linux:

**Быстрая настройка (рекомендуется):**
```bash
# 1. Установить пакет
apk add spice-vdagent

# 2. Скопировать и запустить скрипт настройки из корня проекта
# На macOS: scp -P 2222 setup-alpine-clipboard.sh alex@localhost:~/
# В VM:
chmod +x ~/setup-alpine-clipboard.sh
sudo ~/setup-alpine-clipboard.sh
```

**Или вручную:**
```bash
# Установить spice-vdagent
apk add spice-vdagent

# Запустить вручную
spice-vdagentd
sleep 1
spice-vdagent &

# Проверить
ps aux | grep spice-vdagent

# Для автозапуска добавьте в /etc/local.d/spice-agent.start
cat > /etc/local.d/spice-agent.start << 'EOF'
#!/bin/sh
/usr/sbin/spice-vdagentd
sleep 1
/usr/bin/spice-vdagent &
EOF

chmod +x /etc/local.d/spice-agent.start
rc-update add local default
```

### Для Debian/Ubuntu:

```bash
sudo apt-get update
sudo apt-get install spice-vdagent

# Служба запустится автоматически
sudo systemctl enable spice-vdagentd
sudo systemctl start spice-vdagentd
```

### Для Fedora/RHEL/CentOS:

```bash
sudo dnf install spice-vdagent
sudo systemctl enable spice-vdagentd
sudo systemctl start spice-vdagentd
```

## Использование

### Запуск VM:
```bash
./run-qemu.sh
```

### Копирование текста:

**Из macOS в VM:**
1. Скопируйте текст на macOS (Cmd+C)
2. В окне VM вставьте текст (Ctrl+Shift+V в терминале или Ctrl+V в GUI)

**Из VM в macOS:**
1. Скопируйте текст в VM (Ctrl+C или выделите текст)
2. Текст автоматически попадет в буфер обмена macOS
3. Вставьте на macOS (Cmd+V)

### Важно:
- Работает **только через графическое окно QEMU** (не через SSH/VNC)
- Требует установки **spice-vdagent** в гостевой системе
- Буфер обмена синхронизируется автоматически

## Проверка работы

### В гостевой системе проверьте, что vdagent запущен:

```bash
# Проверить процесс (для всех систем)
ps aux | grep spice-vdagent

# Debian/Ubuntu/Fedora (systemd)
systemctl status spice-vdagentd
```

Должен быть запущен процесс `/usr/sbin/spice-vdagentd` и `/usr/bin/spice-vdagent`.

### Проверить устройство:
```bash
# В VM должно быть устройство virtio serial
ls /dev/vport*
# Должен быть /dev/vport0p1 или подобный
```

## Troubleshooting

### Буфер обмена не работает:

1. **Убедитесь, что spice-vdagent установлен и запущен в VM:**
   ```bash
   ps aux | grep spice-vdagent
   ```

2. **Перезапустите vdagent:**
   ```bash
   # Alpine
   rc-service spice-vdagent restart
   
   # Debian/Ubuntu/Fedora
   sudo systemctl restart spice-vdagentd
   ```

3. **Проверьте логи:**
   ```bash
   # systemd
   journalctl -u spice-vdagentd
   
   # Alpine
   dmesg | grep -i vdagent
   ```

4. **Проверьте, что используется графическое окно QEMU:**
   - Clipboard работает только через графический дисплей
   - Не работает через SSH/VNC подключения

### Clipboard работает только в одну сторону:

- Убедитесь, что версия spice-vdagent актуальная
- Некоторые приложения используют специальные clipboard буферы (PRIMARY vs CLIPBOARD в X11)
- В терминалах используйте Ctrl+Shift+C/V вместо Ctrl+C/V

### В Alpine Linux vdagent не запускается:

```bash
# Проверьте наличие модуля virtio-console
modprobe virtio_console

# Добавьте в автозагрузку модули
echo "virtio_console" >> /etc/modules

# Проверьте права на устройство
ls -la /dev/vport*
```

## Альтернативные методы (если vdagent не работает)

### 1. SSH с pbcopy/pbpaste:

```bash
# Из macOS в VM
pbpaste | ssh -p 2222 user@localhost "cat > /tmp/clipboard.txt"

# Из VM в macOS
ssh -p 2222 user@localhost "cat /tmp/file.txt" | pbcopy
```

### 2. Общая папка через 9p (файловый обмен):

Добавьте в скрипт:
```bash
-fsdev local,id=fsdev0,path="$HOME/VM-shared",security_model=none \
-device virtio-9p-pci,fsdev=fsdev0,mount_tag=shared
```

Затем в VM:
```bash
mkdir -p /mnt/shared
mount -t 9p -o trans=virtio,version=9p2000.L shared /mnt/shared
```

## Как это работает технически

**qemu-vdagent** - это реализация SPICE agent протокола внутри QEMU:
- Создает виртуальный serial порт для коммуникации
- В гостевой системе `spice-vdagent` подключается к этому порту
- Обменивается данными clipboard через virtio serial
- QEMU на хосте интегрируется с системным clipboard через Cocoa API

Это тот же механизм, который используют:
- GNOME Boxes
- virt-manager
- UTM
- Другие виртуализационные решения на базе QEMU
