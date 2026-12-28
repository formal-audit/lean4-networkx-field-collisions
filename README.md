# When a field name orients a graph

[Paper](docs/paper/main.pdf) · [Results and Lean proofs](docs/results.md) · [Verification](docs/verification.md) · [History and prior work](docs/prior-work.md)

A node-link export of an undirected NetworkX graph can return a directed graph on reload. In 3.7 both calls accept the same keyword, and the conversion happens entirely in memory.

```python
import networkx as nx

G = nx.path_graph(6)
d = nx.node_link_data(G, nodes="directed")
H = nx.node_link_graph(d, nodes="directed")
print(H.is_directed())           # True
print(nx.has_path(H, 5, 0))      # False
```

The node table replaces the `directed` flag. A nonempty list tests true. The importer keeps each edge in its emitted direction, chosen by node insertion order. A graph with a single isolated vertex already changes type.

**Every acyclic orientation is attainable.** For a finite undirected simple graph without loops, these are exactly the possible arc sets as node order varies. The measured path distribution counts all insertion orders.

![An increasing visit order leaves 15 reachable pairs. Visiting even vertices first leaves only 5. A histogram counts the orders producing each pair total.](docs/figures/result.svg)

## Prior work

[NetworkX issue 1058](https://github.com/networkx/networkx/issues/1058) concerns a reserved `id` inside a node record. [PR 7532](https://github.com/networkx/networkx/pull/7532) made the name of the node table configurable. The example above places that table in the same slot as the graph’s direction flag.

[Stanley’s work on acyclic orientations](https://doi.org/10.1016/0012-365X(73)90108-8) supplies an independent way to count the possible orientations. The Lean proof connects them to this exporter by constructing a node insertion order for each attainable direction assignment.

## Collisions in ordinary data

* With default names, `G.add_node("n", id=42)` loses `id` in the round trip. An edge attribute such as `source="archive"` also disappears. These names were [historically reserved](https://networkx.org/documentation/networkx-2.0/reference/readwrite/generated/networkx.readwrite.json_graph.node_link_data.html). The current documentation omits the loss warning.
* In `nx.to_pandas_edgelist`, specifying `edge_key="source"` on a multigraph replaces the source nodes by keys. These are incompatible roles in a single column. The exporter checks conflicts with attributes but accepts conflicts between internal columns.

All these cases involve a later write to a dictionary. The [Lean proofs](Fields/Dictionary.lean) characterize what the export retains and the minimal uniform name check. The [orientation proof](Fields/Orientation.lean) connects the overwritten flag to the undirected edge iterator.

## Safer export

Choose names distinct **within each record** and disjoint from that record's user fields. For a graph with user attributes `id` and `source`, `name="vertex", source="src"` works if those names are free. Use the same names on import. The [reference guards](experiments/remedy.py) reject conflicts before returning data and delegate valid exports to NetworkX. Strict rejection is a compatibility choice. Users relying on discarded fields may prefer a warning.

```sh
lake build
lake env lean scripts/Audit.lean
lake env lake comparator --config=Palomar/comparator.json
python3.14 -m venv .lake/replay
.lake/replay/bin/python -m pip install -r experiments/requirements.txt
PYTHON=.lake/replay/bin/python bash scripts/check.sh
```

[Challenge](Palomar/Challenge.lean) · [Solution](Palomar/Solution.lean) · [Metadata](Palomar/formalization.yaml) · [Credits](docs/CREDITS.md) · [Apache 2.0](LICENSE)
