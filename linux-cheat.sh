#!/usr/bin/env bash
# =============================================================================
# Linux Cheat Sheet — набор готовых функций для повседневных задач
# =============================================================================

# Цвета для вывода
RED=$'\033[0;31m'
GREEN=$'\033[0;32m'
YELLOW=$'\033[1;33m'
BLUE=$'\033[0;34m'
NC=$'\033[0m' # No Color

# ============================================================================
# Функции для работы с архивами
# ============================================================================
_ctaru() {
    local archive="$1"
    local dest="${2:-.}"  # папка назначения (по умолчанию — текущая)

    [[ -z "$archive" ]] && { echo -e "${RED}Ошибка: укажите архив${NC}"; return 1; }
    [[ ! -f "$archive" ]] && { echo -e "${RED}Ошибка: файл '$archive' не найден${NC}"; return 1; }

    mkdir -p "$dest" 2>/dev/null || { echo -e "${RED}Ошибка: не удалось создать папку '$dest'${NC}"; return 1; }

    echo -e "${BLUE}Распаковка${NC} ${YELLOW}$archive${NC} → ${YELLOW}$dest${NC}..."
    tar -xf "$archive" -C "$dest" && echo -e "${GREEN}✓ Успешно распаковано${NC}" || echo -e "${RED}✗ Ошибка распаковки${NC}"
}

_ctarp() {
    local source="$1"
    local archive="${2:-archive.tar.gz}"

    [[ -z "$source" ]] && { echo -e "${RED}Ошибка: укажите источник (папку/файл)${NC}"; return 1; }
    [[ ! -e "$source" ]] && { echo -e "${RED}Ошибка: '$source' не существует${NC}"; return 1; }

    # Автоматическое добавление расширения .tar.gz при необходимости
    [[ "$archive" != *.tar.gz && "$archive" != *.tar ]] && archive+=".tar.gz"

    echo -e "${BLUE}Упаковка${NC} ${YELLOW}$source${NC} → ${YELLOW}$archive${NC}..."
    if [[ "$archive" == *.gz ]]; then
        tar -czf "$archive" "$source" && echo -e "${GREEN}✓ Успешно упаковано в $archive${NC}" || echo -e "${RED}✗ Ошибка упаковки${NC}"
    else
        tar -cf "$archive" "$source" && echo -e "${GREEN}✓ Успешно упаковано в $archive${NC}" || echo -e "${RED}✗ Ошибка упаковки${NC}"
    fi
}

_cunzip() {
    local archive="$1"
    local dest="${2:-.}"

    [[ -z "$archive" ]] && { echo -e "${RED}Ошибка: укажите zip-архив${NC}"; return 1; }
    [[ ! -f "$archive" ]] && { echo -e "${RED}Ошибка: файл '$archive' не найден${NC}"; return 1; }

    if ! command -v unzip >/dev/null 2>&1; then
        echo -e "${RED}Ошибка: утилита 'unzip' не установлена${NC}"
        return 1
    fi

    mkdir -p "$dest" 2>/dev/null || { echo -e "${RED}Ошибка: не удалось создать папку '$dest'${NC}"; return 1; }

    echo -e "${BLUE}Распаковка ZIP${NC} ${YELLOW}$archive${NC} → ${YELLOW}$dest${NC}..."
    unzip -q "$archive" -d "$dest" && echo -e "${GREEN}✓ Успешно распаковано${NC}" || echo -e "${RED}✗ Ошибка распаковки${NC}"
}

