# EntityRef

> Status: planned. How it is implemented is not decided yet.

An element type: a reference from one entity to another entity, by its hash.

## Purpose

- The only way to refer to something outside the entity.
- In C++ it is `pds::entity_ref`.
- persistent-ds also had `entity_ref`, but as a fixed 256-bit hash. In pds the hash is a
  [multihash](ValueTypes.md), and it is stored once, in the header.

## Rules

- The target entity must already be written, so references never form a loop.
- A reference names the type of its target entity. When the target is read, its type is checked.
- An empty reference means "no entity".
- The hashes of all referenced entities are stored once, in the entity's [envelope](Envelope.md)
  header. The graph of entities can therefore be built from the headers alone.
