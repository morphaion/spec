#!/usr/bin/env python3
"""Mechanical consistency checks of the Morphaion spec, run in CI.

The checks a machine can decide without judgment (the spec-consistency
skill and the spec-reviewer agent cover the rest):

1. Axioms: docs/model.md section 5 and the white paper's Appendix A list
   the same number of axioms, and the same ones are kernel axioms.
2. Stated counts: every "N axioms", "N standard concepts" and
   "N primitives" in the documents matches the lists in docs/model.md.
3. Reserved words: docs/grammar.ebnf (B.6) and docs/language.md name the
   same reserved words.
4. Links: every relative Markdown link points at a file that exists.

Standard library only. Exit status 1 when a check fails.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOCS = ["README.md", "AGENTS.md", *sorted(str(p.relative_to(ROOT)) for p in (ROOT / "docs").glob("*.md"))]
NUMBERS = {w: i for i, w in enumerate(
    "zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen "
    "sixteen seventeen eighteen nineteen twenty".split())}

problems = []


def fail(where, msg):
    problems.append(f"{where}: {msg}")


def read(rel):
    return (ROOT / rel).read_text(encoding="utf-8")


def section(text, start, end):
    """The lines from the heading matching start up to the next heading matching end."""
    m = re.search(start, text, re.M)
    if not m:
        return None, 0
    rest = text[m.end():]
    e = re.search(end, rest, re.M)
    line = text[:m.start()].count("\n") + 1
    return (rest[:e.start()] if e else rest), line


def numbered(block):
    return re.findall(r"^(\d+)\. (.*)$", block, re.M)


def check_axioms():
    model, _ = section(read("docs/model.md"), r"^## 5\. Axioms", r"^#{2,3} ")
    paper, _ = section(read("docs/whitepaper.md"), r"^## Appendix A\.", r"^## ")
    if model is None or paper is None:
        fail("docs", "cannot find model.md section 5 or the white paper's Appendix A")
        return None
    m, p = numbered(model), numbered(paper)
    if [n for n, _ in m] != [str(i) for i in range(1, len(m) + 1)]:
        fail("docs/model.md §5", "the axioms are not numbered 1, 2, 3, … in order")
    if len(m) != len(p):
        fail("docs/whitepaper.md Appendix A", f"lists {len(p)} axioms, docs/model.md §5 lists {len(m)}")
    kernel = {int(n) for n, text in m if text.startswith("(K)")}
    stated = re.search(r"Axioms ([\d–,\s and]+) form the kernel", paper)
    if stated:
        named = set()
        for part in re.split(r",|\band\b", stated.group(1)):
            part = part.strip()
            if "–" in part:
                a, b = part.split("–")
                named |= set(range(int(a), int(b) + 1))
            elif part:
                named.add(int(part))
        if named != kernel:
            fail("docs/whitepaper.md Appendix A",
                 f"names kernel axioms {sorted(named)}, docs/model.md §5 marks {sorted(kernel)} with (K)")
    else:
        fail("docs/whitepaper.md Appendix A", "does not say which axioms form the kernel")
    return len(m)


def count_concepts():
    block, _ = section(read("docs/model.md"), r"^## 4\. Standard library", r"^### ")
    if block is None:
        fail("docs/model.md", "cannot find section 4")
        return None
    rows = [l for l in block.splitlines() if l.startswith("| ") and not l.startswith("| Concept")]
    return len(rows)


def check_counts(actual):
    pattern = re.compile(r"\b(\d+|" + "|".join(NUMBERS) + r")\s+(standard\s+)?(axioms|concepts|primitives)\b", re.I)
    for rel in DOCS:
        for i, line in enumerate(read(rel).splitlines(), 1):
            for m in pattern.finditer(line):
                word, what = m.group(1).lower(), m.group(3).lower()
                n = int(word) if word.isdigit() else NUMBERS[word]
                if what in actual and actual[what] is not None and n != actual[what]:
                    fail(f"{rel}:{i}", f'says "{m.group(0)}", docs/model.md has {actual[what]}')


def check_reserved():
    grammar, _ = section(read("docs/grammar.ebnf"), r"B\.6 Reserved words", r"^/\* -{5,}")
    if grammar is None:
        fail("docs/grammar.ebnf", "cannot find B.6 Reserved words")
        return
    rules = re.findall(r"^(Reserved|FutureReserved)\s*::=(.*?)(?=^\S|\Z)", grammar, re.M | re.S)
    in_grammar = set()
    for _, body in rules:
        in_grammar |= set(re.findall(r"'([a-z]+)'", body))
    lang = read("docs/language.md")
    m = re.search(r"\*\*Few reserved words, and a fixed set\.\*\*(.*?)Every other keyword", lang, re.S)
    if not m:
        fail("docs/language.md", "cannot find the paragraph 'Few reserved words, and a fixed set.'")
        return
    in_language = set(re.findall(r"`([a-z]+)`", m.group(1)))
    for w in sorted(in_grammar - in_language):
        fail("docs/language.md", f"does not list the reserved word '{w}' of grammar B.6")
    for w in sorted(in_language - in_grammar):
        fail("docs/grammar.ebnf B.6", f"does not reserve '{w}', which docs/language.md lists")


def check_links():
    files = [p for p in ROOT.rglob("*.md") if "agent-workbench" not in p.parts and ".git" not in p.parts]
    link = re.compile(r"\]\(([^)\s]+)\)")
    for path in sorted(files):
        text = path.read_text(encoding="utf-8")
        text = re.sub(r"```.*?```", "", text, flags=re.S)
        for i, line in enumerate(text.splitlines(), 1):
            for target in link.findall(line):
                if re.match(r"[a-z]+:", target) or target.startswith("#"):
                    continue
                file = target.split("#")[0]
                if file and not (path.parent / file).exists():
                    fail(f"{path.relative_to(ROOT)}:{i}", f"links to {file}, which does not exist")


def main():
    axioms = check_axioms()
    check_counts({"axioms": axioms, "concepts": count_concepts(), "primitives": 3})
    check_reserved()
    check_links()
    for p in problems:
        print(p)
    print(f"spec consistency: {'ok' if not problems else f'{len(problems)} problem(s)'}")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
