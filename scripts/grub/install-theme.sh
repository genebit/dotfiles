#!/bin/bash
# ============================================================
#  Installs the "simple" GRUB theme (black bg, white outlined cards, Terminus pixel font)
#  Copies (not symlinks) into /boot, since GRUB reads it before / is mounted.
#  Run as your normal user; sudo is called as needed.
# ============================================================
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SRC="$DOTFILES_DIR/grub/themes/simple"
DEST=/boot/grub/themes/simple
FONT=/usr/share/grub/ter-u32b.pf2   # "Terminus Bold 32", shipped by terminus-font
THEME_LINE='GRUB_THEME="/boot/grub/themes/simple/theme.txt"'

command -v grub-mkconfig &>/dev/null || { echo "grub-mkconfig not found — is GRUB installed?"; exit 1; }
[ -f "$FONT" ] || sudo pacman -S --noconfirm --needed terminus-font

sudo mkdir -p "$DEST"
sudo rm -f "$DEST"/*.pf2   # drop fonts from older versions of the theme
sudo cp "$SRC"/theme.txt "$SRC"/item_*.png "$SRC"/sel_*.png "$FONT" "$DEST"/

sudo cp /etc/default/grub "/etc/default/grub.bak-$(date +%Y%m%d%H%M%S)"
if grep -qE '^#?GRUB_THEME=' /etc/default/grub; then
    sudo sed -i -E "s|^#?GRUB_THEME=.*|$THEME_LINE|" /etc/default/grub
else
    echo "$THEME_LINE" | sudo tee -a /etc/default/grub > /dev/null
fi

sudo grub-mkconfig -o /boot/grub/grub.cfg
echo "GRUB theme installed. Reboot to see it."
