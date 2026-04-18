# Understanding HNSW

## Concept
Hierarchical Navigable Small World graphs — how approximate nearest neighbor search can be
done in O(log n) time by building a layered graph structure. Confused about why "greedy
search" works and what the layers actually do.

## What The User Already Knows
Familiar with basic graph algorithms (BFS, DFS). Has used vector databases (Pinecone) but
never understood what was happening underneath. No prior exposure to ANN algorithms.

## Research Findings

### Core Mechanics
The non-obvious part: HNSW doesn't just search faster because of the layers — it searches
faster because the layers create a routing structure that's impossible to get from a flat
graph. The upper layers don't contain "summary nodes," they contain the same nodes but with
longer-range edges. This is what allows greedy search to escape local optima.

### Common Misconceptions
People think the layers are like a tree (summarizing below). They're not — they're the same
graph at different densities. Also: `ef_construction` and `ef` (search) are often conflated.
They're separate parameters with different effects.

### Minimum Buildable Unit
A working NSW graph (no layers) with insert + greedy search + recall measurement. That's
the core algorithm. HNSW is just NSW with layers on top.

### Prerequisites Flagged
- Approximate Nearest Neighbor basics (why exact search doesn't scale): user decided to
  read one article first, then proceed.
- Skip lists (structural analogy): user already understood this.

## Medium
`implement-scratch` — the mechanics of HNSW are entirely in the graph construction and
traversal logic. Building it from scratch is the only way to understand why greedy search
works. No library wrapping, no shortcuts.

## Viz
Enabled — `graph-traversal` type. HNSW has strong spatial intuition (nodes in space,
edges crossing layers, search path descending through layers). Seeing the search path
traverse layers in real time makes the algorithm click in a way static diagrams don't.

## Language
Python
