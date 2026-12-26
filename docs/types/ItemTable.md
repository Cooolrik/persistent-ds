# ItemTable

> Status: planned. How it is implemented is not decided yet.

An unordered map from a key to an item, like `std::unordered_map`. It is the main way to hold the
items of an entity, and the way to hold named fields, such as texture coordinate sets.

## Purpose

- Holds items by key, most often by [`ItemRef`](ItemRef.md).
- Same as `ItemTable` in persistent-ds.

## Parameters

| Parameter | Meaning |
|-----------|---------|
| Key | The key type, for example `ItemRef`, an integer or a string |
| Value | An item type, or a built-in item type such as `IndexedVector` or `Varying`. Not a value type: element and container types are only used for fields. |
| Flags | Optional, see below |

| Flag | Meaning |
|------|---------|
| `zero_keys` | Allow the zero key: 0, the "no item" id, or an empty string |
| `null_entities` | Allow entries without an item |

## Validation

- Keys are unique.
- No zero key, unless `zero_keys` is set.
- No entry without an item, unless `null_entities` is set.
- An entity can also require that all keys of one table exist in another table, or in a
  [`BidirectionalMap`](BidirectionalMap.md). In persistent-ds this was `ValidateAllKeysAreInTable`.

## Use cases

From [relentless-sg](https://github.com/Cooolrik/relentless-sg), a scene graph built on
persistent-ds:

- **Component tables:** a scene layer has a list of nodes, and one table per kind of node data:
  `Transforms` is an `ItemTable` from item id to `NodeTransform`, and `Geometries` an `ItemTable`
  from item id to `NodeGeometry`. A node only has an entry in the tables it needs. Every key in
  these tables must exist in the node list.
- **Named layers:** a mesh has `ItemTable`s from a layer name to an `IndexedVector`, for normals,
  tangents and colors, and an `ItemTable` from a name to a `Varying` for custom layers. The names
  of the tangent and bitangent layers must match the names of the texture coordinate layers.

What these show:

- The key is not a field of the item. The same item type can be used in tables with different
  keys.
- The item can be a user type or a built-in item type, such as `IndexedVector` or `Varying`.
- Keys are often checked against other tables.

## Named fields

Data whose fields are not known when the schema is written, such as the texture coordinate sets
of a mesh, is stored in an `ItemTable` from a name to an item, rather than in a fixed number of
fields. The item is a user item, or a built-in item type:

```
item TexCoordSet
{
    coords: IdxVector<FVec2>;
}

entity Mesh
{
    vertex_count: U32;
    positions: IdxVector<FVec3> (size: vertex_count);
    tex_coords: ItemTable<String, TexCoordSet>;
    tangents: ItemTable<String, IndexedVector<FVec4>>;
    custom: ItemTable<String, Varying>;
}
```

- **Only items as values:** element types and container types are kept separate from items.
  They are only used for fields, never as the value of an `ItemTable`:
  - **One kind of value:** the `ItemTable` code in every language only handles the item classes
    `X`, `XEdit` and `XView`.
  - **Fewer composite tables:** `pdsc` only generates `ItemTable` tables for item types, not for
    every key with each of the 324 value types.
  - **Values can grow:** a user item can get new fields later, for example a wrap mode for a
    texture coordinate set. A value type can never get more data without breaking stored files.
- **Built-in item types:** these are items, so `IndexedVector` and `Varying` can be used directly,
  as in persistent-ds.
- **Storage:** FlatBuffers has no vectors of vectors, so every value is a table either way. A user
  item costs the same as a value type would.
- **Cost:** one small item for each kind of named field, and one more call when reading, for
  example `Mesh.TexCoords().Find("uv0")->Coords()`.
- **Validation:** the entity checks the names across tables, for example that every tangent set
  has a texture coordinate set with the same name, and that every set has one value per vertex.
- **Later:** if the small items become tedious, `pdsc` could accept a value type as a short form,
  and generate the wrapping item itself.
