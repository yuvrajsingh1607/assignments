#!/usr/bin/env python3
"""
fix-dcgm-datasource.py

The official NVIDIA DCGM Exporter Grafana dashboard (ID 12239) ships with
every panel/variable referencing a template placeholder datasource name,
"${DS_PROMETHEUS}", which Grafana's import flow is supposed to substitute
with the real datasource picked during import. If that substitution doesn't
happen (a known rough edge), every panel ends up pointed at a literal,
nonexistent datasource and shows "No data" even though the underlying
metrics and queries are completely correct.

This script replaces every occurrence of the placeholder with your real
Prometheus datasource name.

Usage:
    python3 fix-dcgm-datasource.py input.json output.json "Prometheus"
"""
import json
import sys

def main():
    if len(sys.argv) != 4:
        print(f"Usage: {sys.argv[0]} input.json output.json <datasource_name>")
        sys.exit(1)

    in_path, out_path, ds_name = sys.argv[1], sys.argv[2], sys.argv[3]

    with open(in_path) as f:
        raw = f.read()

    occurrences = raw.count("${DS_PROMETHEUS}")
    print(f"Found {occurrences} occurrence(s) of \"${{DS_PROMETHEUS}}\"")

    fixed = raw.replace("${DS_PROMETHEUS}", ds_name)

    # Validate it's still well-formed JSON after the substitution
    json.loads(fixed)

    with open(out_path, "w") as f:
        f.write(fixed)

    print(f"Fixed dashboard written to {out_path}")
    print(f"All datasource references now point to: \"{ds_name}\"")

if __name__ == "__main__":
    main()