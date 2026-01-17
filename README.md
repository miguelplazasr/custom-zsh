# 🚀 Instalador y Sincronizador de ZSH

Scripts en Python para instalar ZSH, Oh My Zsh y mantener configuraciones consistentes entre todos tus equipos.

## 📋 Contenido

- `install_zsh_setup.py` - Instalador completo de ZSH con Oh My Zsh
- `sync_zsh_config.py` - Gestor de configuraciones para sincronizar entre equipos

## ✨ Características

### Instalación automática de:
- ✅ ZSH
- ✅ Oh My Zsh
- ✅ Powerlevel10k (tema moderno)
- ✅ Plugins esenciales:
  - zsh-autosuggestions
  - zsh-syntax-highlighting
  - zsh-completions
- ✅ Configuración personalizada (.zshrc)
- ✅ Aliases útiles
- ✅ Funciones personalizadas

### Sincronización:
- 📤 Exportar configuraciones
- 📥 Importar configuraciones
- 🔄 Sincronización con Git (opcional)

## 🎯 Uso Rápido

### 1️⃣ Instalación en un equipo nuevo

```bash
# Descargar el script
wget https://ruta-a-tu-repo/install_zsh_setup.py
# o
curl -O https://ruta-a-tu-repo/install_zsh_setup.py

# Dar permisos de ejecución
chmod +x install_zsh_setup.py

# Ejecutar instalación
python3 install_zsh_setup.py
```

O si ya tienes los archivos:

```bash
python3 install_zsh_setup.py
```

### 2️⃣ Exportar tu configuración actual

```bash
# Exportar a la ubicación por defecto (~/.zsh_config_backup)
python3 sync_zsh_config.py export

# O exportar a una ubicación específica
python3 sync_zsh_config.py export -p /ruta/a/exportar
```

### 3️⃣ Importar configuración en otro equipo

```bash
# Copiar la carpeta de configuración al nuevo equipo
scp -r ~/.zsh_config_backup usuario@otro-equipo:~/

# En el nuevo equipo, importar
python3 sync_zsh_config.py import

# O desde una ubicación específica
python3 sync_zsh_config.py import -p /ruta/de/importacion
```

### 4️⃣ Sincronizar con Git (avanzado)

```bash
# Crear script de sincronización
python3 sync_zsh_config.py create-sync

# Usar el script creado
bash ~/.zsh_config_backup/sync_git.sh
```

## 📦 Requisitos Previos

Antes de ejecutar el instalador, asegúrate de tener:

```bash
# En sistemas Debian/Ubuntu
sudo apt install git curl python3

# En sistemas Red Hat/Fedora
sudo yum install git curl python3

# En sistemas Arch
sudo pacman -S git curl python

# En macOS
brew install git curl python3
```

## 🔧 Personalización

### Modificar plugins

Edita el archivo `install_zsh_setup.py` en la sección `create_zshrc()`:

```python
plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
    # Añade más plugins aquí
    docker
    kubectl
    npm
)
```

### Añadir aliases personalizados

Edita `~/.zshrc` después de la instalación:

```bash
# Tus aliases personalizados
alias micomando='comando largo'
alias deploy='bash ~/scripts/deploy.sh'
```

### Cambiar tema

En `~/.zshrc`:

```bash
# Opciones de tema
ZSH_THEME="robbyrussell"           # Tema por defecto
ZSH_THEME="agnoster"               # Tema popular
ZSH_THEME="powerlevel10k/powerlevel10k"  # Tema moderno (recomendado)
```

## 🎨 Configurar Powerlevel10k

Después de la instalación, ejecuta:

```bash
p10k configure
```

Esto iniciará un asistente interactivo para personalizar:
- Estilo de prompt
- Iconos
- Colores
- Segmentos de información

## 📁 Estructura de archivos exportados

```
~/.zsh_config_backup/
├── config.json          # Metadata de la configuración
├── zshrc.bak           # Tu archivo .zshrc
├── p10k.bak            # Configuración de Powerlevel10k
├── history.bak         # Historial de comandos
├── custom_aliases.bak  # Aliases personalizados
└── custom_functions.bak # Funciones personalizadas
```

## 🔄 Flujo de trabajo recomendado

### Para el primer equipo:

1. Ejecutar `install_zsh_setup.py`
2. Personalizar tu ZSH como desees
3. Ejecutar `sync_zsh_config.py export`
4. Subir la carpeta a Git/Dropbox/Drive

### Para equipos adicionales:

1. Ejecutar `install_zsh_setup.py` (instalación base)
2. Descargar tu carpeta de configuración
3. Ejecutar `sync_zsh_config.py import`
4. ¡Listo! Terminal idéntica

## 💡 Comandos útiles incluidos

Después de la instalación, tendrás estos comandos:

```bash
# Navegación
ll              # ls -lah
..              # cd ..
...             # cd ../..
mkcd nombre     # crear y entrar en directorio

# Git
gs              # git status
ga              # git add
gc              # git commit
gp              # git push
gl              # git log bonito
gd              # git diff

# Configuración
zshconfig       # editar .zshrc
reload          # recargar .zshrc

# Extracción de archivos
extract archivo.zip  # extrae cualquier archivo comprimido
```

## 🐛 Solución de problemas

### ZSH no es el shell por defecto

```bash
chsh -s $(which zsh)
# Cerrar sesión y volver a entrar
```

### Los iconos no se muestran correctamente

Instala una Nerd Font:
- [MesloLGS NF](https://github.com/romkatv/powerlevel10k#fonts) (recomendada)
- Configúrala en tu terminal

### Permisos denegados

```bash
chmod +x install_zsh_setup.py
chmod +x sync_zsh_config.py
```

### El tema no se aplica

```bash
source ~/.zshrc
# o reiniciar la terminal
```

## 🔐 Seguridad

- ⚠️ **NO incluyas información sensible** en tus archivos de configuración
- 🔒 Si usas Git, considera usar un repositorio privado
- 🔑 No exportes archivos con tokens o claves API

## 🤝 Contribuir

Mejoras sugeridas:
- Añade más plugins útiles
- Crea temas personalizados
- Comparte tus aliases favoritos

## 📝 Notas adicionales

### Compatibilidad

- ✅ Linux (Debian, Ubuntu, Fedora, Arch)
- ✅ macOS
- ✅ WSL2 (Windows Subsystem for Linux)

### Backup automático

El script crea backups automáticos:
- `.zshrc.backup` antes de sobrescribir
- `.zsh_backup_TIMESTAMP` al importar configuraciones

## 📚 Recursos adicionales

- [Oh My Zsh Documentation](https://github.com/ohmyzsh/ohmyzsh)
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k)
- [Awesome ZSH Plugins](https://github.com/unixorn/awesome-zsh-plugins)

## 📄 Licencia

Libre para uso personal y comercial. Modifica según tus necesidades.

---

**¿Preguntas o problemas?** Abre un issue o contribuye con mejoras.

🌟 **¡Disfruta de tu terminal mejorada!**
