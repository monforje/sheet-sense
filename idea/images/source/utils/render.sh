#!/bin/sh
set -eu

mode=${1:-generate}
case "$mode" in
  generate|check) ;;
  *) echo "Ожидалось generate или check" >&2; exit 2 ;;
esac

set -- source/*.svg
if [ ! -f "$1" ]; then
  echo "В source/ нет SVG" >&2
  exit 1
fi

# Сначала отрисовываем весь набор во временном каталоге контейнера.
stage=$(mktemp -d)
export XDG_CACHE_HOME="$stage"
for svg do
  name=${svg##*/}
  rsvg-convert --zoom 2 --output "$stage/${name%.svg}.png" "$svg"
done

status=0
for png in "$stage"/*.png; do
  output=${png##*/}
  if cmp -s "$png" "$output"; then
    continue
  fi
  if [ "$mode" = check ]; then
    echo "Нужно обновить $output" >&2
    status=1
  else
    cp "$png" "$output"
    echo "Собран $output"
  fi
done
echo "Проверено схем — $#"
exit "$status"
