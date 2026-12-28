"""Compare graph imports with independent enumeration of all acyclic orientations."""

from collections import Counter
from itertools import combinations, permutations, product

from reproduce import by_order


def closure(n, arcs):
    """Compute positive-length transitive closure by adding intermediate vertices."""
    paths = set(arcs)
    for v in range(n):
        paths.update({(i, j) for i, b in paths if b == v for a, j in paths if a == v})
    return paths


def acyclic(n, edges):
    result = set()
    for mask in product((False, True), repeat=len(edges)):
        arcs = frozenset(
            (j, i) if flip else (i, j) for (i, j), flip in zip(edges, mask, strict=True)
        )
        if all(i != j for i, j in closure(n, arcs)):
            result.add(arcs)
    return result


def observed(n, edges):
    counts = Counter()
    for order in permutations(range(n)):
        h = by_order(order, edges)
        assert h.is_directed()
        assert set(h) == set(order)
        seen = frozenset(h.edges)
        for i, j in edges:
            assert ((i, j) in seen) == (order.index(i) < order.index(j))
        counts[seen] += 1
    assert set(counts) == acyclic(n, edges)
    return counts


def reachability(n, counts):
    histogram = Counter()
    for arcs, frequency in counts.items():
        histogram[len(closure(n, arcs))] += frequency
    return sorted(histogram.items())


def path(n):
    return [(i, i + 1) for i in range(n - 1)]


def main():
    edges = list(combinations(range(4), 2))
    sizes = Counter()
    for mask in product((False, True), repeat=len(edges)):
        subset = [edge for edge, active in zip(edges, mask, strict=True) if active]
        sizes[len(observed(4, subset))] += 1
    print("order 4: (orientations, graphs)", sorted(sizes.items()))
    for name, n, links in [
        ("path", 6, path(6)),
        ("star", 6, [(0, j) for j in range(1, 6)]),
        ("cycle", 5, [*path(5), (4, 0)]),
        ("complete", 5, list(combinations(range(5), 2))),
    ]:
        counts = observed(n, links)
        print(f"{name}({n}): orientations={len(counts)} orders={sum(counts.values())}")
        print("  (reachable pairs, orders)", reachability(n, counts))


if __name__ == "__main__":
    main()
