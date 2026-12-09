#!/bin/bash
# Takvim Defteri'ni Mac'ten kaldirir.
KIMLIK="io.github.mehlikaceylinaydogan.takvimdefteri"
pkill -x TakvimDefteri 2>/dev/null || true
rm -rf "$HOME/Applications/Takvim Defteri.app" "$HOME/Library/LaunchAgents/$KIMLIK.plist"
defaults delete "$KIMLIK" 2>/dev/null || true
echo "Kaldirildi. (Takvimdeki etkinlikler Google Takvim'inde duruyor.)"
