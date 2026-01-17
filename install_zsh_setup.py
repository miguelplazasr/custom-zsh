#!/usr/bin/env python3
"""
Script para instalar y configurar ZSH con Oh My Zsh
Mantiene configuraciones consistentes entre diferentes equipos
"""

import os
import subprocess
import sys
import shutil
from pathlib import Path

class ZshInstaller:
    def __init__(self):
        self.home = Path.home()
        self.zsh_custom = self.home / ".oh-my-zsh" / "custom"
        
    def run_command(self, command, shell=False):
        """Ejecuta un comando y maneja errores"""
        try:
            if shell:
                result = subprocess.run(command, shell=True, check=True, 
                                      capture_output=True, text=True)
            else:
                result = subprocess.run(command, check=True, 
                                      capture_output=True, text=True)
            return result.stdout
        except subprocess.CalledProcessError as e:
            print(f"❌ Error ejecutando: {command}")
            print(f"   {e.stderr}")
            return None
    
    def check_sudo(self):
        """Verifica si el usuario tiene permisos sudo"""
        result = self.run_command("sudo -n true", shell=True)
        if result is None:
            print("⚠️  Este script requiere permisos sudo")
            sys.exit(1)
    
    def install_zsh(self):
        """Instala ZSH según el sistema operativo"""
        print("📦 Instalando ZSH...")
        
        # Detectar sistema operativo
        if shutil.which("apt"):
            self.run_command("sudo apt update", shell=True)
            self.run_command("sudo apt install -y zsh", shell=True)
        elif shutil.which("yum"):
            self.run_command("sudo yum install -y zsh", shell=True)
        elif shutil.which("pacman"):
            self.run_command("sudo pacman -S --noconfirm zsh", shell=True)
        elif shutil.which("brew"):
            self.run_command("brew install zsh", shell=True)
        else:
            print("❌ No se pudo detectar el gestor de paquetes")
            sys.exit(1)
        
        print("✅ ZSH instalado correctamente")
    
    def install_oh_my_zsh(self):
        """Instala Oh My Zsh"""
        print("📦 Instalando Oh My Zsh...")
        
        oh_my_zsh_dir = self.home / ".oh-my-zsh"
        if oh_my_zsh_dir.exists():
            print("⚠️  Oh My Zsh ya está instalado")
            return
        
        install_script = 'sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended'
        self.run_command(install_script, shell=True)
        print("✅ Oh My Zsh instalado correctamente")
    
    def install_plugins(self):
        """Instala plugins populares de ZSH"""
        print("🔌 Instalando plugins...")
        
        plugins_dir = self.zsh_custom / "plugins"
        plugins_dir.mkdir(parents=True, exist_ok=True)
        
        # zsh-autosuggestions
        autosuggestions_dir = plugins_dir / "zsh-autosuggestions"
        if not autosuggestions_dir.exists():
            print("  - Instalando zsh-autosuggestions...")
            self.run_command([
                "git", "clone",
                "https://github.com/zsh-users/zsh-autosuggestions",
                str(autosuggestions_dir)
            ])
        
        # zsh-syntax-highlighting
        syntax_dir = plugins_dir / "zsh-syntax-highlighting"
        if not syntax_dir.exists():
            print("  - Instalando zsh-syntax-highlighting...")
            self.run_command([
                "git", "clone",
                "https://github.com/zsh-users/zsh-syntax-highlighting",
                str(syntax_dir)
            ])
        
        # zsh-completions
        completions_dir = plugins_dir / "zsh-completions"
        if not completions_dir.exists():
            print("  - Instalando zsh-completions...")
            self.run_command([
                "git", "clone",
                "https://github.com/zsh-users/zsh-completions",
                str(completions_dir)
            ])
        
        print("✅ Plugins instalados correctamente")
    
    def install_powerlevel10k(self):
        """Instala el tema Powerlevel10k"""
        print("🎨 Instalando tema Powerlevel10k...")
        
        themes_dir = self.zsh_custom / "themes"
        themes_dir.mkdir(parents=True, exist_ok=True)
        
        p10k_dir = themes_dir / "powerlevel10k"
        if not p10k_dir.exists():
            self.run_command([
                "git", "clone", "--depth=1",
                "https://github.com/romkatv/powerlevel10k.git",
                str(p10k_dir)
            ])
            print("✅ Powerlevel10k instalado correctamente")
        else:
            print("⚠️  Powerlevel10k ya está instalado")
    
    def create_zshrc(self):
        """Crea el archivo .zshrc con configuraciones personalizadas"""
        print("📝 Configurando .zshrc...")
        
        zshrc_content = '''# Path to oh-my-zsh installation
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
)

# Cargar Oh My Zsh
source $ZSH/oh-my-zsh.sh

# ===== CONFIGURACIONES PERSONALIZADAS =====

# Historial
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE

# Auto-completado
autoload -U compinit && compinit

# Aliases personalizados
alias ls='ls --color=auto'
alias ll='ls -lh'
alias la='ls -lha'
alias l='ls -CF'
alias lsd='find . -maxdepth 1 -type d -exec ls -lhd {} \;'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias gst='git status'
alias gbr='git branch'
alias gco='git checkout'
alias gaa='git add'
alias gci='git commit'
alias gps='git push'
alias gpl='git pull'
alias gl='git log --oneline --graph --decorate'
alias gd='git diff'
alias update='sudo apt update && sudo apt upgrade -y'
alias zshconfig='nano ~/.zshrc'
alias reload='source ~/.zshrc'

# Variables de entorno personalizadas
export EDITOR='nano'
export VISUAL='nano'

# Configuración de colores para ls
export CLICOLOR=1
export LSCOLORS=GxFxCxDxBxegedabagaced
export LS_COLORS='no=00:fi=00:di=01;34:ln=01;36:pi=40;33:so=01;35:do=01;35:bd=40;33;01:cd=40;33;01:or=40;31;01:ex=01;32:*.bak=01;33:*.backup=01;33:*.tar=01;31:*.tgz=01;31:*.zip=01;31:*.gz=01;31:*.bz2=01;31:*.jpg=01;35:*.jpeg=01;35:*.gif=01;35:*.png=01;35:*.mp3=01;35:*.mp4=01;35:'

# Path personalizado (añade tus rutas aquí)
# export PATH="$HOME/bin:$PATH"

# ===== FUNCIONES PERSONALIZADAS =====

# Función para crear y entrar en un directorio
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Función para extraer archivos comprimidos
extract() {
    if [ -f $1 ] ; then
        case $1 in
            *.tar.bz2)   tar xjf $1     ;;
            *.tar.gz)    tar xzf $1     ;;
            *.bz2)       bunzip2 $1     ;;
            *.rar)       unrar e $1     ;;
            *.gz)        gunzip $1      ;;
            *.tar)       tar xf $1      ;;
            *.tbz2)      tar xjf $1     ;;
            *.tgz)       tar xzf $1     ;;
            *.zip)       unzip $1       ;;
            *.Z)         uncompress $1  ;;
            *.7z)        7z x $1        ;;
            *)     echo "'$1' no se puede extraer con extract()" ;;
        esac
    else
        echo "'$1' no es un archivo válido"
    fi
}

# Cargar Powerlevel10k si existe
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
'''
        
        zshrc_path = self.home / ".zshrc"
        backup_path = self.home / ".zshrc.backup"
        
        # Backup del .zshrc existente
        if zshrc_path.exists():
            shutil.copy(zshrc_path, backup_path)
            print(f"  ℹ️  Backup guardado en {backup_path}")
        
        with open(zshrc_path, 'w') as f:
            f.write(zshrc_content)
        
        print("✅ Archivo .zshrc configurado")
    
    def set_default_shell(self):
        """Establece ZSH como shell por defecto"""
        print("🔧 Configurando ZSH como shell por defecto...")
        
        zsh_path = shutil.which("zsh")
        if not zsh_path:
            print("❌ No se encontró ZSH instalado")
            return
        
        current_shell = os.environ.get('SHELL', '')
        if current_shell == zsh_path:
            print("✅ ZSH ya es tu shell por defecto")
            return
        
        try:
            subprocess.run(["chsh", "-s", zsh_path], check=True)
            print("✅ ZSH establecido como shell por defecto")
            print("⚠️  Cierra sesión y vuelve a entrar para aplicar cambios")
        except subprocess.CalledProcessError:
            print("⚠️  No se pudo cambiar el shell por defecto automáticamente")
            print(f"   Ejecuta manualmente: chsh -s {zsh_path}")
    
    def install_fonts(self):
        """Instala fuentes recomendadas para Powerlevel10k"""
        print("🔤 Instalando fuentes Nerd Fonts...")
        
        fonts_dir = self.home / ".local" / "share" / "fonts"
        fonts_dir.mkdir(parents=True, exist_ok=True)
        
        print("  ℹ️  Para mejor experiencia, instala manualmente:")
        print("     https://github.com/romkatv/powerlevel10k#fonts")
        print("     Fuente recomendada: MesloLGS NF")
    
    def run(self):
        """Ejecuta la instalación completa"""
        print("=" * 60)
        print("🚀 Instalador de ZSH con Oh My Zsh")
        print("=" * 60)
        print()
        
        # Verificar git
        if not shutil.which("git"):
            print("❌ Git no está instalado. Por favor instálalo primero.")
            sys.exit(1)
        
        # Verificar curl
        if not shutil.which("curl"):
            print("❌ curl no está instalado. Por favor instálalo primero.")
            sys.exit(1)
        
        try:
            self.install_zsh()
            self.install_oh_my_zsh()
            self.install_plugins()
            self.install_powerlevel10k()
            self.create_zshrc()
            self.install_fonts()
            self.set_default_shell()
            
            print()
            print("=" * 60)
            print("✅ ¡Instalación completada exitosamente!")
            print("=" * 60)
            print()
            print("📋 Próximos pasos:")
            print("1. Cierra esta terminal y abre una nueva")
            print("2. Ejecuta 'p10k configure' para personalizar Powerlevel10k")
            print("3. Edita ~/.zshrc para añadir más personalizaciones")
            print()
            print("💡 Comandos útiles:")
            print("  - zshconfig: Editar configuración")
            print("  - reload: Recargar configuración")
            print("  - p10k configure: Configurar tema")
            print()
            
        except Exception as e:
            print(f"❌ Error durante la instalación: {e}")
            sys.exit(1)


if __name__ == "__main__":
    installer = ZshInstaller()
    installer.run()