_czip() {
    local archive="$1"
    shift || true
    local sources=("$@")

    [[ -z "$archive" || ${#sources[@]} -eq 0 ]] && {
        echo -e "${RED}Ошибка: укажите имя архива и хотя бы один файл/папку${NC}"
        echo "Пример: _czip backup.zip dir1 file2"
        return 1
    }

    [[ "$archive" != *.zip ]] && archive+=".zip"

    if ! command -v zip >/dev/null 2>&1; then
        echo -e "${RED}Ошибка: утилита 'zip' не установлена${NC}"
        return 1
    fi

    echo -e "${BLUE}Упаковка в ZIP${NC} ${YELLOW}${sources[*]}${NC} → ${YELLOW}$archive${NC}..."
    zip -r "$archive" "${sources[@]}" && echo -e "${GREEN}✓ Успешно упаковано в $archive${NC}" || echo -e "${RED}✗ Ошибка упаковки${NC}"
}

_c7zu() {
    local archive="$1"
    local dest="${2:-.}"

    [[ -z "$archive" ]] && { echo -e "${RED}Ошибка: укажите 7z-архив${NC}"; return 1; }
    [[ ! -f "$archive" ]] && { echo -e "${RED}Ошибка: файл '$archive' не найден${NC}"; return 1; }

    if ! command -v 7z >/dev/null 2>&1; then
        echo -e "${RED}Ошибка: утилита '7z' не установлена${NC}"
        return 1
    fi

    mkdir -p "$dest" 2>/dev/null || { echo -e "${RED}Ошибка: не удалось создать папку '$dest'${NC}"; return 1; }

    echo -e "${BLUE}Распаковка 7z${NC} ${YELLOW}$archive${NC} → ${YELLOW}$dest${NC}..."
    7z x -o"$dest" "$archive" >/dev/null && echo -e "${GREEN}✓ Успешно распаковано${NC}" || echo -e "${RED}✗ Ошибка распаковки${NC}"
}

_c7zp() {
    local archive="$1"
    shift || true
    local sources=("$@")

    [[ -z "$archive" || ${#sources[@]} -eq 0 ]] && {
        echo -e "${RED}Ошибка: укажите имя архива и хотя бы один файл/папку${NC}"
        echo "Пример: _c7zp backup.7z dir1 file2"
        return 1
    }

    [[ "$archive" != *.7z ]] && archive+=".7z"

    if ! command -v 7z >/dev/null 2>&1; then
        echo -e "${RED}Ошибка: утилита '7z' не установлена${NC}"
        return 1
    fi

    echo -e "${BLUE}Упаковка в 7z${NC} ${YELLOW}${sources[*]}${NC} → ${YELLOW}$archive${NC}..."
    7z a "$archive" "${sources[@]}" >/dev/null && echo -e "${GREEN}✓ Успешно упаковано в $archive${NC}" || echo -e "${RED}✗ Ошибка упаковки${NC}"
}

# ============================================================================
# Функция: отправка файла по SCP
# ============================================================================
_cscp() {
    local src="$1"
    local dst="$2"

    [[ -z "$src" || -z "$dst" ]] && {
        echo -e "${RED}Ошибка: укажите источник и назначение${NC}"
        echo "Пример: send_scp file.txt user@host:/path/"
        return 1
    }
    [[ ! -e "$src" ]] && { echo -e "${RED}Ошибка: '$src' не существует${NC}"; return 1; }

    echo -e "${BLUE}Отправка${NC} ${YELLOW}$src${NC} → ${YELLOW}$dst${NC}..."
    scp -C -o Compression=yes "$src" "$dst" && echo -e "${GREEN}✓ Успешно отправлено${NC}" || echo -e "${RED}✗ Ошибка отправки${NC}"
}

# ============================================================================
# Функция: добавление приложения/скрипта в PATH
# ============================================================================
_cpath() {
    local bin_dir="$1"

    [[ -z "$bin_dir" ]] && { echo -e "${RED}Ошибка: укажите папку для добавления в PATH${NC}"; return 1; }
    [[ ! -d "$bin_dir" ]] && { echo -e "${RED}Ошибка: папка '$bin_dir' не существует${NC}"; return 1; }

    bin_dir="$(cd "$bin_dir" && pwd)"  # абсолютный путь

    # Проверка, есть ли уже в PATH
    case ":$PATH:" in
        *:"$bin_dir":*) echo -e "${YELLOW}ℹ Папка уже в PATH${NC}"; return 0 ;;
    esac

    # Определение файла конфигурации оболочки
    local rc_file="$HOME/.bashrc"
    [[ -n "$ZSH_VERSION" ]] && rc_file="$HOME/.zshrc"

    echo -e "${BLUE}Добавление${NC} ${YELLOW}$bin_dir${NC} в PATH..."
    echo "export PATH=\"\$PATH:$bin_dir\"" >> "$rc_file"
    export PATH="$PATH:$bin_dir"
    echo -e "${GREEN}✓ Добавлено в $rc_file. Выполните: source $rc_file${NC}"
}

# ============================================================================
# Функция: просмотр размера текущей папки и файлов
# ============================================================================
_csize() {
    local target="${1:-.}"

    echo -e "${BLUE}Общий размер${NC} ${YELLOW}$target${NC}:"
    du -sh "$target" 2>/dev/null || echo -e "${RED}Ошибка: не удалось получить размер${NC}"

    echo -e "\n${BLUE}Топ-10 по размеру в${NC} ${YELLOW}$target${NC}:"
    du -ah "$target" 2>/dev/null | sort -rh | head -n 10 | awk '{printf "%-10s %s\n", $1, $2}'
}

# ============================================================================
# Функции для работы с CPU
# ============================================================================
_cpu-list() {
    echo "=== Общая информация ==="
    lscpu | grep -E '^CPU\(s\)|^On-line CPU|^Off-line CPU|^Core'
    
    echo -e "\n=== Детальный статус ==="
    lscpu --all -e
}

_cpu-down() {
    local cores=${1:-"1"}  # По умолчанию отключаем CPU1
    sudo chcpu -d "$cores"
    _cpu-list
}

_cpu-up() {
    local cores=${1:-""}
    sudo chcpu -e "$cores"
    _cpu-list
}


_chelp() {
cat <<EOF
${BLUE}Linux Cheat Sheet${NC} — набор готовых функций
 
Использование: source этот_файл.sh

${YELLOW}Архивы${NC}:
  ${GREEN}_ctaru${NC}   <архив> [папка]       Распаковать tar/tar.gz/tar.bz2
  ${GREEN}_ctarp${NC}   <источник> [архив]    Упаковать в tar/tar.gz
  ${GREEN}_cunzip${NC}  <архив> [папка]       Распаковать zip
  ${GREEN}_czip${NC}    <архив> <src...>      Упаковать файлы/папки в zip
  ${GREEN}_c7zu${NC}    <архив> [папка]       Распаковать 7z
  ${GREEN}_c7zp${NC}    <архив> <src...>      Упаковать файлы/папки в 7z

${YELLOW}Сеть и доступ${NC}:
  ${GREEN}_cscp${NC}    <файл> <назначение>   Отправить файл по SCP

${YELLOW}Файлы и диски${NC}:
  ${GREEN}_csize${NC}   [путь]                Размер папки + топ-10 файлов

${YELLOW}Окружение и PATH${NC}:
  ${GREEN}_cpath${NC}   <папка>               Добавить папку в PATH

${YELLOW}CPU и производительность${NC}:
  ${GREEN}_cpu-list${NC}                      Показать список и статус CPU
  ${GREEN}_cpu-down${NC} <ядра>               Отключить указанные ядра CPU
  ${GREEN}_cpu-up${NC}   <ядра>               Включить указанные ядра CPU

${YELLOW}Служебное${NC}:
  ${GREEN}_cvim${NC}                          Отредактировать этот скрипт (с авто-reload)
  ${GREEN}_chelp${NC}                         Показать эту справку

Примеры:
  _ctaru archive.tar.gz /tmp/out
  _ctarp ./project backup.tar.gz
  _cunzip backup.zip /tmp/out
  _czip backup.zip dir1 file2
  _cscp file.txt user@host:/path/
  _cpath ~/my-tools
  _csize .
EOF
}

# ============================================================================
# Функция: редактирование этого скрипта
# ============================================================================
_cvim() {
    local editor="${EDITOR:-vim}"
    local self_path="${BASH_SOURCE[0]}"

    # Получаем абсолютный путь к скрипту
    self_path="$(realpath -e "$self_path" 2>/dev/null || readlink -f "$self_path")"

    echo -e "${BLUE}Редактирование${NC} ${YELLOW}$self_path${NC} через ${YELLOW}$editor${NC}..."
    echo -e "${YELLOW}ℹ После сохранения изменений скрипт автоматически перезагрузится${NC}\n"

    # Сохраняем mtime файла до редактирования для детекции изменений
    local mtime_before=$(stat -c %Y "$self_path" 2>/dev/null || stat -f %m "$self_path" 2>/dev/null)

    # Запускаем редактор
    "$editor" "$self_path"

    # Проверяем, изменился ли файл
    local mtime_after=$(stat -c %Y "$self_path" 2>/dev/null || stat -f %m "$self_path" 2>/dev/null)
    
    if [[ "$mtime_before" != "$mtime_after" ]]; then
        echo -e "\n${GREEN}✓ Изменения сохранены. Перезагрузка функций...${NC}"
        sleep 0.3
        if source "$self_path" 2>/dev/null; then
            echo -e "${GREEN}✓ Функции обновлены! Все изменения активны в текущей сессии.${NC}"
        else
            echo -e "${RED}✗ Ошибка при перезагрузке. Выполните вручную: source $self_path${NC}"
        fi
    else
        echo -e "\n${YELLOW}ℹ Файл не изменён — перезагрузка не требуется${NC}"
    fi
}

# ============================================================================
# Автозагрузка функций при прямом запуске (не через source)
# ============================================================================
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    _chelp
    echo -e "\n${YELLOW}ℹ Совет: выполните 'source $0' для загрузки функций в текущую сессию${NC}"
else
    # Скрипт загружен через source — функции доступны
    :
fi


