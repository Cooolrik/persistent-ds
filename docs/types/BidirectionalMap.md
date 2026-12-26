# BidirectionalMap

> Status: planned. How it is implemented is not decided yet.

A one-to-one map that can be searched in both directions: from key to value, and from value to key.

## Purpose

- For example a map between item ids and names, where both directions are needed.
- Same as `BidirectionalMap` in persistent-ds.

## Parameters

| Parameter | Meaning |
|-----------|---------|
| Key | The key type, for example `ItemRef`, an integer or a string |
| Value | The value type, for example `ItemRef`, an integer or a string |

## Operations

- Add a pair.
- Find the value of a key, and the key of a value.
- Remove a pair, by key or by value.

## Validation

- Keys are unique.
- Values are unique.
