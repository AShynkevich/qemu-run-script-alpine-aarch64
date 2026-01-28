# Быстрая настройка clipboard в Alpine Linux

## Вариант 1: Скопировать скрипт через SSH

На **macOS** (хост):
```bash
# Замените alex на ваше имя пользователя в Alpine
scp -P 2222 setup-alpine-clipboard.sh alex@localhost:~/
```

В **Alpine VM** (гость):
```bash
chmod +x ~/setup-alpine-clipboard.sh
sudo ~/setup-alpine-clipboard.sh
```

## Вариант 2: Запустить команды вручную

В **Alpine VM**:
```bash
# 1. Установить пакет (если еще не установлен)
apk add spice-vdagent

# 2. Запустить агенты
spice-vdagentd
sleep 1
spice-vdagent &

# 3. Проверить
ps aux | grep spice-vdagent
```

Должны быть запущены два процесса:
- `/usr/sbin/spice-vdagentd`
- `/usr/bin/spice-vdagent`

## Проверка работы

1. На **macOS**: скопируйте текст (Cmd+C)
2. В **Alpine VM**: вставьте в терминале (Ctrl+Shift+V или средняя кнопка мыши)
3. В **Alpine VM**: скопируйте текст (выделите мышью или Ctrl+Shift+C)
4. На **macOS**: вставьте (Cmd+V)

## Troubleshooting

### Если не работает:

```bash
# Проверить устройство
ls -la /dev/vport*

# Должен быть: /dev/vport0p1

# Проверить логи
dmesg | grep -i vdagent
dmesg | grep -i virtio

# Перезапустить
pkill spice-vdagent
pkill spice-vdagentd
spice-vdagentd
sleep 1
spice-vdagent &
```

### Если устройства /dev/vport* нет:

Убедитесь что VM запущена с правильными параметрами:
```bash
# На macOS проверьте что в скрипте есть:
-device virtio-serial-pci \
-chardev qemu-vdagent,id=ch1,name=vdagent,clipboard=on \
-device virtserialport,chardev=ch1,id=ch1,name=com.redhat.spice.0
```

## Автозапуск при загрузке

```bash
# Создать скрипт автозапуска
cat > /etc/local.d/spice-agent.start << 'EOF'
#!/bin/sh
/usr/sbin/spice-vdagentd
sleep 1
/usr/bin/spice-vdagent &
EOF

chmod +x /etc/local.d/spice-agent.start

# Включить local service
rc-update add local default

# Проверить
rc-status default | grep local
```
