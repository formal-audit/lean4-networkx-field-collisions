# Findings and proof map

The [definitions](../Fields/Defs.lean) separate optional user attributes, ordered internal writes and the edge iterator. In the graph model only writes to the orientation flag affect the choice of insertion method. The [Solution](../Palomar/Solution.lean) refers to the following proofs. See the [paper](paper/main.pdf) and [axiom report](results/lean.txt).

| Result | Compared statement | Content |
| --- | --- | --- |
| Information loss | [`recover`](../Fields/Dictionary.lean) | Writing and then stripping internal fields removes exactly the user keys sharing their names. |
| | `indistinguishable` | Outputs agree exactly when user maps agree outside the internal names. |
| | `fiber` | Arbitrary optional values on the internal names inject into a single fiber of the export. |
| Guard | `faithful_iff` | Attribute separation and agreement of repeated writes are necessary and sufficient for the given values. |
| | `uniform_guard` | Boolean disjointness and distinctness are necessary and sufficient for every assignment when the value type has distinct elements. |
| Orientation spectrum | [`safe_header`](../Fields/Orientation.lean) | A separate node name restores the symmetric relation. |
| | `orientations` | Permutations of a covering vertex list give precisely the acyclic orientations when the node list replaces the flag. |

## Boundaries and derived calculations

The information theorem concerns extensional dictionaries. JSON string coercion, serialized key order and auxiliary knowledge of the schema can affect other observations. The finite fiber cardinality in the paper combines the injection and the off-name equality theorem. The uniform guard quantifies over unconstrained assignments, so a particular graph can have harmless repeated values. A check on active names rules out dependence on such coincidences.

The graph theorem assumes a symmetric, irreflexive relation on a type covered by the vertex list. A positive closed walk includes a cycle of length two, so coverage and acyclicity give one orientation per edge. A self-loop would survive as a directed loop. In the empty case the output graph class stays undirected and the orientation statement concerns its empty relation. The proof generalizes to vertex lists with repetition using first positions. Actual node insertion order lists each vertex once.

The [finite census](results/spectrum.txt) compares all orders on each labeled graph of order four with independent arc assignments and positive transitive closure. The path experiment gives a mean of `2383/360` reachable directed pairs on six vertices under uniform order. The [tests](../experiments/test_fields.py) compare the general expectation in the manuscript with counts and check the signed chromatic evaluation by inclusion and exclusion on edge subsets. The mean and the chromatic identity are outside Lean. Neither this population nor the deliberate name conflicts estimate real-world incidence.

The DataFrame example instantiates values by entire columns before pandas construction. The claim concerns column labels and assumes row alignment. The reference guard does not address row-selection order or dtype changes. The optional direct reader uses bulk insertions so an attribute called `key` can coexist with a separately named edge identifier without a Python argument conflict. It expects hashable labels and keys from in-memory export.
