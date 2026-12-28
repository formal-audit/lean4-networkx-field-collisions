"""Best per-call time for the native export and separate validation pass."""

import timeit

import networkx as nx
from remedy import node_data

for n in (64, 1024, 8192):
    g = nx.path_graph(n)
    nx.set_node_attributes(g, "stop", "kind")
    nx.set_edge_attributes(g, 3, "minutes")
    assert node_data(g) == nx.node_link_data(g)
    for fn in (nx.node_link_data, node_data):
        t = min(timeit.repeat(lambda fn=fn, g=g: fn(g), number=5, repeat=7)) / 5
        print(f"{n} vertices {fn.__name__} {1000 * t:.3f} ms")
