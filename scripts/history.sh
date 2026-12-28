#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
python=${PYTHON:-python3}
source_tree=${1:?Pass a NetworkX checkout with the commits in experiments/revisions.txt}
base=${XDG_STATE_HOME:-"$HOME/.local/state"}/agent-scratch/networkx-release-comparison
mkdir -p "$base"
job=$(mktemp -d -p "$base" run.XXXXXXXX)
export TMPDIR="$job" PYTHONDONTWRITEBYTECODE=1
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MPLBACKEND=Agg
while read -r commit; do
  tree="$job/$commit"
  mkdir "$tree"
  git -C "$source_tree" archive "$commit" networkx | tar -x -C "$tree"
  PYTHONPATH="$tree" "$python" -c 'import os, networkx as nx
from pathlib import Path
assert Path(nx.__file__).resolve().parent.parent == Path(os.environ["PYTHONPATH"]).resolve()'
  PYTHONPATH="$tree" "$python" experiments/reproduce.py --history
done < experiments/revisions.txt | diff -u docs/results/history.txt -
echo "The release comparison matches the transcript."
