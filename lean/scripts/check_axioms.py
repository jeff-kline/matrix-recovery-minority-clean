#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only
"""Check a Lean `#print axioms` report against the audit file.

Usage: check_axioms.py AUDIT.lean AXIOMS.txt
Every `#print axioms NAME` line of the audit file must match exactly one report
entry for NAME, and that entry must list only standard axioms (propext,
Classical.choice, Quot.sound). Entries may wrap over several lines. Missing,
duplicate, extra or non-standard entries, Lean errors, or an empty report fail.
"""
import re
import sys

STANDARD = {"propext", "Classical.choice", "Quot.sound"}


def main(audit_path, report_path):
    expected = []
    with open(audit_path, encoding="utf-8") as f:
        for line in f:
            m = re.match(r"\s*#print\s+axioms\s+(\S+)\s*$", line)
            if m:
                expected.append(m.group(1))
    with open(report_path, encoding="utf-8") as f:
        report = f.read()
    problems = []
    if not expected:
        problems.append("audit file lists no #print axioms lines")
    if re.search(r"error:|unknown (constant|identifier)", report):
        problems.append("report contains Lean errors")
    flat = " ".join(report.split())
    entries = {}
    for m in re.finditer(r"'([^']+)' depends on axioms: \[([^\]]*)\]", flat):
        entries.setdefault(m.group(1), []).append([a.strip() for a in m.group(2).split(",") if a.strip()])
    for m in re.finditer(r"'([^']+)' does not depend on any axioms", flat):
        entries.setdefault(m.group(1), []).append([])
    for name in expected:
        found = entries.get(name, [])
        if len(found) != 1:
            problems.append(f"{name}: {len(found)} report entries (expected 1)")
            continue
        bad = [a for a in found[0] if a not in STANDARD]
        if bad:
            problems.append(f"{name}: non-standard axioms {bad}")
    for name in entries:
        if name not in expected:
            problems.append(f"{name}: in the report but not in the audit file")
    if problems:
        print("axiom check FAILED:")
        for p in problems:
            print("  " + p)
        return 1
    print(f"axiom check passed: {len(expected)} declarations, each matched once, standard axioms only")
    return 0


if __name__ == "__main__":
    if len(sys.argv) != 3:
        print(__doc__)
        sys.exit(2)
    sys.exit(main(sys.argv[1], sys.argv[2]))
