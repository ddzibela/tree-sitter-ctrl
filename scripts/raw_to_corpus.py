#!/usr/bin/env python3
"""Rewrite raw parse trees in tree-sitter corpus files as S-expressions.

Turns the indented tree with positions, as shown by the tree-sitter playground,
found below a `---` divider:

    class_specifier [0, 0] - [2, 1]
      name: type_identifier [0, 6] - [0, 10]

into the syntax `tree-sitter test` expects:

    (class_specifier
      name: (type_identifier))

Test headers, source code and trees that are already S-expressions are left
untouched, so the script can safely be run repeatedly.

Usage:
    raw_to_corpus.py FILE...      print the converted file(s) to stdout
    raw_to_corpus.py -i FILE...   rewrite the file(s) in place
"""

import argparse
import re
import sys

HEADER = re.compile(r"={3,}")
DIVIDER = re.compile(r"-{3,}\s*$")
NODE = re.compile(
    r"(?P<indent> *)"
    r"(?:(?P<field>\w+): )?"
    r"(?:(?P<missing>MISSING) )?"
    r"(?P<name>\w+|\".*\"|\S+)"
    r" \[\d+, \d+\] - \[\d+, \d+\]\s*$"
)


def convert_tree(nodes):
    """Convert a list of NODE matches to S-expression lines."""
    out = []
    open_indents = []  # indentation of every node that is not closed yet
    for node in nodes:
        name = node["name"]
        named = re.fullmatch(r"\w+", name)
        if node["missing"]:
            if not named:
                name = '"{}"'.format(name.strip('"'))
            name = f"MISSING {name}"
        elif not named:
            continue  # anonymous tokens are not part of the expected output

        indent = len(node["indent"])
        while open_indents and open_indents[-1] >= indent:
            open_indents.pop()
            out[-1] += ")"
        field = f"{node['field']}: " if node["field"] else ""
        out.append(f"{'  ' * len(open_indents)}{field}({name}")
        open_indents.append(indent)
    if out:
        out[-1] += ")" * len(open_indents)
    return out


def convert(text, filename):
    lines = text.splitlines()
    out = []
    i = 0
    while i < len(lines):
        out.append(lines[i])
        i += 1
        if not DIVIDER.match(lines[i - 1]):
            continue

        # Everything up to the next test header is the expected tree.
        end = i
        while end < len(lines) and not HEADER.match(lines[end]):
            end += 1
        block = [(n, lines[n]) for n in range(i, end) if lines[n].strip()]
        nodes = [NODE.match(line) for _, line in block]
        if not any(nodes):
            continue  # already converted, or a `---` inside source code
        if not all(nodes):
            if any(DIVIDER.match(line) for _, line in block):
                continue  # `---` in source code; the real divider follows
            bad = next(n for (n, _), node in zip(block, nodes) if not node)
            raise ValueError(f"{filename}:{bad + 1}: not a tree node: {lines[bad]!r}")

        out += ["", *convert_tree(nodes), ""]
        i = end
    return "\n".join(out).rstrip("\n") + "\n"


def main():
    parser = argparse.ArgumentParser(
        description="Rewrite raw parse trees in corpus files as S-expressions."
    )
    parser.add_argument("files", nargs="+", metavar="FILE")
    parser.add_argument("-i", "--in-place", action="store_true",
                        help="rewrite the files instead of printing to stdout")
    args = parser.parse_args()

    for filename in args.files:
        with open(filename, encoding="utf-8") as f:
            text = f.read()
        try:
            result = convert(text, filename)
        except ValueError as error:
            sys.exit(f"error: {error}")
        if not args.in_place:
            sys.stdout.write(result)
        elif result != text:
            with open(filename, "w", encoding="utf-8") as f:
                f.write(result)


if __name__ == "__main__":
    main()
