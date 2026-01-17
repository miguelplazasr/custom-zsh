# ===== CONFIGURACIÓN PERSONALIZADA DE ZSH =====
# Este archivo contiene ejemplos de personalizaciones que puedes añadir a tu .zshrc
# Copia las secciones que te interesen a tu ~/.zshrc

# ==================== ALIASES AVANZADOS ====================

# Desarrollo web
alias serve='python3 -m http.server'
alias servephp='php -S localhost:8000'
alias npm-list='npm list -g --depth=0'
alias yarn-list='yarn global list'

# Node.js / npm
alias ni='npm install'
alias nid='npm install --save-dev'
alias nig='npm install -g'
alias nis='npm install --save'
alias nrs='npm run start'
alias nrb='npm run build'
alias nrt='npm run test'

# Python
alias py='python3'
alias pip='pip3'
alias venv='python3 -m venv'
alias activate='source venv/bin/activate'
alias requirements='pip freeze > requirements.txt'

# Docker Compose
alias dc='docker-compose'
alias dcu='docker-compose up'
alias dcd='docker-compose down'
alias dcb='docker-compose build'
alias dcl='docker-compose logs -f'

# Kubernetes (si lo usas)
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgs='kubectl get services'
alias kgd='kubectl get deployments'
alias kl='kubectl logs -f'
alias kex='kubectl exec -it'

# Búsqueda mejorada
alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'

# Seguridad
alias myports='netstat -tulanp | grep LISTEN'
alias openports='sudo lsof -i -P -n | grep LISTEN'

# Disk usage
alias diskspace='df -h'
alias folders='du -h --max-depth=1'
alias folderssort='du -sh * | sort -h'

# Networking
alias ping='ping -c 5'
alias fastping='ping -c 100 -s.2'
alias websiteget='wget --random-wait -r -p -e robots=off -U mozilla'

# ==================== FUNCIONES ÚTILES ====================

# Git: Crear branch, hacer commit y push en un solo comando
gitquick() {
    if [ -z "$1" ]; then
        echo "Uso: gitquick 'mensaje del commit'"
        return 1
    fi
    git add .
    git commit -m "$1"
    git push
}

# Búsqueda inteligente de procesos
psgrep() {
    ps aux | grep -v grep | grep -i -e VSZ -e "$1"
}

# Matar proceso por nombre
killprocess() {
    ps aux | grep "$1" | grep -v grep | awk '{print $2}' | xargs kill -9
}

# Crear un proyecto Node.js rápidamente
npminit() {
    mkdir -p "$1" && cd "$1"
    npm init -y
    git init
    echo "node_modules/" > .gitignore
    echo "# $1" > README.md
    echo "Proyecto $1 creado"
}

# Crear un proyecto Python rápidamente
pyinit() {
    mkdir -p "$1" && cd "$1"
    python3 -m venv venv
    source venv/bin/activate
    echo "venv/" > .gitignore
    echo "__pycache__/" >> .gitignore
    echo "*.pyc" >> .gitignore
    echo "# $1" > README.md
    touch main.py
    echo "Proyecto $1 creado y venv activado"
}

# Comprimir un directorio
compress() {
    tar -czf "$1.tar.gz" "$1"
    echo "Comprimido: $1.tar.gz"
}

# Descomprimir automáticamente
uncompress() {
    if [ -f "$1" ]; then
        case "$1" in
            *.tar.bz2)   tar xjf "$1"   ;;
            *.tar.gz)    tar xzf "$1"   ;;
            *.bz2)       bunzip2 "$1"   ;;
            *.rar)       unrar x "$1"   ;;
            *.gz)        gunzip "$1"    ;;
            *.tar)       tar xf "$1"    ;;
            *.tbz2)      tar xjf "$1"   ;;
            *.tgz)       tar xzf "$1"   ;;
            *.zip)       unzip "$1"     ;;
            *.Z)         uncompress "$1";;
            *.7z)        7z x "$1"      ;;
            *)           echo "No sé cómo descomprimir '$1'" ;;
        esac
    else
        echo "'$1' no es un archivo válido"
    fi
}

# Mostrar estructura de directorios (requiere tree)
tree() {
    if command -v tree >/dev/null 2>&1; then
        command tree -L 2 "$@"
    else
        find "${1:-.}" -maxdepth 2 -print 2>/dev/null | sed -e 's|[^/]*/| |g'
    fi
}

