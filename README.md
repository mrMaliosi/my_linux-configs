# my_linux-configs

Набор готовых удобных bash-функций для повседневных задач в Linux: архивы, SCP, PATH, размеры, CPU и справка.

## Установка

1. Клонируйте репозиторий (или скопируйте файлы в нужную папку):

   ```bash
   git clone https://github.com/YOUR_USERNAME/my_linux-configs.git ~/bin/my_linux-configs
   cd ~/bin/my_linux-configs
   ```

2. Добавьте загрузку функций в оболочку. Автоматически в `.bashrc`:

   ```bash
   bash add_to_bashrc.sh
   source ~/.bashrc
   ```

   Или вручную добавьте в `~/.bashrc` или `~/.zshrc`:

   ```bash
   source "/path/to/my_linux-configs/linux-cheat.sh"
   ```

После этого функции доступны в каждой новой сессии. Справка по командам: `_chelp`.

## Содержимое

### Архивы

| Функция   | Описание |
|----------|----------|
| `_ctaru` | Распаковать tar / tar.gz / tar.bz2 |
| `_ctarp` | Упаковать в tar / tar.gz |
| `_cunzip`| Распаковать zip |
| `_czip`  | Упаковать файлы/папки в zip |
| `_c7zu`  | Распаковать 7z |
| `_c7zp`  | Упаковать файлы/папки в 7z |

### Сеть

| Функция | Описание |
|---------|----------|
| `_cscp` | Отправить файл по SCP |

### Файлы и диски

| Функция | Описание |
|---------|----------|
| `_csize` | Размер папки и топ-10 файлов по размеру |

### Окружение

| Функция | Описание |
|---------|----------|
| `_cpath` | Добавить папку в PATH (запись в `.bashrc`/`.zshrc`) |

### CPU

| Функция    | Описание |
|------------|----------|
| `_cpu-list` | Список и статус ядер CPU |
| `_cpu-down` | Отключить указанные ядра |
| `_cpu-up`   | Включить указанные ядра |

### Служебное

| Функция | Описание |
|---------|----------|
| `_cvim`  | Открыть этот скрипт в редакторе (после сохранения — авто перезагрузка функций) |
| `_chelp` | Показать справку по всем функциям |

## Примеры

```bash
_ctaru archive.tar.gz /tmp/out
_ctarp ./project backup.tar.gz
_cunzip backup.zip /tmp/out
_czip backup.zip dir1 file2
_c7zu archive.7z ./out
_cscp file.txt user@host:/path/
_cpath ~/my-tools
_csize .
```

## Требования

- **Bash** — основной скрипт рассчитан на bash.
- Для **zip**: утилиты `zip` и `unzip`.
- Для **7z**: утилита `7z` (p7zip-full).
- Для **CPU**: `lscpu`, `chcpu` (util-linux), права sudo для включения/отключения ядер.

## Структура репозитория

```
my_linux-configs/
├── README.md
├── linux-cheat.sh    # все функции
└── add_to_bashrc.sh  # добавление source в .bashrc
```
