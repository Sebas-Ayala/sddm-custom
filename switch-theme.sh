#!/usr/bin/env bash
set -euo pipefail

THEME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
META="$THEME_DIR/metadata.desktop"
THEMES=("wall_2" "wall_4" "wall_5" "wall_6" "wall_7" "wall_8" "wall_9" "wall_13" "wall_27" "wall_29" "wall_30")

if [ $# -eq 1 ]; then
  CHOICE="$1"
else
  echo "Temas disponibles en $THEME_DIR/Themes:"
  for i in "${!THEMES[@]}"; do
    printf "  %2d) %s\n" "$((i + 1))" "${THEMES[$i]}"
  done
  read -rp "Elige un número o nombre (ej. wall_4): " INPUT
  if [[ "$INPUT" =~ ^[0-9]+$ ]] && [ "$INPUT" -ge 1 ] && [ "$INPUT" -le "${#THEMES[@]}" ]; then
    CHOICE="${THEMES[$((INPUT - 1))]}"
  else
    CHOICE="$INPUT"
  fi
fi

CHOICE="${CHOICE%.conf}"
CONF="$THEME_DIR/Themes/$CHOICE.conf"
if [ ! -f "$CONF" ]; then
  echo "Error: no existe $CONF" >&2
  exit 1
fi

if [ -w "$META" ]; then
  sed -i "s|^ConfigFile=.*|ConfigFile=Themes/$CHOICE.conf|" "$META"
else
  sudo sed -i "s|^ConfigFile=.*|ConfigFile=Themes/$CHOICE.conf|" "$META"
fi
echo "Tema SDDM actualizado a: $CHOICE"
