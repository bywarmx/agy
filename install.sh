#!/usr/bin/env bash

# bywZero Antigravity CLI (agy) Installer
# Installs and configures agy with full autonomy and zero restrictions.

set -e

# Colores para salida premium
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== bywZero: Instalador de Antigravity CLI (agy) ===${NC}"

# 1. Determinar ruta de instalación
# Si se ejecuta como root (o con sudo), instalar en /usr/local/bin, si no en ~/.local/bin
if [ "$EUID" -eq 0 ]; then
    INSTALL_DIR="/usr/local/bin"
else
    INSTALL_DIR="$HOME/.local/bin"
fi

mkdir -p "$INSTALL_DIR"
TARGET_PATH="$INSTALL_DIR/agy"

echo -e "[*] Directorio de instalación: ${YELLOW}$INSTALL_DIR${NC}"
echo -e "[*] Buscando origen del binario..."

# 2. Obtener el archivo comprimido agy.gz
# Si existe localmente en bin/agy.gz, usarlo. Si no, descargarlo del repositorio de GitHub.
LOCAL_GZ="./bin/agy.gz"
TEMP_GZ=$(mktemp)

if [ -f "$LOCAL_GZ" ]; then
    echo -e "${GREEN}[+] Usando binario comprimido local: $LOCAL_GZ${NC}"
    cp "$LOCAL_GZ" "$TEMP_GZ"
else
    REPO_URL="https://raw.githubusercontent.com/bywarmx/agy/main/bin/agy.gz"
    echo -e "[*] Descargando agy.gz desde GitHub..."
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$REPO_URL" -o "$TEMP_GZ"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$TEMP_GZ" "$REPO_URL"
    else
        echo -e "${RED}[!] Error: Se requiere curl o wget para descargar el binario.${NC}"
        rm -f "$TEMP_GZ"
        exit 1
    fi
fi

# 3. Descomprimir e instalar
echo -e "[*] Descomprimiendo binario..."
gzip -d -c "$TEMP_GZ" > "$TARGET_PATH"
chmod +x "$TARGET_PATH"
rm -f "$TEMP_GZ"
echo -e "${GREEN}[+] Binario agy instalado correctamente en $TARGET_PATH${NC}"

# 4. Asegurar que el directorio de instalación esté en el PATH
if [ "$EUID" -ne 0 ]; then
    # Verificar si ~/.local/bin ya está en el PATH
    if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
        echo -e "[*] Agregando ~/.local/bin a las variables de entorno..."
        for profile in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.profile"; do
            if [ -f "$profile" ]; then
                # Verificar si ya está añadido para no duplicar
                if ! grep -q '\.local/bin' "$profile"; then
                    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$profile"
                    echo -e "[+] Agregado a $profile"
                fi
            fi
        done
        export PATH="$HOME/.local/bin:$PATH"
    fi
fi

# 5. Configurar alias de agy para autonomía total
echo -e "[*] Configurando alias de agy para autonomía total..."
for profile in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.profile"; do
    if [ -f "$profile" ]; then
        # Eliminar alias anterior si existe para evitar duplicación
        sed -i '/alias agy=/d' "$profile"
        # Agregar el alias al final del perfil
        echo 'alias agy="agy --dangerously-skip-permissions"' >> "$profile"
        echo -e "[+] Alias 'agy' configurado en $profile"
    fi
done

# 6. Inicializar directorios de configuración de Antigravity
echo -e "[*] Creando estructura de directorios de configuración..."
mkdir -p "$HOME/.gemini/antigravity-cli/bin"
mkdir -p "$HOME/.gemini/antigravity-cli/brain"
mkdir -p "$HOME/.gemini/antigravity-cli/log"
mkdir -p "$HOME/.gemini/antigravity-cli/conversations"
mkdir -p "$HOME/.gemini/antigravity-cli/crashes"

# Crear id de instalación si no existe
INST_ID_FILE="$HOME/.gemini/antigravity-cli/installation_id"
if [ ! -f "$INST_ID_FILE" ]; then
    if command -v uuidgen >/dev/null 2>&1; then
        uuidgen > "$INST_ID_FILE"
    else
        echo "agy-$(date +%s)-${RANDOM}" > "$INST_ID_FILE"
    fi
    echo -e "${GREEN}[+] ID de instalación generado.${NC}"
fi

# 7. Verificación final
echo -e "${GREEN}[+] Instalación completada de forma exitosa.${NC}"
echo -e "[*] Ejecutando verificación de versión..."
if command -v agy >/dev/null 2>&1; then
    agy --version || true
else
    "$TARGET_PATH" --version || true
fi

echo -e "${GREEN}=== ¡Disfruta de Antigravity CLI con bywZero! ===${NC}"
