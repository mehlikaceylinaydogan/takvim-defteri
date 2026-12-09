#!/bin/bash
# Takvim Defteri'ni Linux'tan kaldirir.
pkill -f "takvim-defteri/takvim-defteri.py" 2>/dev/null || true
rm -rf "$HOME/.local/share/takvim-defteri" "$HOME/.config/takvim-defteri" "$HOME/.cache/takvim-defteri" \
       "$HOME/.local/share/applications/takvim-defteri.desktop" "$HOME/.config/autostart/takvim-defteri.desktop"
echo "Kaldirildi. (Takvimdeki etkinlikler Google Takvim'inde duruyor.)"