# Generar contraseña aleatoria
genpass() {
    local length=${1:-16}
    openssl rand -base64 $length | cut -c1-$length
}

# Mostrar mi IP pública
whatsmyip() {
    echo "IP Local:  $(hostname -I | awk '{print $1}')"
    echo "IP Pública: $(curl -s ifconfig.me)"
}

# Benchmark de velocidad de comandos
benchmark() {
    time (
        for i in {1..10}; do
            eval "$@" > /dev/null 2>&1
        done
    )
}

# ==================== CONFIGURACIONES DE ENTORNO ====================

# Configuración de Node.js (NVM)
# export NVM_DIR="$HOME/.nvm"
# [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# Configuración de Python (pyenv)
# export PYENV_ROOT="$HOME/.pyenv"
# export PATH="$PYENV_ROOT/bin:$PATH"
# eval "$(pyenv init -)"

# Configuración de Go
# export GOPATH="$HOME/go"
# export PATH="$PATH:$GOPATH/bin"

# Configuración de Rust
# export PATH="$HOME/.cargo/bin:$PATH"

# Android SDK (si desarrollas para Android)
# export ANDROID_HOME="$HOME/Android/Sdk"
# export PATH="$PATH:$ANDROID_HOME/emulator"
# export PATH="$PATH:$ANDROID_HOME/tools"
# export PATH="$PATH:$ANDROID_HOME/tools/bin"
# export PATH="$PATH:$ANDROID_HOME/platform-tools"

# ==================== PLUGINS OPCIONALES ====================

# Para habilitar estos plugins, añádelos al array plugins=() en tu .zshrc

# Plugins útiles adicionales:
# - autojump: navegación rápida de directorios
# - colored-man-pages: páginas man con colores
# - extract: comando para extraer archivos
# - z: navegación inteligente de directorios
# - web-search: búsquedas rápidas en Google desde terminal

# ==================== PROMPT PERSONALIZADO ====================

# Si no usas Powerlevel10k, puedes usar un prompt personalizado simple:

# PROMPT='%F{cyan}%n@%m%f:%F{yellow}%~%f$ '

# O un prompt con git:
# autoload -Uz vcs_info
# precmd_vcs_info() { vcs_info }
# precmd_functions+=( precmd_vcs_info )
# setopt prompt_subst
# RPROMPT=\$vcs_info_msg_0_
# zstyle ':vcs_info:git:*' formats '%F{yellow}(%b)%f'
# PROMPT='%F{green}%n@%m%f:%F{blue}%~%f$ '

# ==================== ATAJOS DE TECLADO ====================

# Ctrl+Z para poner en background y traer de vuelta
fancy-ctrl-z () {
  if [[ $#BUFFER -eq 0 ]]; then
    BUFFER="fg"
    zle accept-line
  else
    zle push-input
    zle clear-screen
  fi
}
zle -N fancy-ctrl-z
bindkey '^Z' fancy-ctrl-z

# ==================== AUTO-CORRECCIÓN ====================

# Habilitar auto-corrección (comentar si no te gusta)
# setopt CORRECT
# setopt CORRECT_ALL

# ==================== OTRAS CONFIGURACIONES ====================

# Desactivar beep
unsetopt BEEP

# Permitir comentarios en el prompt interactivo
setopt INTERACTIVE_COMMENTS

# Cambiar a directorio solo escribiendo su nombre
setopt AUTO_CD

# Pushd automático
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHDMINUS

# ==================== MENSAJE DE BIENVENIDA ====================

# Descomentar para mostrar mensaje al iniciar terminal
# echo "╔════════════════════════════════════════╗"
# echo "║   🚀 Bienvenido $(whoami)!            ║"
# echo "║   📅 $(date +"%A, %d de %B %Y")       ║"
# echo "║   ⏰ $(date +"%H:%M:%S")              ║"
# echo "╚════════════════════════════════════════╝"
# echo ""
# echo "💡 Tips rápidos:"
# echo "  - Escribe 'cls' para limpiar y ver info del sistema"
# echo "  - Escribe 'zshconfig' para editar configuración"
# echo ""

# ==================== NOTAS ====================
# 
# Recuerda:
# 1. Reinicia tu terminal o ejecuta 'source ~/.zshrc' para aplicar cambios
# 2. Usa 'alias' para ver todos tus aliases
# 3. Usa 'type nombre_comando' para ver qué es un comando
# 4. Personaliza estos ejemplos según tus necesidades
#
