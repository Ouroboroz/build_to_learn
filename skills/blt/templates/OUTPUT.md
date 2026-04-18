# Understanding HNSW — Learning Document

## The Concept

HNSW (Hierarchical Navigable Small World) is a graph-based algorithm for approximate
nearest neighbor search. It builds a layered graph where each layer is a sparser version
of the one below, enabling fast traversal from a coarse global view down to fine-grained
local neighborhoods. The "small world" property means any two nodes are reachable in a
logarithmic number of hops — HNSW deliberately constructs graphs with this property.

## What I Built

A working HNSW implementation in Python: insertion with probabilistic layer assignment,
greedy search with beam width control, and an HTML visualization showing traversal paths
through the graph layers in real time.

## Phase Breakdown

### Phase 01 — Graph Fundamentals
**Concept:** Navigable small world graphs — how random long-range edges create logarithmic
reachability across a graph.
**Built:** `SmallWorldGraph` class with greedy search and a brute-force recall calculator.
**Key insights:** Long-range edges aren't just shortcuts — they're what makes greedy search
converge globally. Without them, greedy search gets stuck in local optima.
**Forcing questions:** Explained why greedy search works on NSW but fails on random graphs.
Correctly identified that the stopping condition is "no closer neighbor," not "reached target."

### Phase 02 — Layer Construction
**Concept:** Layering: each upper layer is a ~50% random subset of the one below, creating
a coarse-to-fine index structure.
**Built:** `HNSW.insert()` with random level assignment and bidirectional edge management.
**Key insights:** `ef_construction` is a search parameter, not a graph parameter. Dropping
it from 200 → 20 cut recall from 0.95 → 0.78. Bidirectional edges are non-negotiable.
**Forcing questions:** Shallow on the space/time tradeoff of heap vs sorted list. Flagged
for revisit.

### Phase 03 — Search Traversal
**Concept:** Greedy search descends through layers, using each layer to zoom in toward the
query before dropping to the next.
**Built:** `HNSW.search()` with configurable `ef` (beam width) and k-nearest output.
**Key insights:** `ef` at search time is independent of `ef_construction` — you can trade
speed for recall dynamically without rebuilding the graph.
**Forcing questions:** Correctly explained the coarse-to-fine traversal. Identified that
increasing ef beyond ~200 yields diminishing returns on recall for most datasets.

### Phase 04 — Performance Behavior
**Concept:** How HNSW scales with dataset size, dimensionality, and parameter choices.
**Built:** Benchmark harness comparing HNSW vs brute force across dataset sizes 1k–100k.
**Key insights:** Build time is O(n log n). Search is O(log n). Both are sensitive to M
(max connections) — high M improves recall but costs memory and build time superlinearly.

## Cross-Phase Insights

Phases 01 and 03 are the same algorithm at different scales. NSW greedy search IS HNSW
search — HNSW just runs it on multiple graph layers. Understanding phase 01 made phase 03
trivial. The real novelty in HNSW is the insertion (phase 02), not the search.

The `ef` parameter appears in both insertion (phase 02) and search (phase 03) but means
slightly different things. In insertion it controls graph quality; in search it controls
recall/speed tradeoff. Conflating them early caused confusion that only cleared up by
building both.

## What The Build Revealed

Reading about HNSW, I thought the layering was the clever part. Building it revealed that
the layering is simple — what's actually clever is that bidirectional edges + greedy search
create a self-organizing structure where the graph improves as you insert more nodes. The
"small world" property emerges from the construction, it's not imposed.

## What I'd Build Next

- Implement the diversity-based neighbor pruning heuristic from the original paper
- Add product quantization for memory-efficient storage
- Compare HNSW vs IVF-PQ on a real embedding dataset (e.g. GloVe or CLIP)
