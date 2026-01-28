# QEMU VM Scripts

Скрипты для управления виртуальными машинами на QEMU с поддержкой двунаправленного буфера обмена.

## Скрипты

- **`create-qemu-disk.sh`** - создание виртуального диска
- **`create-qemu.sh`** - создание новой VM с установкой из ISO
- **`run-qemu.sh`** - запуск существующей VM

## Статус проекта

✅ **Рабочая конфигурация QEMU VM с Alpine Linux и Openbox GUI**

**Что работает:**
- ✅ Автозагрузка GUI с автологином (пользователь alex)
- ✅ Автоматический захват клавиатуры и мыши
- ✅ Openbox window manager с панелью tint2
- ✅ Установленные приложения: Firefox ESR, PCManFM, терминалы
- ✅ Сеть через NetworkManager
- ✅ SSH доступ (порт 2222)

**Известные проблемы:**
- ⚠️ Размытое окно LightDM greeter (косметический дефект, не влияет на работу)
- ⚠️ Буфер обмена через qemu-vdagent не работает (используйте vm-clipboard)

## 📖 Документация

- **[doc/INDEX.md](doc/INDEX.md)** - 📑 Полный индекс документации (начните отсюда!)
- **[SUMMARY.md](context/SUMMARY.md)** - Итоги проекта и текущий статус
- **[KNOWN_ISSUES.md](context/KNOWN_ISSUES.md)** - Известные проблемы и решения
- **[TODO.md](context/TODO.md)** - Планы развития
- **[doc/OPENBOX_GUIDE.md](doc/OPENBOX_GUIDE.md)** - Руководство по Openbox GUI
- **[doc/ALPINE_QUICK_START.md](doc/ALPINE_QUICK_START.md)** - Быстрый старт Alpine Linux

## Быстрый старт

### 1. Создать диск (если еще не создан):
```bash
./create-qemu-disk.sh
```

### 2. Установить систему:
```bash
./create-qemu.sh alpine-virt-3.23.2-aarch64.iso
```

### 3. Запустить VM:
```bash
./run-qemu.sh
```

## Буфер обмена

✅ **Двунаправленный буфер обмена** - используйте скрипт `vm-clipboard`

### Быстрое использование:

```bash
# 1. Установить sshpass (один раз)
brew install hudochenkov/sshpass/sshpass

# 2. Копировать из macOS в VM
./vm-clipboard paste
# Затем в VM: cat /tmp/clipboard

# 3. Копировать из VM в macOS
./vm-clipboard copy /path/to/file
# Или из stdin: echo "text" | ./vm-clipboard copy
# Затем на macOS: Cmd+V
```

### Примеры:

```bash
# Скопировать текст из macOS в VM
echo "Hello from macOS" | pbcopy
./vm-clipboard paste

# Скопировать файл из VM в macOS
./vm-clipboard copy /etc/hostname

# Скопировать вывод команды из VM в macOS  
ssh -p 2222 alex@localhost "ls -la" | ./vm-clipboard copy
```

**Альтернатива - настройка spice-vdagent в Alpine:**

**Быстрая настройка:**
```bash
# В Alpine VM установить пакет
apk add spice-vdagent

# Вариант 1: Использовать готовый скрипт
# На macOS: scp -P 2222 setup-alpine-clipboard.sh alex@localhost:~/
# В VM: sudo ~/setup-alpine-clipboard.sh

# Вариант 2: Запустить вручную
sudo spice-vdagentd
sleep 1
spice-vdagent &
```

После установки `spice-vdagent` буфер обмена будет работать автоматически:
- **macOS → VM**: Cmd+C на macOS, Ctrl+Shift+V в VM
- **VM → macOS**: Ctrl+C в VM, Cmd+V на macOS

## Документация

Подробная документация по настройке clipboard: [doc/README.md](doc/README.md)

## Параметры VM

- **CPU**: host (ARM64)
- **RAM**: 4GB
- **Cores**: 4
- **Network**: NAT с port forwarding SSH (2222 → 22)
- **Display**: Cocoa с поддержкой clipboard
- **Storage**: virtio QCOW2 (lindisk.img)
