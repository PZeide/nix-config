#!/usr/bin/env bash
set -euo pipefail

if (( $# != 3 )); then
  echo "Usage: ${0##*/} NAME WALLPAPER ICON" >&2
  exit 2
fi
name=$1
wallpaper=$2
icon=$3
case $name in
  ''|.|..|*/*) echo "Use a single directory name for the theme." >&2; exit 2 ;;
esac

theme_root="$(dirname -- "$(realpath -- "${BASH_SOURCE[0]}")")/../assets/theme"
tmp=$(mktemp -d -- "$theme_root/.import.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT

format=$(magick identify -ping -format '%m' '-[0]' < "$wallpaper")
if [[ $format == PNG ]]; then
  cp -- "$wallpaper" "$tmp/wallpaper.png"
else
  magick '-[0]' "$tmp/wallpaper.png" < "$wallpaper"
fi

dimensions=$(magick identify -ping -format '%w %h' '-[0]' < "$icon")
read -r width height <<< "$dimensions"
crop_size=$((width < height ? width : height))
edge=1
while (( edge * 2 <= crop_size )); do
  edge=$((edge * 2))
done
magick '-[0]' -auto-orient +repage -gravity center -crop "${crop_size}x${crop_size}+0+0" +repage \
  -resize "${edge}x${edge}" "$tmp/face.png" < "$icon"

dest="$theme_root/$name"
mkdir -p -- "$dest"
mv -- "$tmp/wallpaper.png" "$tmp/face.png" "$dest/"
printf 'Saved assets/theme/%s/{wallpaper,face}.png\n' "$name"
