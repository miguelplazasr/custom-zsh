#!/bin/bash

###############################################################################
# Script de instalación de ZSH con Oh My Zsh
# Versión en Bash (alternativa más simple)
###############################################################################

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para imprimir con color
print_success() { echo -e "${GREEN}✅ $1${NC}"; }
print_error() { echo -e "${RED}❌ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠️  $1${NC}"; }
print_info() { echo -e "${BLUE}ℹ️  $1${NC}"; }

# Función para verificar si un comando existe
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Banner
echo -e "${BLUE}"
echo "╔════════════════════════════════════════════════════════════╗"
echo "║          Instalador de ZSH con Oh My Zsh                  ║"
echo "║          Versión Bash - Simple y Rápido                   ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Verificar dependencias
echo "🔍 Verificando dependencias..."

if ! command_exists git; then
    print_error "Git no está instalado"
    echo "Instálalo con: sudo apt install git (Ubuntu/Debian)"
    exit 1
fi

if ! command_exists curl; then
    print_error "curl no está instalado"
    echo "Instálalo con: sudo apt install curl (Ubuntu/Debian)"
    exit 1
fi

print_success "Dependencias verificadas"

# Instalar ZSH
echo ""
echo "📦 Instalando ZSH..."

if command_exists zsh; then
    print_warning "ZSH ya está instalado"
else
    if command_exists apt; then
        sudo apt update && sudo apt install -y zsh
    elif command_exists yum; then
        sudo yum install -y zsh
    elif command_exists pacman; then
        sudo pacman -S --noconfirm zsh
    elif command_exists brew; then
        brew install zsh
    else
        print_error "No se pudo detectar el gestor de paquetes"
        exit 1
    fi
    print_success "ZSH instalado correctamente"
fi

# Instalar Oh My Zsh
echo ""
echo "📦 Instalando Oh My Zsh..."

if [ -d "$HOME/.oh-my-zsh" ]; then
    print_warning "Oh My Zsh ya está instalado"
else
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    print_success "Oh My Zsh instalado correctamente"
fi

# Crear directorio custom si no existe
mkdir -p "$HOME/.oh-my-zsh/custom/plugins"
mkdir -p "$HOME/.oh-my-zsh/custom/themes"

# Instalar plugins
echo ""
echo "🔌 Instalando plugins..."

# zsh-autosuggestions
if [ ! -d "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions" ]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions \
        "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions"
    print_success "Plugin: zsh-autosuggestions"
else
    print_warning "zsh-autosuggestions ya instalado"
fi

# zsh-syntax-highlighting
if [ ! -d "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting" ]; then
    git clone https://github.com/zsh-users/zsh-syntax-highlighting \
        "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"
    print_success "Plugin: zsh-syntax-highlighting"
else
    print_warning "zsh-syntax-highlighting ya instalado"
fi

# zsh-completions
if [ ! -d "$HOME/.oh-my-zsh/custom/plugins/zsh-completions" ]; then
    git clone https://github.com/zsh-users/zsh-completions \
        "$HOME/.oh-my-zsh/custom/plugins/zsh-completions"
    print_success "Plugin: zsh-completions"
else
    print_warning "zsh-completions ya instalado"
fi

# Instalar Powerlevel10k
echo ""
echo "🎨 Instalando tema Powerlevel10k..."

if [ ! -d "$HOME/.oh-my-zsh/custom/themes/powerlevel10k" ]; then
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
        "$HOME/.oh-my-zsh/custom/themes/powerlevel10k"
    print_success "Powerlevel10k instalado"
else
    print_warning "Powerlevel10k ya instalado"
fi

# Backup del .zshrc existente
if [ -f "$HOME/.zshrc" ]; then
    cp "$HOME/.zshrc" "$HOME/.zshrc.backup.$(date +%Y%m%d_%H%M%S)"
    print_info "Backup de .zshrc creado"
fi

# Crear .zshrc personalizado
echo ""
echo "📝 Configurando .zshrc..."

cat > "$HOME/.zshrc" << 'EOF'
# Path to oh-my-zsh installation
export ZSH="$HOME/.oh-my-zsh"

# Tema - Opciones: "robbyrussell", "agnoster", "powerlevel10k/powerlevel10k"
ZSH_THEME="powerlevel10k/powerlevel10k"

# Plugins
plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
    zsh-completions
    docker
    kubectl
    npm
    python
    pip
    sudo
    command-not-found
)

# Cargar Oh My Zsh
source $ZSH/oh-my-zsh.sh

# ===== CONFIGURACIONES PERSONALIZADAS =====

# Historial mejorado
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.zsh_history
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_VERIFY
setopt HIST_REDUCE_BLANKS

# Auto-completado
autoload -U compinit && compinit

# Case insensitive completion
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# Colores para ls
export CLICOLOR=1
export LSCOLORS=GxFxCxDxBxegedabagaced
if command -v dircolors >/dev/null 2>&1; then
    eval "$(dircolors -b)"
fi
alias ls='ls --color=auto'

# ===== ALIASES PERSONALIZADOS =====

# Navegación
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

# Listado de archivos
alias ll='ls -lah'
alias la='ls -A'
alias l='ls -CF'
alias lt='ls -ltrh'  # Ordenar por fecha
alias lsize='ls -lhS'  # Ordenar por tamaño

# Git aliases
alias gs='git status'
alias ga='git add'
alias gaa='git add .'
alias gc='git commit'
alias gcm='git commit -m'
alias gp='git push'
alias gpl='git pull'
alias gl='git log --oneline --graph --decorate --all'
alias gd='git diff'
alias gco='git checkout'
alias gb='git branch'
alias gba='git branch -a'

