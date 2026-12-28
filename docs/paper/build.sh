#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
base=${XDG_STATE_HOME:-"$HOME/.local/state"}/agent-scratch/networkx-manuscripts
mkdir -p "$base"
work=$(mktemp -d -p "$base" build.XXXXXXXX)
cd "$work"
export TMPDIR="$work" SOURCE_DATE_EPOCH=1798416000 FORCE_SOURCE_DATE=1
rsvg-convert --format pdf "$here/../figures/result.svg" > result.pdf
for i in 1 2 3; do
  pdflatex -no-shell-escape -halt-on-error -file-line-error -interaction=nonstopmode \
    "$here/main.tex" > "pass-$i.txt" || { tail -45 "pass-$i.txt" >&2; exit 1; }
done
if grep -E 'LaTeX Warning:|Package .* Warning:|Overfull|undefined (references|citations)' main.log >&2; then
  exit 1
fi
printf '%s\n' "$work/main.pdf"
