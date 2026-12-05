#!/bin/bash
# ============================================================
#  Installs the "simple" GRUB theme (black bg, rounded white boxes)
#  Copies (not symlinks) into /boot, since GRUB reads it before / is mounted.
#  Run as your normal user; sudo is called as needed.
# ============================================================
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SRC="$DOTFILES_DIR/grub/themes/simple"
DEST=/boot/grub/themes/simple
FONT=/usr/share/fonts/liberation/LiberationSans-Regular.ttf
THEME_LINE='GRUB_THEME="/boot/grub/themes/simple/theme.txt"'

command -v grub-mkconfig &>/dev/null || { echo "grub-mkconfig not found — is GRUB installed?"; exit 1; }
[ -f "$FONT" ] || sudo pacman -S --noconfirm --needed ttf-liberation

sudo mkdir -p "$DEST"
sudo cp "$SRC"/theme.txt "$SRC"/item_*.png "$SRC"/sel_*.png "$DEST"/
sudo grub-mkfont -s 24 -o "$DEST/font.pf2" "$FONT"

sudo cp /etc/default/grub "/etc/default/grub.bak-$(date +%Y%m%d%H%M%S)"
if grep -qE '^#?GRUB_THEME=' /etc/default/grub; then
    sudo sed -i -E "s|^#?GRUB_THEME=.*|$THEME_LINE|" /etc/default/grub
else
    echo "$THEME_LINE" | sudo tee -a /etc/default/grub > /dev/null
fi

sudo grub-mkconfig -o /boot/grub/grub.cfg
echo "GRUB theme installed. Reboot to see it."
