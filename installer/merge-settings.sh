# Runs on the headset: adds the settings a release brings and the player's file does not have
# yet. What the player has stays as it is.
# sh merge-settings.sh <release file> <player's file>
[ -f "$1" ] || exit 1
[ -f "$2" ] || : > "$2" || exit 1
# An old file may end without a line break.
[ -z "$(tail -c 1 "$2")" ] || echo >> "$2"
while IFS= read -r line; do
  case $line in *=*) ;; *) continue ;; esac
  grep -q "^${line%%=*}=" "$2" || echo "$line" >> "$2" || exit 1
done < "$1"
