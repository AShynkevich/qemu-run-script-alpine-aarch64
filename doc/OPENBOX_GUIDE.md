# Установка Openbox GUI на Alpine Linux

## Быстрая установка

### 1. Скопировать скрипт в VM

На **macOS**:
```bash
scp -P 2222 install-openbox.sh alex@localhost:~/
```

Введите пароль пользователя alex при запросе.

### 2. Запустить установку в VM

Подключитесь к VM:
```bash
ssh -p 2222 alex@localhost
```

Выполните установку:
```bash
chmod +x ~/install-openbox.sh
sudo ~/install-openbox.sh
```

Установка займет несколько минут. Скрипт установит:
- ✅ X.Org сервер
- ✅ Openbox оконный менеджер
- ✅ LightDM (экран входа)
- ✅ Tint2 (панель задач)
- ✅ Firefox ESR
- ✅ PCManFM (файловый менеджер)
- ✅ Mousepad (текстовый редактор)
- ✅ Alacritty терминал
- ✅ NetworkManager с GUI
- ✅ PulseAudio (звук)
- ✅ Русские шрифты

### 3. Запустить GUI

**Вариант А: Автоматический запуск (рекомендуется)**
```bash
sudo rc-service lightdm start
```

**Вариант Б: Запуск вручную**
```bash
startx
```

После входа:
- **ПКМ на рабочем столе** → меню приложений
- **Панель задач** внизу экрана
- **Alt+F2** → запуск программ

### 4. Перезагрузка (опционально)

Для автозапуска GUI при загрузке:
```bash
sudo reboot
```

## Управление

### Горячие клавиши Openbox:

- `Alt + F2` - запуск приложений
- `Alt + Tab` - переключение окон
- `Alt + F4` - закрыть окно
- `Alt + Space` - меню окна
- `ПКМ на рабочем столе` - главное меню

### Запуск приложений:

```bash
# Терминал
alacritty
xterm

# Браузер
firefox-esr

# Файловый менеджер
pcmanfm

# Редактор
mousepad

# Настройки Openbox
obconf
```

### Управление службами:

```bash
# Запустить LightDM (экран входа)
sudo rc-service lightdm start

# Остановить GUI
sudo rc-service lightdm stop

# Перезапустить
sudo rc-service lightdm restart
```

## Установленные компоненты

| Компонент | Описание |
|-----------|----------|
| Openbox | Легкий оконный менеджер |
| LightDM | Менеджер входа в систему |
| Tint2 | Панель задач |
| PCManFM | Файловый менеджер |
| Firefox ESR | Веб-браузер |
| Mousepad | Текстовый редактор |
| Alacritty | Современный терминал |
| Picom | Композитор (эффекты, прозрачность) |
| NetworkManager | Управление сетью |
| PulseAudio | Звуковая система |

## Настройка

### Конфигурационные файлы:

```
~/.config/openbox/rc.xml        - основная конфигурация
~/.config/openbox/menu.xml      - меню приложений
~/.config/openbox/autostart     - автозапуск программ
~/.config/tint2/tint2rc         - настройки панели задач
~/.xinitrc                      - запуск X сессии
```

### Изменить обои:

```bash
feh --bg-scale /path/to/image.jpg
```

### Перезапустить Openbox:

```bash
openbox --reconfigure
```

## Известные проблемы

### Размытое окно LightDM greeter

После автологина может появиться размытое окно greeter поверх рабочего стола. Это известная проблема с virtio-gpu на ARM64.

**Обходные решения:**
- Кликайте на иконки в панели tint2 внизу - приложения откроются поверх
- ПКМ на рабочем столе → меню Openbox работает
- Это не влияет на функциональность системы

Подробнее см. `KNOWN_ISSUES.md` в корне проекта.

## Troubleshooting

### GUI не запускается:

```bash
# Проверить логи
cat ~/.local/share/xorg/Xorg.0.log

# Проверить статус LightDM
sudo rc-service lightdm status

# Перезапустить
sudo rc-service lightdm restart
```

### Нет звука:

```bash
# Запустить PulseAudio
pulseaudio --start

# Настройка звука
pavucontrol
```

### Нет сети:

```bash
# Запустить NetworkManager
sudo rc-service networkmanager start

# GUI для настройки сети
nm-connection-editor
```
