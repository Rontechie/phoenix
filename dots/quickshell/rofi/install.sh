set -e
here="$(cd "$(dirname "$0")" && pwd)"
state="$HOME/.local/state/phoenix"
mkdir -p "$HOME/.config/rofi" "$state"

rm -f "$HOME/.config/rofi/phoenix.rasi"
sed "s|~/|$HOME/|g" "$here/phoenix.rasi" > "$HOME/.config/rofi/phoenix.rasi"

[ -f "$state/rofi-colors.rasi" ] || printf '* { }\n' > "$state/rofi-colors.rasi"

[ -f "$state/rofi-font.rasi" ] || printf '* { }\n' > "$state/rofi-font.rasi"

m="$(command -v magick || command -v convert || true)"
if [ -z "$m" ]; then
    echo "ImageMagick not found: install it (pacman -S imagemagick) so the wallpaper banner can be made"
else
    wall="$(grep -o '"path" *: *"[^"]*"' "$state/wallpaper.json" 2>/dev/null | head -n1 | sed 's/.*: *"\(.*\)"/\1/')"
    if [ -n "$wall" ] && [ -f "$wall" ]; then
        "$m" "$wall[0]" -auto-orient -resize 700x200^ -gravity center -extent 700x200 -quality 90 "$state/rofi-banner.jpg"
    else
        "$m" -size 700x200 gradient:'#2b3a38-#0d1514' "$state/rofi-banner.jpg"
    fi
fi
ls -l "$state/rofi-banner.jpg" 2>/dev/null || true
echo "done. try: rofi -show drun -theme phoenix"
