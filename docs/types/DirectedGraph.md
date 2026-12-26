# DirectedGraph

> Status: planned. How it is implemented is not decided yet.

A directed graph of edges between keys, optionally without cycles (a DAG).

## Purpose

- Describes how items depend on each other, for example a scene hierarchy or a build order.
- The graph is inside one entity. It is not the graph of entities formed by
  [entity references](EntityRef.md).
- Same as `DirectedGraph` in persistent-ds.

## Parameters

| Parameter | Meaning |
|-----------|---------|
| Node | The key type of a node, for example `ItemRef` or an integer |
| Flags | Optional, see below |

Each node type gets its own composite table, for example `DirectedGraph_ItemRef` or
`DirectedGraph_U32`. In C++, the graph is a template over the node type and that table:
`pds::DirectedGraph<pds::item_ref, pds::fbs::DirectedGraph_ItemRef>`, with the edit and view
classes `pds::DirectedGraphEdit` and `pds::DirectedGraphView`.

| Flag | Meaning |
|------|---------|
| `acyclic` | The graph must not have cycles, so it is a DAG |
| `rooted` | The graph has a list of roots, and every node must be reachable from a root |
| `single_root` | The graph must have exactly one root |

## Operations

- Add an edge, and check whether an edge exists.
- Add a root, and list the roots.
- List the successors of a node: the nodes it has edges to.

## Validation

- `acyclic`: the graph has no cycles.
- `rooted`: every node in an edge can be reached from a root.
- `single_root`: there is exactly one root.
