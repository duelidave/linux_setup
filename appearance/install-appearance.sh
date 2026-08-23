#!/bin/bash
set -euo pipefail

# =============================================================================
# Aussehen einrichten: GTK-/Icon-Theme, Terminal-Font, GNOME Extensions.
# Grundeinstellungen kommen aus appearance/themes.conf. Mehrfaches Ausfuehren
# ist ok (idempotent).
#
# Usage: install-appearance.sh [--theme tokyonight|nordic]
# =============================================================================

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'
info()  { echo -e "  ${GREEN}[OK]${NC} $1"; }
warn()  { echo -e "  ${YELLOW}[!!]${NC} $1"; }
step()  { echo -e "\n${GREEN}=== $1 ===${NC}"; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONF="$SCRIPT_DIR/themes.conf"
if [ ! -f "$CONF" ]; then
    warn "themes.conf nicht gefunden, breche ab: $CONF"
    exit 1
fi
# shellcheck source=themes.conf
source "$CONF"

GTK_THEME="${GTK_THEME_DEFAULT:-tokyonight}"
while [ $# -gt 0 ]; do
    case "$1" in
        --theme)
            GTK_THEME="$2"
            shift 2
            ;;
        *)
            warn "Unbekannte Option: $1"
            shift
            ;;
    esac
done

USER_HOME="$HOME"
THEMES_DIR="$USER_HOME/.themes"
FONTS_DIR="$USER_HOME/.local/share/fonts"
mkdir -p "$THEMES_DIR" "$FONTS_DIR"

# --- GTK-Theme ---
step "GTK-Theme ($GTK_THEME)"

install_tokyonight() {
    if ! command -v sassc &>/dev/null; then
        sudo apt install -y sassc gtk2-engines-murrine gnome-themes-extra
    fi
    local src_dir
    src_dir="$(mktemp -d)"
    git clone --depth 1 https://github.com/Fausto-Korpsvart/Tokyonight-GTK-Theme "$src_dir"
    (cd "$src_dir/themes" && ./install.sh -d "$THEMES_DIR" -t default -c dark -l)
    rm -rf "$src_dir"
    GTK_THEME_NAME="Tokyonight-Dark"
}

install_nordic() {
    rm -rf "$THEMES_DIR/Nordic"
    git clone --depth 1 https://github.com/EliverLara/Nordic "$THEMES_DIR/Nordic"
    GTK_THEME_NAME="Nordic"
}

case "$GTK_THEME" in
    tokyonight)
        install_tokyonight
        ;;
    nordic)
        install_nordic
        ;;
    *)
        warn "Unbekanntes Theme '$GTK_THEME' (erlaubt: tokyonight, nordic), uebersprungen"
        GTK_THEME_NAME=""
        ;;
esac

if [ -n "${GTK_THEME_NAME:-}" ]; then
    gsettings set org.gnome.desktop.interface gtk-theme "$GTK_THEME_NAME"
    gsettings set org.gnome.desktop.wm.preferences theme "$GTK_THEME_NAME" 2>/dev/null || true
    gsettings set org.gnome.shell.extensions.user-theme name "$GTK_THEME_NAME" 2>/dev/null || true
    info "GTK-Theme gesetzt: $GTK_THEME_NAME"
fi

# --- Icon-Theme (Tela, Standardfarbe) ---
step "Icon-Theme"
if [ -n "${ICON_THEME_NAME:-}" ]; then
    src_dir="$(mktemp -d)"
    git clone --depth 1 https://github.com/vinceliuice/Tela-icon-theme "$src_dir"
    (cd "$src_dir" && ./install.sh)
    rm -rf "$src_dir"
    gsettings set org.gnome.desktop.interface icon-theme "$ICON_THEME_NAME"
    info "Icon-Theme gesetzt: $ICON_THEME_NAME"
else
    warn "ICON_THEME_NAME leer in themes.conf, uebersprungen"
fi

# --- Cursor-Theme ---
step "Cursor-Theme"
if [ -n "${CURSOR_THEME_NAME:-}" ]; then
    warn "CURSOR_THEME_NAME gesetzt, aber kein Installer hinterlegt -- manuell nachziehen"
else
    info "GNOME-Standard-Cursor bleibt (CURSOR_THEME_NAME leer)"
