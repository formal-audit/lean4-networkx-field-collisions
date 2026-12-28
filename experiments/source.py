"""Check the installed implementation against the release file digests."""

import sys
from hashlib import sha256
from pathlib import Path

import networkx as nx


def verify():
    if not __debug__:
        raise RuntimeError("Run with assertions enabled")
    if nx.__version__ != "3.7":
        raise RuntimeError(f"Expected NetworkX 3.7, found {nx.__version__}")
    tree = Path(nx.__file__).resolve().parent
    records = Path(__file__).with_name("sources.sha256").read_text().splitlines()
    if not records:
        raise RuntimeError("Missing source digests")
    for record in records:
        digest, path = record.split(maxsplit=1)
        if sha256((tree / path).read_bytes()).hexdigest() != digest:
            raise RuntimeError(f"Source mismatch at networkx/{path}")


if __name__ == "__main__":
    verify()
    print(
        f"NetworkX {nx.__version__} sources verified on Python {sys.version.split()[0]}"
    )
