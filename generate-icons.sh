#!/bin/bash

# ToniPad Icon Generator
# Uso: ./generate-icons.sh caminho/para/imagen.png

set -e

if [ -z "$1" ]; then
    echo "Uso: $0 caminho/para/imagen.png"
    echo "Exemplo: $0 icon-1024.png"
    exit 1
fi

SOURCE="$1"

if [ ! -f "$SOURCE" ]; then
    echo "Erro: Arquivo não encontrado: $SOURCE"
    exit 1
fi

ICON_DIR="Sources/ToniPad/Assets.xcassets/AppIcon.appiconset"
mkdir -p "$ICON_DIR"

echo "Gerando ícones a partir de: $SOURCE"

# Função para redimensionar
resize() {
    local src="$1"
    local dst="$2"
    local size="$3"
    sips -z "$size" "$size" "$src" --out "$dst" >/dev/null 2>&1
    echo "  ✓ $dst (${size}x${size})"
}

# 16x16 @1x
resize "$SOURCE" "$ICON_DIR/icon_16x16.png" 16

# 16x16 @2x = 32x32
resize "$SOURCE" "$ICON_DIR/icon_16x16@2x.png" 32

# 32x32 @1x
resize "$SOURCE" "$ICON_DIR/icon_32x32.png" 32

# 128x128 @1x
resize "$SOURCE" "$ICON_DIR/icon_128x128.png" 128

# 128x128 @2x = 256x256
resize "$SOURCE" "$ICON_DIR/icon_128x128@2x.png" 256

# 256x256 @1x
resize "$SOURCE" "$ICON_DIR/icon_256x256.png" 256

# 256x256 @2x = 512x512
resize "$SOURCE" "$ICON_DIR/icon_256x256@2x.png" 512

# 512x512 @1x
resize "$SOURCE" "$ICON_DIR/icon_512x512.png" 512

# 512x512 @2x = 1024x1024
resize "$SOURCE" "$ICON_DIR/icon_512x512@2x.png" 1024

echo ""
echo "Todos os ícones gerados em: $ICON_DIR"
echo "Execute 'make bundle' para rebuild do app."
