"""Test ordinary attribute loss, graph orientation and colliding columns."""

import argparse
import inspect
import json

import networkx as nx
from remedy import frame, node_data, restore


def example():
    g = nx.Graph()
    g.add_node("n", id=42)
    g.add_edge("n", "m", source="archive")
    return g


def imported(g, **kw):
    data = nx.node_link_data(g, **kw)
    return nx.node_link_graph(data, **kw)


def by_order(order, edges):
    g = nx.Graph()
    g.add_nodes_from(order)
    g.add_edges_from(edges)
    return imported(g, nodes="directed")


def keyed():
    g = nx.MultiGraph()
    g.add_edge(0, 1, key="x", tag=7)
    return g


def history():
    params = inspect.signature(nx.node_link_data).parameters
    kw = {"edges": "edges"} if "edges" in params else {}
    h = imported(example(), **kw)
    loss = h.nodes["n"] == {} and h["n"]["m"] == {}
    flag = (
        imported(nx.empty_graph(1), nodes="directed", **kw).is_directed()
        if "nodes" in params
        else "unavailable"
    )
    source = nx.to_pandas_edgelist(keyed(), edge_key="source")["source"].iat[0]
    print(f"{nx.__version__}: loss={loss} nodes_as_directed={flag} source={source!r}")


def main():
    print("NetworkX", nx.__version__)
    g = example()
    h = imported(g)
    print("default node and edge", h.nodes["n"], h["n"]["m"])
    assert h.nodes["n"] == h["n"]["m"] == {}
    kw = {"name": "node", "source": "src"}
    d = node_data(g, **kw)
    for reader in [nx.node_link_graph, restore]:
        h = reader(json.loads(json.dumps(d)), **kw)
        assert nx.utils.graphs_equal(g, h)
    print("fresh names", h.nodes["n"], h["n"]["m"])
    h = imported(nx.empty_graph(1), nodes="directed")
    print("isolated vertex", type(h).__name__, list(h.nodes))
    assert h.is_directed()
    for order in [list(range(6)), [0, 2, 4, 1, 3, 5]]:
        h = by_order(order, [(i, i + 1) for i in range(5)])
        print(
            "path",
            order,
            "arcs",
            sorted(h.edges),
            "reachable",
            sum(len(nx.descendants(h, x)) for x in h),
        )
    g = keyed()
    print(
        "column alias", nx.to_pandas_edgelist(g, edge_key="source").to_dict("records")
    )
    print("distinct columns", frame(g, edge_key="ekey").to_dict("records"))
    for exporter, obj, config in [
        (node_data, example(), {}),
        (node_data, nx.empty_graph(1), {"nodes": "directed"}),
        (frame, g, {"edge_key": "source"}),
    ]:
        try:
            exporter(obj, **config)
        except nx.NetworkXError as err:
            print("guard", str(err))
        else:
            raise AssertionError("Accepted duplicate field")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--history", action="store_true")
    if parser.parse_args().history:
        history()
    else:
        main()
