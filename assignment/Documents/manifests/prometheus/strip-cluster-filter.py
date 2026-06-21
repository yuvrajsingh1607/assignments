#!/usr/bin/env python3
"""
strip-cluster-filter.py

Removes cluster="$cluster" (and similar variants) from every PromQL
expression in an exported Grafana dashboard JSON file, since the
$cluster variable has no matching label in a single-cluster setup.

Usage:
    python3 strip-cluster-filter.py input-dashboard.json output-dashboard.json
"""
import json
import re
import sys

CLUSTER_PATTERNS = [
    r',\s*cluster="\$cluster"',   # ", cluster=\"$cluster\"" (with leading comma)
    r'cluster="\$cluster",\s*',   # "cluster=\"$cluster\", " (with trailing comma)
    r'\{cluster="\$cluster"\}',   # "{cluster=\"$cluster\"}" (only label in braces)
]

def clean_expr(expr: str) -> str:
    original = expr
    for pattern in CLUSTER_PATTERNS:
        expr = re.sub(pattern, '', expr)
    # Clean up any now-empty braces left behind: foo{} -> foo
    expr = re.sub(r'\{\}', '', expr)
    # Clean up double commas or stray leading commas inside braces: {, foo} -> {foo}
    expr = re.sub(r'\{\s*,\s*', '{', expr)
    expr = re.sub(r',\s*\}', '}', expr)
    if expr != original:
        print(f"  Changed:\n    FROM: {original}\n    TO:   {expr}")
    return expr

def walk(obj):
    """Recursively walk the JSON structure, fixing any 'expr' keys found."""
    if isinstance(obj, dict):
        for k, v in obj.items():
            if k == "expr" and isinstance(v, str) and "cluster" in v:
                obj[k] = clean_expr(v)
            else:
                walk(v)
    elif isinstance(obj, list):
        for item in obj:
            walk(item)

def main():
    if len(sys.argv) != 3:
        print(f"Usage: {sys.argv[0]} input.json output.json")
        sys.exit(1)

    in_path, out_path = sys.argv[1], sys.argv[2]

    with open(in_path) as f:
        data = json.load(f)

    print(f"Scanning {in_path} for cluster=\"$cluster\" filters...\n")
    walk(data)

    with open(out_path, "w") as f:
        json.dump(data, f, indent=2)

    print(f"\nDone. Cleaned dashboard written to {out_path}")
    print("Import this file in Grafana: Dashboards -> New -> Import -> Upload JSON file")

if __name__ == "__main__":
    main()
