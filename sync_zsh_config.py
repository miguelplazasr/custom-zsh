#!/usr/bin/env python3
"""
Script para exportar/importar configuraciones de ZSH
Facilita la sincronización entre diferentes equipos
"""

import os
import sys
import json
import shutil
import argparse
from pathlib import Path
from datetime import datetime

class ZshConfigManager:
    def __init__(self):
        self.home = Path.home()
        self.config_dir = self.home / ".zsh_config_backup"
        self.config_file = self.config_dir / "config.json"
        
    def export_config(self, output_path=None):
        """Exporta todas las configuraciones de ZSH"""
        print("📤 Exportando configuraciones de ZSH...")
        
        if output_path:
            export_dir = Path(output_path)
        else:
            export_dir = self.config_dir
        
        export_dir.mkdir(parents=True, exist_ok=True)
        
        config_data = {
            "exported_at": datetime.now().isoformat(),
            "files": {}
        }
        
        # Archivos a exportar
        files_to_export = [
            (".zshrc", "zshrc"),
            (".p10k.zsh", "p10k"),
            (".zsh_history", "history"),
            (".oh-my-zsh/custom/aliases.zsh", "custom_aliases"),
            (".oh-my-zsh/custom/functions.zsh", "custom_functions"),
        ]
        
        for file_path, key in files_to_export:
            full_path = self.home / file_path
            if full_path.exists():
                # Copiar archivo
                dest_path = export_dir / f"{key}.bak"
                shutil.copy2(full_path, dest_path)
                config_data["files"][key] = str(dest_path.name)
                print(f"  ✅ Exportado: {file_path}")
            else:
                print(f"  ⚠️  No encontrado: {file_path}")
        
        # Exportar lista de plugins instalados
        plugins_dir = self.home / ".oh-my-zsh" / "custom" / "plugins"
        if plugins_dir.exists():
            plugins = [d.name for d in plugins_dir.iterdir() if d.is_dir()]
            config_data["custom_plugins"] = plugins
            print(f"  ✅ Exportados {len(plugins)} plugins personalizados")
        
        # Exportar tema actual
        themes_dir = self.home / ".oh-my-zsh" / "custom" / "themes"
        if themes_dir.exists():
            themes = [d.name for d in themes_dir.iterdir() if d.is_dir()]
            config_data["custom_themes"] = themes
            print(f"  ✅ Exportados {len(themes)} temas personalizados")
        
        # Guardar metadata
        with open(export_dir / "config.json", 'w') as f:
            json.dump(config_data, f, indent=2)
        
        print(f"\n✅ Configuraciones exportadas a: {export_dir}")
        print(f"📁 Puedes copiar esta carpeta a otros equipos")
        
        return export_dir
    
    def import_config(self, import_path=None):
        """Importa configuraciones de ZSH"""
        print("📥 Importando configuraciones de ZSH...")
        
        if import_path:
            import_dir = Path(import_path)
        else:
            import_dir = self.config_dir
        
        if not import_dir.exists():
            print(f"❌ No se encontró el directorio: {import_dir}")
            return False
        
        config_file = import_dir / "config.json"
        if not config_file.exists():
            print(f"❌ No se encontró config.json en {import_dir}")
            return False
        
        # Leer configuración
        with open(config_file, 'r') as f:
            config_data = json.load(f)
        
        print(f"  ℹ️  Configuración exportada el: {config_data.get('exported_at', 'fecha desconocida')}")
        
        # Crear backup de archivos actuales
        backup_dir = self.home / f".zsh_backup_{datetime.now().strftime('%Y%m%d_%H%M%S')}"
        backup_dir.mkdir(exist_ok=True)
        print(f"  💾 Creando backup en: {backup_dir}")
        
        # Importar archivos
        file_mapping = {
            "zshrc": ".zshrc",
            "p10k": ".p10k.zsh",
            "history": ".zsh_history",
            "custom_aliases": ".oh-my-zsh/custom/aliases.zsh",
            "custom_functions": ".oh-my-zsh/custom/functions.zsh",
        }
        
        for key, target_path in file_mapping.items():
            if key in config_data.get("files", {}):
                source_file = import_dir / config_data["files"][key]
                target_file = self.home / target_path
                
                # Backup del archivo actual
                if target_file.exists():
                    shutil.copy2(target_file, backup_dir / target_file.name)
                
                # Crear directorio si no existe
                target_file.parent.mkdir(parents=True, exist_ok=True)
                
                # Copiar archivo
                shutil.copy2(source_file, target_file)
                print(f"  ✅ Importado: {target_path}")
        
        print(f"\n✅ Configuraciones importadas exitosamente")
        print(f"  💡 Ejecuta 'source ~/.zshrc' para aplicar cambios")
        
        return True
    
    def create_sync_script(self):
        """Crea un script para sincronizar con git"""
        print("📝 Creando script de sincronización con Git...")
        
        sync_script = '''#!/bin/bash
# Script para sincronizar configuraciones de ZSH con Git

REPO_DIR="$HOME/.zsh_config_sync"
BACKUP_DIR="$HOME/.zsh_config_backup"

# Colores
GREEN='\\033[0;32m'
YELLOW='\\033[1;33m'
RED='\\033[0;31m'
NC='\\033[0m' # No Color

echo -e "${GREEN}🔄 Sincronizando configuraciones de ZSH${NC}"

# Exportar configuraciones actuales
python3 ~/.zsh_config_backup/export_import.py export

# Si el repositorio no existe, clonarlo o inicializarlo
if [ ! -d "$REPO_DIR" ]; then
    echo -e "${YELLOW}⚠️  Repositorio no encontrado${NC}"
    echo "Opciones:"
    echo "1. Inicializar nuevo repositorio local"
    echo "2. Clonar repositorio existente"
    read -p "Selecciona una opción (1/2): " option
    
    if [ "$option" = "1" ]; then
        mkdir -p "$REPO_DIR"
        cd "$REPO_DIR"
        git init
        echo -e "${GREEN}✅ Repositorio inicializado${NC}"
    elif [ "$option" = "2" ]; then
        read -p "URL del repositorio: " repo_url
        git clone "$repo_url" "$REPO_DIR"
        echo -e "${GREEN}✅ Repositorio clonado${NC}"
    fi
fi

# Copiar archivos al repositorio
cp -r "$BACKUP_DIR"/* "$REPO_DIR/"

# Commit y push
cd "$REPO_DIR"
git add .
git commit -m "Actualizar configuraciones ZSH - $(date '+%Y-%m-%d %H:%M:%S')"

echo -e "${GREEN}✅ Cambios commiteados${NC}"
echo -e "${YELLOW}💡 Ejecuta 'git push' para subir los cambios${NC}"
'''
        
        sync_script_path = self.config_dir / "sync_git.sh"
        with open(sync_script_path, 'w') as f:
            f.write(sync_script)
        
        os.chmod(sync_script_path, 0o755)
        print(f"✅ Script creado en: {sync_script_path}")
        print(f"   Ejecuta: bash {sync_script_path}")


def main():
    parser = argparse.ArgumentParser(
        description="Gestiona configuraciones de ZSH entre diferentes equipos"
    )
    parser.add_argument(
        "action",
        choices=["export", "import", "create-sync"],
        help="Acción a realizar"
    )
    parser.add_argument(
        "-p", "--path",
        help="Ruta personalizada para exportar/importar"
    )
    
    args = parser.parse_args()
    manager = ZshConfigManager()
    
    if args.action == "export":
        manager.export_config(args.path)
    elif args.action == "import":
        manager.import_config(args.path)
    elif args.action == "create-sync":
        manager.create_sync_script()


if __name__ == "__main__":
    main()
