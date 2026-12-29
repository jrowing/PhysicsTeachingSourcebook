#!/bin/bash
# Fetches the pictures for the stories from Wikimedia Commons into images/stories.
# Run it once from the book's folder:   bash tools/get-story-images.sh
# It skips pictures you already have, so it is safe to run again if the connection drops.
# The list is in tools/story-images.txt; the credits are in PictureCredits.qmd.
cd "$(dirname "$0")/.." || exit 1
mkdir -p images/stories
total=$(grep -c . tools/story-images.txt); n=0; missing=0
while IFS=$'\t' read -r file title; do
  [ -z "$file" ] && continue
  n=$((n+1))
  [ -s "$file" ] && continue
  printf '%3d of %d  %s\n' "$n" "$total" "$file"
  tmp="images/stories/download.part"
  if curl -fsSL --retry 4 --retry-delay 5 -A "PhysicsTeachingSourcebook/0.9 (https://www.jrowing.com)" \
       -o "$tmp" "https://commons.wikimedia.org/wiki/Special:FilePath/$title?width=1280" </dev/null; then
    case "$file" in *.png) fmt=png ;; *) fmt=jpeg ;; esac
    if command -v sips >/dev/null; then          # built into every Mac: right format, sensible size
      w=$(sips -g pixelWidth "$tmp" 2>/dev/null | awk '/pixelWidth/{print $2}')
      if [ "${w:-0}" -gt 1000 ]; then sips -s format $fmt --resampleWidth 1000 "$tmp" --out "$file" >/dev/null 2>&1
      else sips -s format $fmt "$tmp" --out "$file" >/dev/null 2>&1; fi
    else cp "$tmp" "$file"; fi
  fi
  rm -f "$tmp"
  if [ ! -s "$file" ]; then echo "      could not get this one"; missing=$((missing+1)); fi
  sleep 1
done < tools/story-images.txt
if [ $missing -eq 0 ]; then echo "Done: all $total pictures are in images/stories."
else echo "$missing missing. Run the command again to retry them."; fi
