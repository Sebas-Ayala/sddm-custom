# SDDM Custom

Tema personalizado para **SDDM (Qt6)** basado en QML con **11 presets listos para usar** (7 fondos de video `.mp4` y 4 `.gif` animados), tipografías propias incluidas, teclado virtual (`qtvirtualkeyboard`), desenfoque configurable y selector rápido desde terminal (`sddm-switch`).

---

## Galería y presets incluidos

| Preset | Vista previa | Fondo | Fuente | Panel |
| :--- | :---: | :---: | :--- | :---: |
| **`wall_2`** | ![wall_2](previews/wall_2.png) | MP4 | `KogniGear` | `right` |
| **`wall_4`** | ![wall_4](previews/wall_4.png) | MP4 | `Open Sans` | `right` |
| **`wall_5`** *(por defecto)* | ![wall_5](previews/wall_5.png) | MP4 | `Open Sans` | `right` |
| **`wall_6`** | ![wall_6](previews/wall_6.png) | MP4 | `pixelon` | `left` |
| **`wall_7`** | ![wall_7](previews/wall_7.png) | MP4 | `arcadeclassic` | `right` |
| **`wall_8`** | ![wall_8](previews/wall_8.png) | MP4 | `ESPACION` | `right` |
| **`wall_9`** | ![wall_9](previews/wall_9.png) | MP4 | `Electroharmonix` | `left` |
| **`wall_13`** | ![wall_13](previews/wall_13.png) | GIF | `ESPACION` | `left` |
| **`wall_27`** | ![wall_27](previews/wall_27.png) | GIF | `Thunderman` | `right` |
| **`wall_29`** | ![wall_29](previews/wall_29.png) | GIF | `arcadeclassic` | `right` |
| **`wall_30`** | ![wall_30](previews/wall_30.png) | GIF | `KogniGear` | `right` |

---

## Dependencias

Este tema requiere **SDDM con Qt6** y soporte multimedia para reproducir videos `.mp4` y `.gif`.

### Arch Linux / derivadas
```bash
sudo pacman -S --needed sddm qt6-svg qt6-virtualkeyboard qt6-multimedia-ffmpeg
```

### Fedora
```bash
sudo dnf install sddm qt6-qtsvg qt6-qtvirtualkeyboard qt6-qtmultimedia
```

### Debian / Ubuntu (con Qt6)
```bash
sudo apt install sddm qt6-svg-plugins qml6-module-qtquick-virtualkeyboard qml6-module-qtmultimedia
```

---

## Instalación rápida (recomendada)

Clona el repositorio y ejecuta [`install.sh`](install.sh):

```bash
git clone https://github.com/Sebas-Ayala/sddm-custom.git
cd sddm-custom

# Instala con el preset por defecto (wall_5) e instala dependencias con pacman:
./install.sh

# Elegir otro preset inicial (ej. wall_27):
./install.sh wall_27

# Habilitar sddm.service automáticamente (si vienes de GDM/LightDM):
./install.sh --enable-dm

# Ver todos los presets disponibles:
./install.sh --list
```

### Qué hace `install.sh`
1. Instala SDDM y módulos Qt6 necesarios en Arch Linux (puede omitirse con `--no-deps`).
2. Copia el tema a `/usr/share/sddm/themes/sddm-custom`.
3. Instala las tipografías de [`Fonts/`](Fonts/) en `/usr/share/fonts/sddm-custom` y actualiza la caché (`fc-cache`).
4. Configura `/etc/sddm.conf` (`Current=sddm-custom`) y `/etc/sddm.conf.d/virtualkbd.conf` (`InputMethod=qtvirtualkeyboard`).
5. Crea el comando `/usr/local/bin/sddm-switch` apuntando a [`switch-theme.sh`](switch-theme.sh).

---

## Instalación manual

1. **Copia el tema al directorio de SDDM:**
   ```bash
   sudo mkdir -p /usr/share/sddm/themes/sddm-custom
   sudo cp -r Assets Backgrounds Components Fonts previews Themes Main.qml metadata.desktop switch-theme.sh /usr/share/sddm/themes/sddm-custom/
   sudo chmod +x /usr/share/sddm/themes/sddm-custom/switch-theme.sh
   ```

2. **Instala las fuentes:**
   ```bash
   sudo mkdir -p /usr/share/fonts/sddm-custom
   sudo cp -r Fonts/* /usr/share/fonts/sddm-custom/
   sudo fc-cache -f /usr/share/fonts/sddm-custom
   ```

3. **Activa el tema en SDDM:**
   ```bash
   printf '[Theme]\nCurrent=sddm-custom\n' | sudo tee /etc/sddm.conf
   sudo mkdir -p /etc/sddm.conf.d
   printf '[General]\nInputMethod=qtvirtualkeyboard\n' | sudo tee /etc/sddm.conf.d/virtualkbd.conf
   ```

4. *(Solo si aún no usas SDDM)* Habilita el servicio:
   ```bash
   sudo systemctl enable sddm.service
   ```

---

## Cambiar de fondo y previsualizar

### Cambiar preset activo
Puedes usar el menú interactivo o pasar el nombre directamente:
```bash
sddm-switch
# o directo:
sddm-switch wall_6
```
Si no creaste el enlace simbólico global, ejecuta [`switch-theme.sh`](switch-theme.sh) desde `/usr/share/sddm/themes/sddm-custom/switch-theme.sh`.

### Previsualizar sin reiniciar
```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/sddm-custom
```

---

## Estructura del repositorio

```text
sddm-custom/
├── README.md
├── install.sh              # Instalador para Arch y otras distros
├── switch-theme.sh         # Selector rápido de presets (*.conf)
├── metadata.desktop        # Metadatos y ConfigFile activo de SDDM
├── Main.qml                # Escena principal Qt6 / Video / Blur / Teclado virtual
├── Assets/                 # Iconos SVG del formulario y botones del sistema
├── Backgrounds/            # Videos MP4, GIFs animados y placeholders PNG
├── Components/             # Componentes QML (LoginForm, Clock, Input, SystemButtons...)
├── Fonts/                  # Tipografías incluidas por preset
├── Themes/                 # 11 configuraciones (.conf) independientes
└── previews/               # Vistas previas estáticas para documentación
```

---

## Licencia

Distribuido bajo licencia **GPL-3.0-or-later** (derivado de la estructura de `sddm-astronaut-theme`).
