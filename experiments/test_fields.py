"""Regression and compatibility controls across the flat field spaces."""

import unittest
from itertools import product

import networkx as nx
from remedy import check_fields, frame, node_data, restore
from reproduce import example, imported, keyed


class TestFields(unittest.TestCase):
    def test_guard_iff_every_assignment(self):
        for keys in product("abc", repeat=3):
            for attrs in ({}, {"a": 0}, {"a": 0, "b": 1}):
                safe = True
                for values in product((0, 1), repeat=3):
                    record = attrs.copy()
                    for k, v in zip(keys, values, strict=True):
                        record[k] = v
                    safe &= (
                        all(record[k] == v for k, v in zip(keys, values, strict=True))
                        and {k: v for k, v in record.items() if k not in keys} == attrs
                    )
                if safe:
                    check_fields(keys, [attrs])
                else:
                    with self.assertRaises(nx.NetworkXError):
                        check_fields(keys, [attrs])

    def test_minimal(self):
        g = nx.empty_graph(1)
        g.nodes[0]["id"] = 0
        self.assertEqual(imported(g).nodes[0], {})
        with self.assertRaises(nx.NetworkXError):
            node_data(g)
        preserved = node_data(g, name="vertex")
        self.assertTrue(nx.utils.graphs_equal(restore(preserved, name="vertex"), g))

    def test_equal_visible_mappings(self):
        outputs = []
        for value in [0, 1, "other", None]:
            g = example()
            g.nodes["n"]["id"] = value
            outputs.append(nx.node_link_data(g))
        self.assertTrue(all(x == outputs[0] for x in outputs))

    def test_header(self):
        g = nx.path_graph(["p", "q"])
        for fields in [
            {"nodes": "directed"},
            {"nodes": "edges"},
            {"edges": "graph"},
            {"nodes": "multigraph"},
            {"edges": "directed"},
            {"nodes": "graph"},
        ]:
            with self.assertRaises(nx.NetworkXError):
                node_data(g, **fields)
        self.assertIsInstance(imported(g, nodes="directed"), nx.DiGraph)
        self.assertTrue(imported(g, nodes="multigraph").is_multigraph())
        self.assertIsInstance(imported(g, nodes="graph").graph, list)
        self.assertIn(0, imported(g, nodes="edges"))
        self.assertFalse(imported(nx.Graph(), nodes="directed").is_directed())

    def test_distinct_fields(self):
        for cls in (nx.Graph, nx.DiGraph, nx.MultiGraph, nx.MultiDiGraph):
            g = cls()
            g.graph.update({"directed": "attribute", "edges": "attribute"})
            g.add_node("p", id=42)
            g.add_edge("p", "q", source="db")
            g.add_edge("q", "q", cost=3)
            if g.is_multigraph():
                g.add_edge("p", "q", weight=7)
            fields = {
                "name": "x",
                "source": "x",
                "target": "y",
                "key": "z",
                "nodes": "x",
                "edges": "y",
            }
            value = node_data(g, **fields)
            self.assertEqual(value, nx.node_link_data(g, **fields))
            for reader in [nx.node_link_graph, restore]:
                self.assertTrue(nx.utils.graphs_equal(g, reader(value, **fields)))
            with self.assertRaises(nx.NetworkXError):
                node_data(g, name="x")

    def test_positional_arguments(self):
        for cls in (nx.Graph, nx.MultiGraph, nx.DiGraph, nx.MultiDiGraph):
            g = cls()
            g.add_edge(0, 1)
            edge = next(iter(g.edges(data=True)))[-1]
            kw = {"key": "edge_id"}
            for mapping, field in [
                (g.nodes[0], "node_for_adding"),
                (edge, "key" if g.is_multigraph() else "u_of_edge"),
            ]:
                mapping[field] = "user value"
                data = node_data(g, **kw)
                with self.assertRaises(TypeError):
                    nx.node_link_graph(data, **kw)
                self.assertTrue(nx.utils.graphs_equal(g, restore(data, **kw)))
                mapping.pop(field)

    def test_columns(self):
        g = keyed()
        self.assertEqual(
            nx.to_pandas_edgelist(g, edge_key="source")["source"].tolist(), ["x"]
        )
        self.assertEqual(
            nx.to_pandas_edgelist(g, source="v", target="v")["v"].tolist(), [1]
        )
        for opts in [
            {"source": 0, "target": 0},
            {"source": "x", "target": "x"},
            {"edge_key": "target"},
            {"edge_key": "tag"},
            {"edge_key": "source"},
        ]:
            with self.assertRaises(nx.NetworkXError):
                frame(g, **opts)
        self.assertEqual(
            frame(g, edge_key=2).to_dict("records"),
            [{"source": 0, "target": 1, 2: "x", "tag": 7}],
        )
        self.assertTrue(
            frame(g, edge_key="k").equals(nx.to_pandas_edgelist(g, edge_key="k"))
        )

    def test_inactive_fields(self):
        g = nx.Graph()
        g.add_edge(1, 2, key=3)
        self.assertTrue(nx.utils.graphs_equal(g, nx.node_link_graph(node_data(g))))
        self.assertEqual(frame(g, edge_key="source")["source"].tolist(), [1])
        self.assertEqual(frame(keyed(), edge_key=None)["source"].tolist(), [0])
        with self.assertRaises(nx.NetworkXError):
            nx.node_link_data(g, source="x", target="x")


class TestPopulation(unittest.TestCase):
    def test_path_expectation(self):
        from fractions import Fraction
        from math import factorial

        from spectrum import observed, path, reachability

        for n in range(1, 7):
            pairs = reachability(n, observed(n, path(n)))
            total = sum(k * f for k, f in pairs)
            expected = sum(Fraction(2 * (n - k), factorial(k + 1)) for k in range(1, n))
            self.assertEqual(Fraction(total, factorial(n)), expected)
            self.assertEqual((pairs[0][0], pairs[-1][0]), (n - 1, n * (n - 1) // 2))

    def test_chromatic_identity(self):
        from itertools import combinations

        from spectrum import observed, path

        for n, edges in [
            (5, path(5)),
            (5, path(5) + [(4, 0)]),
            (5, list(combinations(range(5), 2))),
        ]:
            total = 0
            for bits in product([False, True], repeat=len(edges)):
                classes = list(range(n))
                for (i, j), chosen in zip(edges, bits, strict=True):
                    if chosen:
                        classes = [
                            classes[j] if c == classes[i] else c for c in classes
                        ]
                total += (-1) ** (sum(bits) + len(set(classes)) + n)
            self.assertEqual(total, len(observed(n, edges)))
