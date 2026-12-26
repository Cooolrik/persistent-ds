# The pds schema language

> Status: draft. The choices marked "to confirm" are proposals that are not decided yet.

Users describe their entities and items in `.pds` files. `pdsc` reads them and writes:

- plain `.fbs` files, which any FlatBuffers implementation can use to read pds files
- the code for each language: the FlatBuffers code, and the pds classes `X`, `XEdit` and `XView`

The syntax is close to FlatBuffers `.fbs` files, but pds concepts, such as value types and
built-in item types, are written directly. The full grammar is in [pds.ebnf](pds.ebnf). This
document describes the rules that the grammar cannot express.

## Example

```
include "materials.pds";

namespace geometry;

/// One set of texture coordinates.
item TexCoordSet
{
    coords: IdxVector<FVec2>;
}

/// A triangle mesh, with optional per-vertex data and user data.
entity Mesh
{
    name: String;
    description: OptionalValue<String>;
    vertex_count: U32;
    scale: Float = 1.0;
    transform: FMat4;
    positions: IdxVector<FVec3> (size: vertex_count);
    normals: Vector<FVec3> (size: vertex_count);
    colors: OptionalIdxVector<U8Vec4> (size: vertex_count);
    tex_coords: ItemTable<String, TexCoordSet>;
    tangents: ItemTable<String, IndexedVector<FVec4>> (optional);
    material: EntityRef<materials.Material>;
    custom: ItemTable<String, Varying>;
    blind: Varying (optional);
}
```

## File

- **Order:** a file starts with its `include` lines, followed by `namespace` lines, entities and
  items, in any order.
- **Includes:** `include "other.pds";` makes the entities and items of another file available. The
  path is relative to the file that includes it. Each file is read once, even if it is included
  more than once.
- **Namespaces:** `namespace a.b;` sets the namespace of the entities and items that follow it,
  until the next `namespace` line. A file must set a namespace before its first entity or item.
  The namespace is part of the type name stored in each entity file, for example
  `geometry.Mesh`.
- **Comments:**
  - `//` starts a comment that runs to the end of the line. It is ignored.
  - `///` starts a doc comment. It belongs to the entity, item or field that follows it, and is
    copied into the generated `.fbs` files and code.

## Names

| What | Style | Example |
|------|-------|---------|
| Entities and items | PascalCase, letters and digits only | `Mesh`, `TexCoordSet` |
| Fields | snake_case | `vertex_count` |
| Namespaces | lower case, parts separated by `.` | `geometry`, `game.world` |

- **No `_` in type names:** the names of composite tables join their parts with `_`, for example
  `ItemTable_String_TexCoordSet`, so a type name cannot contain `_`.
- **Other namespaces:** an item or entity in another namespace is written with its namespace, for
  example `materials.Material`. A name without a namespace is looked up in the current namespace.
- **Reserved names:**
  - the keywords `include`, `namespace`, `entity`, `item`, `true` and `false`
  - the names of the element types, container types and built-in item types
  - `XEdit` and `XView`, when the namespace has an entity or item named `X`
  - `fbs` as a part of a namespace, because the generated FlatBuffers tables are placed in it

## Entities and items

- **`entity`:** the top-level item, stored as one file together with all the items it owns. It can
  only be used through an `EntityRef`, never as the type of a field.
- **`item`:** a table of fields inside an entity. It can be the type of a field, and the value of
  an `ItemTable` or `IndexedVector`.
- **Fields:** the order of the fields is their order in the generated `.fbs` file, so new fields
  are always added at the end (see Schema evolution).
- **No other declarations:** there are no structs, unions or enums, and no user attributes. All
  data is built from the pds building blocks. User structs may be added later; see Later in the
  [design](../index.md).

## Field types

| Field type | Syntax | Example |
|------------|--------|---------|
| One element (the `None` container) | the element type | `vertex_count: U32;` |
| Element in a container | `Container<Element>` | `normals: Vector<FVec3>;` |
| Built-in item type | its name and parameters | `custom: ItemTable<String, Varying>;` |
| Item | the item name | `settings: MeshSettings;` |

- **Element types:** the 54 element types, by their standard names. See
  [Value types](../types/ValueTypes.md).
- **Container types:** `OptionalValue`, `Vector`, `OptionalVector`, `IdxVector` and
  `OptionalIdxVector`. The `None` container has no name: a field of only an element type holds
  exactly one value.
- **`EntityRef`:** always names the type of its target entity, for example
  `EntityRef<materials.Material>`. The target type is checked when the target is read.
- **Built-in item types:**

  | Syntax | Parameters |
  |--------|------------|
  | `ItemTable<Key, Value>` | `Value` is an item or a built-in item type, never a value type. See [ItemTable](../types/ItemTable.md). |
  | `DirectedGraph<Key>` | See [DirectedGraph](../types/DirectedGraph.md). |
  | `BidirectionalMap<Key, Value>` | Both are key types. See [BidirectionalMap](../types/BidirectionalMap.md). |
  | `IndexedVector<Value>` | An element type or an item. See [IndexedVector](../types/IndexedVector.md). |
  | `Varying` | None. See [Varying](../types/Varying.md). |
  | `OpaqueBinaryBlob` | None. See [OpaqueBinaryBlob](../types/OpaqueBinaryBlob.md). |

