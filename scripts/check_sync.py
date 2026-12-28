"""Check the standalone statement interface and its mathematical references."""

import json
import re
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def require(ok, why):
    if not ok:
        raise SystemExit(why)


def content(rel):
    return (ROOT / rel).read_text(encoding="utf-8")


def main():
    name = tomllib.loads(content("lakefile.toml"))["defaultTargets"][0]
    statement = content("Palomar/Challenge.lean")
    proof = content("Palomar/Solution.lean")
    definitions = content(f"{name}/Defs.lean")
    cfg = json.loads(content("Palomar/comparator.json"))
    yaml = content("Palomar/formalization.yaml")
    audit = content("scripts/Audit.lean")
    map_text = content("docs/results.md")
    paper = content("docs/paper/main.tex")
    require(statement.startswith(definitions), "Challenge definitions differ")
    require(
        cfg["challenge_module"] == "Palomar.Challenge"
        and cfg["solution_module"] == "Palomar.Solution"
        and cfg["enable_nanoda"] is True
        and cfg["definition_names"] == []
        and set(cfg["permitted_axioms"])
        == {"propext", "Quot.sound", "Classical.choice"},
        "Unexpected Comparator configuration",
    )
    pattern = r"^theorem (\w+).*? :=(?= by sorry|\n  " + name + r"\.)"

    def headers(s):
        return [m[0] for m in re.finditer(pattern, s, re.MULTILINE | re.DOTALL)]

    require(headers(statement) == headers(proof), "Solution type mismatch")
    names = re.findall(r"^theorem (\w+)", statement, re.MULTILINE)
    require(
        names and len(names) == len(set(names)) == len(headers(statement)),
        "Statement list",
    )
    fqn = [f"{name}Challenge.{x}" for x in names]
    require(fqn == cfg["theorem_names"], "Comparator coverage")
    require(
        fqn == re.findall(r"^ +lean: (\S+)$", yaml, re.MULTILINE), "Metadata coverage"
    )
    labels = re.findall(r'^ +- source: "([^"]+)"$', yaml, re.MULTILINE)
    require(len(labels) == len(names), "Missing statement labels")
    for label, theorem in zip(labels, names, strict=True):
        require(r"\label{" + label + "}" in paper, f"Missing manuscript label {label}")
        require(f"`{theorem}`" in map_text, f"Unmapped statement {theorem}")
    recorded = content("docs/results/lean.txt").splitlines()
    require(
        sorted(fqn) == sorted(line.split()[0] for line in recorded), "Audit coverage"
    )
    sources = [
        ROOT / f"{name}.lean",
        ROOT / "Palomar/Solution.lean",
        *sorted((ROOT / name).rglob("*.lean")),
    ]
    for source in sources + [ROOT / "scripts/Audit.lean"]:
        text = source.read_text()
        require(text.startswith("module\n"), f"Module header in {source.name}")
        require(
            not re.search(
                r"\b(sorry|admit|native_decide|implemented_by|unsafe)\b|^ *(?:private +)?axiom ",
                text,
                re.MULTILINE,
            ),
            f"Trust boundary in {source.name}",
        )
        if source in sources:
            mod = ".".join(source.relative_to(ROOT).with_suffix("").parts)
            require(
                f"import all {mod}" in audit.splitlines(), f"Unaudited module {mod}"
            )
    for md in [ROOT / "README.md", *sorted((ROOT / "docs").rglob("*.md"))]:
        for link in re.findall(r"\]\(([^)]+)\)", md.read_text()):
            target = link.split("#", 1)[0]
            if target and "://" not in target:
                require(
                    (md.parent / target).exists(),
                    f"Broken link in {md.name} to {target}",
                )
    require(
        (ROOT / "docs/paper/main.pdf").read_bytes().startswith(b"%PDF-"), "Missing PDF"
    )
    print("Statements, audit, labels and local links agree.")


if __name__ == "__main__":
    main()