fi

# --- Terminal-Font: DM Mono + Symbols-Fallback ---
step "Terminal-Font (DM Mono + Icon-Fallback)"
DM_MONO_DIR="$FONTS_DIR/DM-Mono"
if [ ! -d "$DM_MONO_DIR" ]; then
    mkdir -p "$DM_MONO_DIR"
    for variant in Regular Italic Medium MediumItalic Light LightItalic; do
        curl -fsSL "https://raw.githubusercontent.com/google/fonts/main/ofl/dmmono/DMMono-${variant}.ttf" \
            -o "$DM_MONO_DIR/DMMono-${variant}.ttf"
    done
    info "DM Mono installiert"
else
    info "DM Mono bereits installiert"
fi

SYMBOLS_FONT="$FONTS_DIR/SymbolsNerdFontMono-Regular.ttf"
if [ ! -f "$SYMBOLS_FONT" ]; then
    SYM_ZIP="$(mktemp --suffix=.zip)"
    curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/NerdFontsSymbolsOnly.zip" -o "$SYM_ZIP"
    unzip -oqj "$SYM_ZIP" "SymbolsNerdFontMono-Regular.ttf" -d "$FONTS_DIR"
    rm -f "$SYM_ZIP"
    info "Symbols Nerd Font Mono installiert (Icon-Fallback)"
else
    info "Symbols Nerd Font Mono bereits installiert"
fi

FONTCONFIG_DIR="$USER_HOME/.config/fontconfig/conf.d"
mkdir -p "$FONTCONFIG_DIR"
cat > "$FONTCONFIG_DIR/10-dm-mono-nerd-symbols.conf" <<'EOF'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "fonts.dtd">
<fontconfig>
  <match target="pattern">
    <test qual="any" name="family"><string>DM Mono</string></test>
    <edit name="family" mode="append" binding="strong">
      <string>Symbols Nerd Font Mono</string>
    </edit>
  </match>
</fontconfig>
EOF
fc-cache -f "$FONTS_DIR" >/dev/null
info "Fontconfig-Fallback DM Mono -> Symbols Nerd Font Mono registriert"

# --- GNOME Extensions ---
step "GNOME Extensions"
if [ "${#GNOME_EXTENSIONS[@]}" -gt 0 ]; then
    if ! command -v gext &>/dev/null; then
        pip install --user --quiet gnome-extensions-cli
        info "gnome-extensions-cli (gext) installiert"
    fi
    for ext in "${GNOME_EXTENSIONS[@]}"; do
        if gnome-extensions info "$ext" &>/dev/null; then
            info "$ext (bereits installiert)"
        else
            gext install "$ext" && info "$ext installiert" || warn "$ext konnte nicht installiert werden"
        fi
        gnome-extensions enable "$ext" 2>/dev/null || true
    done
else
    warn "GNOME_EXTENSIONS leer in themes.conf, uebersprungen"
fi

# Ubuntu Dock (links) kollidiert mit Dash to Panel -- Dash to Panel deaktiviert
# es nicht zuverlaessig von selbst.
if gnome-extensions info ubuntu-dock@ubuntu.com &>/dev/null; then
    gnome-extensions disable ubuntu-dock@ubuntu.com 2>/dev/null || true
    info "ubuntu-dock@ubuntu.com deaktiviert (Konflikt mit Dash to Panel)"
fi

# --- .desktop-Overrides (Icon-Fixes fuer Apps ohne passendes Tela-Icon) ---
step ".desktop-Overrides"
APPLICATIONS_DIR="$USER_HOME/.local/share/applications"
mkdir -p "$APPLICATIONS_DIR"
for item in "$SCRIPT_DIR/applications/"*.desktop; do
    name="$(basename "$item")"
    ln -sfn "$item" "$APPLICATIONS_DIR/$name"
    info "$name -> linux_setup"
done
update-desktop-database "$APPLICATIONS_DIR" 2>/dev/null || true

echo ""
echo "Fertig. Terminator-Font manuell/via Symlink auf 'DM Mono 11' umstellen"
echo "(terminator/.config/terminator/config im Repo). GNOME-Shell-Aenderungen"
echo "(Extensions, Shell-Theme) evtl. erst nach Neu-Login sichtbar."
