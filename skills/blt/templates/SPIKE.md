# Spike — Can greedy search find nearest neighbors without layers?
Date: 2026-04-15

## What Was Tested
Whether a flat NSW graph (no layers) achieves >80% recall on 1000 random 128-dim vectors
using greedy search from a fixed entry point.

## Pass/Fail Condition
Recall@10 ≥ 0.80 on 100 test queries. Fail if below that or if implementation won't run
within the spike time box.

## Result
pass

## What It Revealed
Greedy search works on a flat NSW graph with ~0.87 recall when M=16. The failure modes are
clear: if the entry point is unlucky (far from the query region), greedy search gets stuck.
That's exactly what layers solve — they give you a better starting point at each scale.

## Recommendation
proceed to /blt:start

The core algorithm is buildable and the learning surface is real. HNSW adds layers on top
of exactly what this spike built — good foundation to proceed from.
