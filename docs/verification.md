# Reproducing the audit

## Release and source

Use CPython 3.14 on Linux, the native backend and a fresh virtual environment. The [requirements](../experiments/requirements.txt) pin the immediate dependencies. The reference run used Python 3.14.10. The [NetworkX 3.7 wheel](https://pypi.org/project/networkx/3.7/#files) had SHA-256 `e3fd2c13a7814cee3746340d8d7f8598a67f16a58bf47fb7f8793fab6efca1b0`. [File digests](../experiments/sources.sha256) check the installed implementation against the tagged files.

| Source | Model correspondence |
| --- | --- |
| [Node-link export](https://github.com/networkx/networkx/blob/49ca2290b80c1389eb4d8d8e49dcba73f8fec016/networkx/readwrite/json_graph/node_link.py#L120-L138) | An ordered list of updates models the internal fields after user attributes. The node list follows the flag. The edge list uses a separate default key in the orientation witness. |
| [Node-link import](https://github.com/networkx/networkx/blob/49ca2290b80c1389eb4d8d8e49dcba73f8fec016/networkx/readwrite/json_graph/node_link.py#L229-L260) | Node rows supply the labels and act as the directed flag when names conflict. Filtering removes all active internal names. String keys and distinct labels avoid unrelated conversions. |
| [Undirected edge data iterator](https://github.com/networkx/networkx/blob/49ca2290b80c1389eb4d8d8e49dcba73f8fec016/networkx/classes/reportviews.py#L1044-L1051) | An endpoint emits its incident pair only when the other endpoint has not been visited. This gives the scan in `emits`. |
| [DataFrame construction](https://github.com/networkx/networkx/blob/49ca2290b80c1389eb4d8d8e49dcba73f8fec016/networkx/convert_matrix.py#L289-L314) | The dictionary writes the source, target and active edge key columns in that order. User attributes are disjoint by prior checks. |

## Commands

Run from the repository root. Lean 4.37.1 uses its standard library. Comparator requires Linux with working bubblewrap. The [audit](../scripts/Audit.lean) checks transitive dependencies of every library and Solution declaration. Only [Challenge](../Palomar/Challenge.lean) has proof placeholders.

```sh
lake build
lake env lean scripts/Audit.lean | LC_ALL=C sort | diff -u docs/results/lean.txt -
lake env lake comparator --config=Palomar/comparator.json
python3.14 -m venv .lake/replay
.lake/replay/bin/python -m pip install -r experiments/requirements.txt
export PYTHON=.lake/replay/bin/python
bash scripts/check.sh
```

The [check script](../scripts/check.sh) compares [native outputs](results/reproduce.txt), [arc census](results/spectrum.txt) and the chart against generated results. The [tests](../experiments/test_fields.py) cover matching options, method argument collisions, each native graph class, column rejection, paths and chromatic evaluations. The [arc census](../experiments/spectrum.py) uses explicit arc sets and transitive closure independently of the proof construction.

With a NetworkX Git checkout containing the [pinned revisions](../experiments/revisions.txt), run `bash scripts/history.sh /path/to/networkx`. It exports tagged sources into fresh scratch space, checks package resolution and compares the [history transcript](results/history.txt). The checkout stays untouched.

## Runtime and manuscript

Run `"$PYTHON" experiments/timing.py` to reproduce the [diagnostic timings](results/timing.txt), which depend on the machine. Each per-export duration takes the best of seven batches of five calls. The separate guard visits all nodes and edges in linear time with constant extra state for fixed field roles. Integrating checks while creating rows avoids this second traversal. The column-name check takes constant time.

Use pdfLaTeX, Latin Modern, the TeX Live recommended fonts and extra LaTeX packages, and `rsvg-convert`. Run `bash docs/paper/build.sh`. It prints the fresh PDF path and fails on unresolved references, package warnings or overfull boxes. The checked [manuscript](paper/main.pdf) uses the [generated chart](figures/result.svg).

[Comparator configuration](../Palomar/comparator.json) · [Formalization metadata](../Palomar/formalization.yaml) · [Local result map](results.md)
