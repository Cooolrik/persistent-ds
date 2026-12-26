# IndexedVector

> Status: planned. How it is implemented is not decided yet.

A vector of values, plus a vector of indices into it.

## Purpose

- Stores each distinct value once, and uses indices to refer to them. For example the vertices of
  a mesh, and the triangles as indices into the vertices.
- Two forms, as in persistent-ds:
  - the container type `IdxVector`, which holds [elements](ValueTypes.md), such as `FVec3`
  - the built-in item type `IndexedVector`, which holds items
- Both forms share one implementation.

## Parameters

| Parameter | Meaning |
|-----------|---------|
| Value | An element type, or an item type |

## Validation

- Every index is smaller than the number of values.
