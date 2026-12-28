"""Draw measured path orientations and their ordered-pair reachability."""

from canvas import INK, LIGHT, MUTED, RUST, SEA, box, finish, label, line, start
from reproduce import by_order
from spectrum import closure, observed, path, reachability


def network(y, order, color):
    h = by_order(order, path(6))
    label(
        35, y - 37, f"Visit order    {'  '.join(map(str, order))}", 17, MUTED, "start"
    )
    p = len(closure(6, h.edges))
    label(443, y - 37, f"{p} pairs", 17, color, "end", True)
    for i, j in h.edges:
        sig = 1 if i < j else -1
        x0 = 59 + i * 72 + 20 * sig
        x1 = 59 + j * 72 - 22 * sig
        line(x0, y, x1, y, color, 3)
        for dy in [-6, 6]:
            line(x1, y, x1 - 9 * sig, y + dy, color, 3)
    for i in h:
        x = 59 + 72 * i
        box(x - 18, y - 18, 36, 36, color, 18)
        label(x, y + 6, i, 17, "white", bold=True)


def main():
    start(
        920,
        308,
        "One path, many acyclic orientations",
        "A table named directed turns an undirected path into a DAG. Counts show how many of all orders produce each reachability total.",
    )
    label(34, 35, "Same undirected path", 22, INK, "start", True)
    network(121, [0, 1, 2, 3, 4, 5], SEA)
    network(234, [0, 2, 4, 1, 3, 5], RUST)
    label(499, 35, "Node orders by reachable pairs", 21, INK, "start", True)
    freq = dict(reachability(6, observed(6, path(6))))
    for i in range(5, 16):
        x = 518 + 35 * (i - 5)
        value = freq.get(i, 0)
        c = SEA if i == 15 else RUST if i == 5 else INK
        line(x, 86, x, 246, LIGHT, 22)
        if value > 0:
            h = max(2, 160 * value / 300)
            box(x - 11, 246 - h, 22, h, c)
            label(x, 236 - h, value, 15, c, bold=True)
        label(x, 271, i, 15, MUTED)
    line(500, 247, 887, 247, MUTED, 1)
    finish()


if __name__ == "__main__":
    main()
