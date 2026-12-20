#!/bin/bash
# Odtworzenie konta Gemini B w WSL (uzytkownik gemini2, tylko odczyt) - uruchamiane jako root.
# Logowanie konta Google robi wlasciciel recznie (agy w oknie prywatnym przegladarki).
set -euo pipefail
U=gemini2
SRC=/mnt/c/Users/Damian/AppData/Local/Temp/claude/eca1d333b17cb732/89bc165b-f42f-425a-a1cb-9010254bf6d8/scratchpad/gemini2
HOME_U=/home/$U
CFG=$HOME_U/.gemini/config

if ! id "$U" >/dev/null 2>&1; then
  useradd -m -s /bin/bash "$U"
fi
chmod 700 "$HOME_U"

if [ ! -x "$HOME_U/.local/bin/agy" ]; then
  su - "$U" -c 'curl -fsSL https://antigravity.google/cli/install.sh | bash' >/tmp/agy-install-$U.log 2>&1 \
    || { echo "instalator agy nie powiodl sie:"; tail -20 /tmp/agy-install-$U.log; exit 1; }
fi

mkdir -p "$CFG/hooks" "$HOME_U/.gemini/antigravity-cli"
tr -d '\r' < "$SRC/dtcode-guard-ro.sh" > "$CFG/hooks/dtcode-guard-ro.sh"
tr -d '\r' < "$SRC/hooks-ro.json" > "$CFG/hooks.json"
tr -d '\r' < "$SRC/settings.json" > "$HOME_U/.gemini/antigravity-cli/settings.json"
chown -R "$U:$U" "$HOME_U/.gemini"
chmod 700 "$CFG/hooks/dtcode-guard-ro.sh"
chmod 600 "$CFG/hooks.json" "$HOME_U/.gemini/antigravity-cli/settings.json"

/usr/bin/python3 -I -c 'import json,sys; [json.load(open(p)) for p in sys.argv[1:]]; print("JSON OK")' \
  "$CFG/hooks.json" "$HOME_U/.gemini/antigravity-cli/settings.json"

echo "--- straznik jako $U ---"
for p in '{"toolCall":{"name":"read_file","args":{}}}' '{"toolCall":{"name":"write_file","args":{}}}' '{"toolCall":{"name":"run_command"}}' 'zly'; do
  printf '%s' "$p" | su -s /bin/sh "$U" -c "$CFG/hooks/dtcode-guard-ro.sh"; echo "   <= $p"
done

echo "--- agy ---"
su - "$U" -c "$HOME_U/.local/bin/agy --version" 2>&1 | head -3
ls -ld "$HOME_U"; id "$U"
