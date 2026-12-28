"""Explicit checks for sibling field collisions in the native flat formats."""

import networkx as nx


def check_fields(fields, rows=()):
    """Check active names only and allow reuse across different dictionaries."""
    used = set()
    for field in fields:
        if field in used:
            raise nx.NetworkXError(f"Repeated internal field {field!r}")
        used.add(field)
    for row in rows:
        for field in fields:
            if field in row:
                raise nx.NetworkXError(f"Reserved field {field!r} in attribute data")


def node_data(
    g,
    *,
    name="id",
    source="source",
    target="target",
    key="key",
    nodes="nodes",
    edges="edges",
):
    """Validate the flat name spaces and delegate with the caller's schema."""
    check_fields(("directed", "multigraph", "graph", nodes, edges))
    check_fields((name,), (attrs for _, attrs in g.nodes(data=True)))
    roles = (source, target, key) if g.is_multigraph() else (source, target)
    check_fields(roles, (attrs for _, _, attrs in g.edges(data=True)))
    return nx.node_link_data(
        g, name=name, source=source, target=target, key=key, nodes=nodes, edges=edges
    )


def frame(
    g, source="source", target="target", nodelist=None, dtype=None, edge_key=None
):
    """Extend the existing user-attribute checks to internal column labels."""
    active = g.is_multigraph() and edge_key is not None
    check_fields((source, target, edge_key) if active else (source, target))
    return nx.to_pandas_edgelist(
        g,
        source=source,
        target=target,
        nodelist=nodelist,
        dtype=dtype,
        edge_key=edge_key,
    )


def restore(
    data,
    *,
    name="id",
    source="source",
    target="target",
    key="key",
    nodes="nodes",
    edges="edges",
):
    """Read direct node_data output with matching keys and hashable identifiers.

    Attribute dictionaries stay separate from method arguments. This reader
    does not attempt type conversion from lists produced by a JSON parser.
    """
    multi = data["multigraph"]
    if data["directed"]:
        g = nx.MultiDiGraph() if multi else nx.DiGraph()
    else:
        g = nx.MultiGraph() if multi else nx.Graph()
    g.graph.update(data["graph"])
    for item in data[nodes]:
        attrs = item.copy()
        u = attrs.pop(name)
        g.add_nodes_from([(u, attrs)])
    for item in data[edges]:
        attrs = item.copy()
        u, v = attrs.pop(source), attrs.pop(target)
        if multi:
            k = attrs.pop(key)
            g.add_edges_from([(u, v, k, attrs)])
        else:
            g.add_edges_from([(u, v, attrs)])
    return g
