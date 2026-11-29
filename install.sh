#!/usr/bin/env bash
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_NAME="sddm-custom"
DST_DIR="/usr/share/sddm/themes/$THEME_NAME"
THEMES=("wall_2" "wall_4" "wall_5" "wall_6" "wall_7" "wall_8" "wall_9" "wall_13" "wall_27" "wall_29" "wall_30")

usage() {
  cat <<EOF
Uso: $(basename "$0") [OPCIONES] [PRESET]

Instala '$THEME_NAME' en $DST_DIR, sus fuentes y la configuración de SDDM.

Opciones:
  PRESET          Preset inicial (ej. wall_5, wall_27). Por defecto: wall_5
  --list          Lista los 11 presets disponibles
  --enable-dm     Habilita sddm.service (desactiva gdm/lightdm/lxdm si estuvieran activos)
  --no-deps       Omite la instalación automática de paquetes con pacman
  -h, --help      Muestra esta ayuda
EOF
}

PRESET="wall_5"
ENABLE_DM=0
INSTALL_DEPS=1

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    --list)
      printf '%s\n' "${THEMES[@]}"
      exit 0
      ;;
    --enable-dm)
      ENABLE_DM=1
      shift
      ;;
    --no-deps)
      INSTALL_DEPS=0
      shift
      ;;
    *)
      PRESET="${1%.conf}"
      shift
      ;;
  esac
done

if [ ! -f "$SRC_DIR/Themes/$PRESET.conf" ]; then
  echo "Error: el preset '$PRESET' no existe en $SRC_DIR/Themes/" >&2
  echo "Disponibles: ${THEMES[*]}" >&2
  exit 1
fi

if [ "$INSTALL_DEPS" -eq 1 ]; then
  if command -v pacman >/dev/null 2>&1; then
    echo "==> Instalando SDDM y dependencias Qt6 (Arch Linux)..."
    sudo pacman -S --needed sddm qt6-svg qt6-virtualkeyboard qt6-multimedia-ffmpeg
  else
    echo "Nota: no se detectó pacman. Asegúrate de tener instalados: sddm, Qt6 SVG, Qt6 VirtualKeyboard y Qt6 Multimedia (ffmpeg)."
  fi
fi

echo "==> Copiando tema '$THEME_NAME' a $DST_DIR..."
sudo rm -rf "$DST_DIR"
sudo mkdir -p "$DST_DIR"
for item in Assets Backgrounds Components Fonts previews Themes Main.qml metadata.desktop switch-theme.sh; do
  if [ -e "$SRC_DIR/$item" ]; then
    sudo cp -r "$SRC_DIR/$item" "$DST_DIR/"
  fi
done
sudo chmod +x "$DST_DIR/switch-theme.sh"
sudo sed -i "s|^ConfigFile=.*|ConfigFile=Themes/$PRESET.conf|" "$DST_DIR/metadata.desktop"

if [ -d "$SRC_DIR/Fonts" ]; then
  echo "==> Instalando fuentes personalizadas en /usr/share/fonts/$THEME_NAME..."
  sudo mkdir -p "/usr/share/fonts/$THEME_NAME"
  sudo cp -r "$SRC_DIR/Fonts"/* "/usr/share/fonts/$THEME_NAME/"
  sudo fc-cache -f "/usr/share/fonts/$THEME_NAME"
fi

echo "==> Configurando /etc/sddm.conf y teclado virtual..."
if [ -f /etc/sddm.conf ] && grep -q '^Current=' /etc/sddm.conf; then
  sudo sed -i "s|^Current=.*|Current=$THEME_NAME|" /etc/sddm.conf
else
  printf '[Theme]\nCurrent=%s\n' "$THEME_NAME" | sudo tee /etc/sddm.conf >/dev/null
fi
sudo mkdir -p /etc/sddm.conf.d
printf '[General]\nInputMethod=qtvirtualkeyboard\n' | sudo tee /etc/sddm.conf.d/virtualkbd.conf >/dev/null

echo "==> Instalando comando rápido /usr/local/bin/sddm-switch..."
sudo ln -sf "$DST_DIR/switch-theme.sh" /usr/local/bin/sddm-switch

if [ "$ENABLE_DM" -eq 1 ]; then
  echo "==> Habilitando sddm.service..."
  for dm in gdm.service lightdm.service lxdm.service display-manager.service; do
    sudo systemctl disable "$dm" 2>/dev/null || true
  done
  sudo systemctl enable sddm.service
fi

echo ""
echo "Listo! Tema instalado en $DST_DIR (preset activo: $PRESET)."
echo "  - Cambiar preset luego:   sddm-switch"
echo "  - Previsualizar en vivo:  sddm-greeter-qt6 --test-mode --theme $DST_DIR"
if [ "$ENABLE_DM" -eq 0 ]; then
  echo "  - Si aún no usas SDDM:   sudo systemctl enable sddm.service (o ejecuta ./install.sh --enable-dm)"
fi
