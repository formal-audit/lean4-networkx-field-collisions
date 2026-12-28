#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
python=${PYTHON:-python3}
export MPLBACKEND=Agg OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
"$python" -W error experiments/source.py
"$python" -W error -m unittest discover -v -s experiments
for script in reproduce spectrum; do
  "$python" -W error "experiments/$script.py" | diff -u "docs/results/$script.txt" -
done
"$python" -W error experiments/figure.py | diff -u docs/figures/result.svg -
"$python" scripts/check_sync.py