- **Key types:** `ItemRef`, the integer types `I8` to `U64`, `String` and `Uuid`.

## Presence of fields

Whether a field must hold a value follows from its type:

| Field type | Rule |
|------------|------|
| One scalar: `Bool`, an integer, `Float` or `Double` | Always has a value. A value equal to the default is not stored. |
| One element of any other type | Must be set. Validation rejects an entity where it is missing. |
| `OptionalValue`, `OptionalVector`, `OptionalIdxVector` | May hold nothing, which is different from an empty list. |
| `Vector`, `IdxVector` | Always has a list, which may be empty. An empty list is not stored. |
| `ItemTable`, `DirectedGraph`, `BidirectionalMap`, `IndexedVector` | Always exists, and may be empty, like a `Vector`. With the `optional` attribute it may hold nothing, which is different from empty. |
| An item, `Varying`, `OpaqueBinaryBlob` | Must be set, unless the field has the `optional` attribute. |

## Default values

- Only a field of one scalar can have a default value, for example `scale: Float = 1.0;` or
  `is_visible: Bool = true;`.
- Without a default, the default is 0, or `false` for `Bool`.
- A value equal to the default is not stored, so the default can never change (see Schema
  evolution).

## Attributes

Attributes are written in brackets after the type, separated by commas:
`positions: IdxVector<FVec3> (size: vertex_count);`. Only the attributes below exist.

| Attribute | Fields it is allowed on | Meaning |
|-----------|-------------------------|---------|
| `deprecated` | Any field | The field is no longer used. It stays in the generated `.fbs` file, so the fields after it keep their place. Code for it is no longer generated. |
| `optional` | Items and built-in item types | The field may hold nothing (see Presence of fields). |
| `size: field` | Containers other than `OptionalValue` | The number of entries must equal the value of `field`, a field of one integer in the same entity or item. For indexed containers, the number of entries is the number of indices. |
| `in: field` | `ItemRef` in any container, and built-in item types with `ItemRef` keys | Every id, or every key, must be a key of `field`, an `ItemTable` field of the entity. For example, every node in a component table must exist in the node table. See [ItemRef](../types/ItemRef.md). |
| `acyclic`, `rooted`, `single_root` | `DirectedGraph` | The flags of the graph. See [DirectedGraph](../types/DirectedGraph.md). |
| `zero_keys`, `null_entities` | `ItemTable` | The flags of the table. See [ItemTable](../types/ItemTable.md). |

## Schema evolution

pds follows the FlatBuffers schema evolution rules. A new version of a `.pds` file must keep every
stored entity readable:

- **Add fields at the end** of an entity or item only.
- **Never remove a field:** mark it `deprecated` instead.
- **Never change the type of a field**, including its container type and its parameters.
- **Never change a default value:** stored entities that left the value out would change meaning.
- **Renaming** a field keeps stored data readable, because names are not stored. It breaks code
  and JSON output, so it should be avoided.
- **Stricter attributes**, such as adding `size`, `in` or `acyclic` to an existing field, can make
  stored entities fail validation.

`pdsc` checks the rules by comparing the newly generated `.fbs` files with the previous version,
using `flatc --conform`.

## Generated FlatBuffers schema

For each `.pds` file, `pdsc` writes one `.fbs` file with the same name:

| `.pds` | Generated `.fbs` |
|--------|------------------|
| `include "other.pds";` | `include "other.fbs";`, and an include of the pds types schema |
| `namespace geometry;` | `namespace geometry.fbs;` |
| `entity X` and `item X` | `table X` |
| A field | A field in the same place, in the form of its value type. See Storage of containers in [Value types](../types/ValueTypes.md). |
| `EntityRef<T>` | `pds.fbs.EntityRef`, a position in the header hash list. The target type is checked by the pds code. |
| A built-in item type | Its composite table, for example `ItemTable_String_TexCoordSet` |
| `deprecated` | `(deprecated)` |
| `///` doc comments | The same doc comments |

- **No `root_type`:** an `.fbs` file can only have one root type, but a `.pds` file can have many
  entities. Tools give the type of the payload instead, for example with `flatc --root-type`.
- **No file identifier:** the payload has none. The `PDSE` identifier is in the header of the
  entity file (see [Envelope](../types/Envelope.md)).
- **Composite tables** (to confirm): each is generated in the `fbs` namespace of the schema that
  uses it, once per library. Two libraries that use the same composite table then each have
  their own, so their generated code never defines the same type twice.

## Choices to confirm

These choices were made for this draft, where the design did not decide them yet:

- **Required by default:** a field of an item, `Varying` or `OpaqueBinaryBlob` must be set, and the
  `optional` attribute allows leaving it out. The collection-like built-in item types always exist
  and may be empty, like a `Vector`. This matches value types, where a plain element must be set
  and `OptionalValue` may hold nothing.
- **`Uuid` as a key type**, in addition to `ItemRef`, the integers and `String`.
- **The `in` attribute:** its name, and that it can only name an `ItemTable` field of the entity
  itself, not of a nested item.
- **Composite tables in the namespace of the schema that uses them**, as described above.
- **No enums:** an enum would be a user-defined element type, so it is left out like user structs.
  A plain integer can be used instead.
- **No explicit field ids:** FlatBuffers allows `(id: n)` to set the place of a field. pds uses the
  order of the fields only, so the place of a field is always visible in the file.
