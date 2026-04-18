# Phase 02 — Layer Construction

## Mental Model

An HNSW graph is a stack of graphs, each sparser than the one below it. The bottom layer
contains every node. Each higher layer contains a random subset — roughly half as many as
the layer below. When you insert a node, you decide probabilistically how many layers it
appears in. A node that appears in layer 3 is also in layers 2, 1, and 0.

The key insight: layers aren't separate graphs. They share nodes. A node's neighbors in
layer 2 are a different set of connections than its neighbors in layer 0, but the node
itself exists in all layers it was assigned to.

Layer assignment is random, governed by a parameter `m_L`. Higher `m_L` → more nodes in
upper layers → denser upper layers → slower insertion, faster search. This tradeoff is
fundamental — it's why HNSW is configurable and why the defaults matter.

## What You're Building

Implement `insert(node)` in `src/hnsw.py`. This method determines a node's entry layer,
traverses from the top of the graph down to layer 0, and adds bidirectional edges at each
layer the node is assigned to.

## Scaffold Map

| File | What's there | Your job |
|------|-------------|----------|
| `src/hnsw.py` | `HNSW` class, `_random_level()`, `_select_neighbors()`, data structures | Implement `insert()` and `_connect_at_layer()` — marked TODO |
| `src/test_insert.py` | Test harness: inserts 100 nodes, checks edge counts and layer distribution | Run after your implementation; should pass without changes |

## Probe Areas

Think about these while you build — they'll become the forcing questions at review time:

- What determines how many layers a new node is assigned to?
- Why are connections bidirectional, and what breaks if they aren't?
- What's the role of `ef_construction` during insertion?
- What happens to graph quality if `M` (max connections per node) is too low? Too high?

## Estimated Time

~4 hours
