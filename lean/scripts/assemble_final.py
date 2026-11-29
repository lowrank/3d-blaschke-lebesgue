#!/usr/bin/env python3
"""Build the unconditional theorem, or one CI shard of its finite checks."""
import argparse
import json
import subprocess
from pathlib import Path

from generate_diagonal import grids

ROOT = Path(__file__).resolve().parents[1]
GENERATED = "BlaschkeLebesgue.Certificates.Generated"
SHARDS = 16


def run(*args):
    subprocess.run(args, cwd=ROOT, check=True)


def certificate_shards():
    cover = json.loads((ROOT / "data/diagonal_cover.json").read_text())
    jobs = sorted(grids(cover), key=lambda j: j.size**2 * (3 if j.axis == "p" else 1), reverse=True)
    shards = [[] for _ in range(SHARDS)]
    weights = [0]*SHARDS
    for job in jobs:
        i = min(range(SHARDS), key=weights.__getitem__)
        shards[i].append(f"{GENERATED}.DiagonalKernel.{job.name}")
        weights[i] += job.size**2 * (3 if job.axis == "p" else 1)
    for i, shard in enumerate(shards):
        shard.append(f"{GENERATED}.ShortHullKernel.Strip{i:02d}")
    return shards


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--shard", type=int, choices=range(SHARDS))
    group.add_argument("--restored", action="store_true", help="require each transferred module to be current")
    args = parser.parse_args()
    if args.shard is not None:
        for module in certificate_shards()[args.shard]:
            print(f"Checking {module}", flush=True)
            run("lake", "build", module)
        return
    if args.restored:
        # The shard artifacts carry the expensive leaves. Build their small
        # shared imports before asking Lake to verify every transferred trace.
        run("lake", "build", "BlaschkeLebesgue.Certificates.DiagonalNumerics",
            "BlaschkeLebesgue.Certificates.ShortHullComputation")
        run("lake", "--no-build", "build", *(module for shard in certificate_shards() for module in shard))
    run("lake", "build", "BlaschkeLebesgue", "Challenge", "Solution")
    run("lake", "env", "lean", "FinalAxiomAudit.lean")


if __name__ == "__main__":
    main()
