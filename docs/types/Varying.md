# Varying

> Status: planned. The storage below is decided; the exact schema is written when pds is built.

A value whose type is chosen at run time.

## Purpose

- For data whose type is not known when the schema is written, for example:
  - user defined attributes, such as the custom layers of a mesh
  - "blind" data, which a program keeps and passes on without knowing what it means
- Same as `Varying` in persistent-ds.
- Varying is not the main path of pds. Most data has a type that is known in the schema.

## Types

A Varying holds one of the 324 [value types](ValueTypes.md): any element type in any container
type, for example a single `Float`, a `Vector` of `FVec3`, or an `OptionalValue` of `String`.

The type is stored with the data, so a reader can always find out what a Varying holds, even when
its schema does not say:

| Part of the type | Stored as | Example |
|------------------|-----------|---------|
| Element type | Which member of a FlatBuffers union is set | `Elements_FVec3`, the element type `FVec3` (0x61) |
| Container type | The container type id | `Vector` (0x10) |

## Operations

- Set the type, from the two ids or from a C++ type, and fill in the value.
- Check whether a type is set, and which type it is.
- Check whether it holds a given type.
- Read the value as its type.
- Compare two Varyings: equal if they have the same type and the same value.

## Rules

- A Varying must have a type when its entity is written. A field that may have no Varying is left
  out of its item, as any optional field.
- In an editable entity, changing the type of a Varying removes its old value.

## Storage

A Varying is stored with FlatBuffers only, so it gets the same zero-copy reading, generated
accessors and verifier in every language as the rest of the entity.

- **One table per element type:** the shared table `Elements_<element type>`, for example
  `Elements_FVec3`, that indexed containers in item fields also use (see Storage of containers in
  [Value types](ValueTypes.md)). pds defines one for each of the 54 element types. Each has two
  fields:
  - `values`: a vector of the element type
  - `index`: a vector of `uint`, only used by the indexed containers
- **A union of the 54 tables:** the union member that is set is the element type. A union can hold
  up to 255 types, so all element types fit. The order of the union members must never change; new
  element types are added at the end. pds maps each union member to its element type id.
- **The container type id:** stored next to the union, as a `ubyte`.
- **Elements:** stored in the same way as in any other pds field:
  - `Bool`, the integers, `Float` and `Double` as FlatBuffers scalars
  - vectors, matrices, quaternions, `Uuid` and `ItemRef` as FlatBuffers structs that pds defines
  - `String` as a FlatBuffers string, and `Hash` as a multihash table
  - `EntityRef` as a position in the header hash list, so the header lists every entity that a
    Varying references, and graph walks find them
- **Containers:**

  | Container | `values` | `index` |
  |-----------|----------|---------|
  | `None` | Exactly one element | Not stored |
  | `OptionalValue` | One element, or not stored for nothing | Not stored |
  | `Vector` | The elements, or not stored for an empty list | Not stored |
  | `OptionalVector` | The elements, or not stored for nothing | Not stored |
  | `IdxVector` | The values | The indices into the values |
  | `OptionalIdxVector` | The values, or not stored for nothing | The indices, or not stored for nothing |

  These are the same forms as in item fields (see Storage of containers in
  [Value types](ValueTypes.md)). In an optional container, a field that is not stored means
  nothing, and an empty vector means an empty list.

## Support that pds adds

FlatBuffers generates the tables, the union and their accessors in every language. The pds runtime
of each language adds:

- **Typed access:** functions such as `IsA` and `AsVector<FVec4>`, which check the union member and
  the container type id, and return the values.
- **Zero-copy views of struct vectors:** where the generated code only reads a vector of structs one
  element at a time, pds returns a typed view of the whole vector, in place. In Python this is a
  NumPy view, made with `numpy.frombuffer` on the buffer. The main path of pds uses the same helper
  for every field that is a vector of element structs. In C#, these views are spans, which need
  the FlatBuffers C# runtime built with `ENABLE_SPAN_T`.
- **Container rules and validation** (see below).

## Validation

The FlatBuffers verifier checks every offset, vector, string and union in a Varying. The pds check
step also makes sure that:

- a union member is set, and the container type id is known
- the number of values matches the container type, for example exactly one for `None`
- `index` is only stored for the indexed containers, and every index points to a value
- every `Bool` is 0 or 1, and every `String` is valid UTF-8
- every `EntityRef` points into the header hash list