# Docker (si lo usas)
alias dps='docker ps'
alias dpsa='docker ps -a'
alias di='docker images'
alias dex='docker exec -it'
alias dlog='docker logs -f'
alias dstop='docker stop $(docker ps -q)'

# Sistema
alias update='sudo apt update && sudo apt upgrade -y'
alias install='sudo apt install'
alias remove='sudo apt remove'
alias clean='sudo apt autoremove && sudo apt clean'

# Herramientas
alias zshconfig='nano ~/.zshrc'
alias zshsource='source ~/.zshrc'
alias reload='source ~/.zshrc'
alias myip='curl -s ifconfig.me'
alias ports='netstat -tulanp'

# Seguridad
alias chmod-private='chmod 600'
alias chmod-public='chmod 644'
alias chmod-exec='chmod +x'

# Productividad
alias h='history'
alias hg='history | grep'
alias please='sudo'
alias fucking='sudo'  # Para los momentos de frustración ;)

# ===== VARIABLES DE ENTORNO =====

export EDITOR='nano'
export VISUAL='nano'
export PAGER='less'

# Añadir directorios al PATH si existen
[ -d "$HOME/bin" ] && export PATH="$HOME/bin:$PATH"
[ -d "$HOME/.local/bin" ] && export PATH="$HOME/.local/bin:$PATH"

# ===== FUNCIONES PERSONALIZADAS =====

# Crear directorio y entrar en él
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Extraer cualquier tipo de archivo comprimido
extract() {
    if [ -f "$1" ]; then
        case $1 in
            *.tar.bz2)   tar xjf "$1"     ;;
            *.tar.gz)    tar xzf "$1"     ;;
            *.bz2)       bunzip2 "$1"     ;;
            *.rar)       unrar e "$1"     ;;
            *.gz)        gunzip "$1"      ;;
            *.tar)       tar xf "$1"      ;;
            *.tbz2)      tar xjf "$1"     ;;
            *.tgz)       tar xzf "$1"     ;;
            *.zip)       unzip "$1"       ;;
            *.Z)         uncompress "$1"  ;;
            *.7z)        7z x "$1"        ;;
            *)           echo "'$1' no se puede extraer con extract()" ;;
        esac
    else
        echo "'$1' no es un archivo válido"
    fi
}

# Buscar en archivos
findtext() {
    grep -rnw . -e "$1"
}

# Buscar archivos por nombre
findfile() {
    find . -name "$1"
}

# Crear backup de un archivo
backup() {
    cp "$1" "$1.backup.$(date +%Y%m%d_%H%M%S)"
}

# Mostrar tamaño de directorios
dirsize() {
    du -sh */ | sort -h
}

# Limpiar pantalla y mostrar información del sistema
cls() {
    clear
    echo "╔════════════════════════════════════════╗"
    echo "║        Sistema Información             ║"
    echo "╚════════════════════════════════════════╝"
    echo ""
    echo "📅 Fecha: $(date)"
    echo "💻 Host: $(hostname)"
    echo "👤 Usuario: $(whoami)"
    echo "📁 Directorio: $(pwd)"
    if command -v lsb_release >/dev/null 2>&1; then
        echo "🐧 OS: $(lsb_release -d | cut -f2)"
    fi
    echo ""
}

# Abrir archivo con el editor por defecto
e() {
    ${EDITOR:-nano} "$@"
}

# ===== CONFIGURACIÓN CONDICIONAL =====

# Cargar Powerlevel10k si existe
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Habilitar syntax highlighting (debe ir al final)
if [ -f "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]; then
    source "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# Mensaje de bienvenida (opcional, comentar si no quieres)
# echo "🚀 Terminal ZSH cargada - $(date +%H:%M:%S)"
EOF

print_success "Archivo .zshrc configurado"

# Configurar ZSH como shell por defecto
echo ""
echo "🔧 Configurando ZSH como shell por defecto..."

ZSH_PATH=$(which zsh)
CURRENT_SHELL=$(echo $SHELL)

if [ "$CURRENT_SHELL" = "$ZSH_PATH" ]; then
    print_success "ZSH ya es tu shell por defecto"
else
    if chsh -s "$ZSH_PATH" 2>/dev/null; then
        print_success "ZSH establecido como shell por defecto"
        print_warning "Cierra sesión y vuelve a entrar para aplicar cambios"
    else
        print_warning "No se pudo cambiar el shell automáticamente"
        print_info "Ejecuta manualmente: chsh -s $ZSH_PATH"
    fi
fi

# Información sobre fuentes
echo ""
echo "🔤 Información sobre fuentes..."
print_info "Para mejor experiencia con Powerlevel10k, instala Nerd Fonts:"
print_info "  https://github.com/romkatv/powerlevel10k#fonts"
print_info "  Fuente recomendada: MesloLGS NF"

# Finalización
echo ""
echo -e "${GREEN}"
echo "╔════════════════════════════════════════════════════════════╗"
echo "║          ✅ ¡Instalación completada!                      ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

echo ""
echo "📋 Próximos pasos:"
echo "  1. Cierra esta terminal y abre una nueva"
echo "  2. Ejecuta 'p10k configure' para personalizar Powerlevel10k"
echo "  3. Edita ~/.zshrc para más personalizaciones"
echo ""
echo "💡 Comandos útiles:"
echo "  - zshconfig: Editar configuración"
echo "  - reload: Recargar configuración"
echo "  - p10k configure: Configurar tema"
echo "  - cls: Limpiar pantalla con info del sistema"
echo ""
echo "🎨 Para aplicar cambios ahora mismo, ejecuta:"
echo "  source ~/.zshrc"
echo ""
