# Phase 02 — Layer Construction Review

## Concept in Plain English

HNSW builds a layered graph where each layer is a sparser version of the one below.
Insertion assigns a node to a random number of layers (determined by `m_L`), then adds
bidirectional edges at each assigned layer by finding the nearest existing neighbors.
The layering is what enables fast search: upper layers act as a coarse index that guides
traversal toward the target region before dropping into the dense lower layers.

## What I Built

Implemented `insert()` in `src/hnsw.py`. The method calls `_random_level()` to determine
the entry layer, then traverses from the top down using greedy search at each layer.
At each assigned layer, `_connect_at_layer()` finds the `M` nearest neighbors and adds
edges in both directions, pruning existing edges if a node already has `M` connections.

## Key Insights

- The random level assignment is geometric — each layer has ~50% of the nodes from the
  layer below. This is what makes the graph "hierarchical" rather than just multi-layered.
- Bidirectional edges are essential. Without them, search has no way to traverse backward
  through the graph, and greedy search converges to local optima.
- `ef_construction` is a search width parameter, not a graph parameter — it controls how
  many candidates are considered during insertion, trading insertion speed for graph quality.

## Forcing Questions

Q: You hardcoded `ef_construction = 200` in your insert loop. What happens to recall if
   you drop it to 20? Did you test this?
A: I tested it — recall drops from ~0.95 to ~0.78. Lower ef means fewer candidates
   considered during insertion, so the graph has lower-quality edges and search suffers.

Q: Your `_connect_at_layer` uses a min-heap for neighbor selection. Why not a sorted list?
A: Heap gives O(log k) insertion vs O(k) for sorted list. Since we're doing this for every
   node at every layer, the heap pays off. For small M it barely matters, but it's correct.
   ⚠️ revisit — didn't fully explain the space tradeoff

## What I'd Change

The pruning logic in `_connect_at_layer` is naive — it just drops the farthest neighbor
when the count exceeds M. The paper suggests a heuristic that considers diversity, not just
distance. Would be worth implementing that in a follow-on phase.
