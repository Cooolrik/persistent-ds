# Value types: elements and containers

> Status: planned. The lists below are what pds must implement. How elements and containers are
> stored with FlatBuffers is decided; see Storage of elements and Storage of containers.

All data in pds is built from a fixed set of building blocks that pds defines. Users do not define
their own data containers; they combine the pds building blocks into their items and entities.

| Level | What it is | Defined by |
|-------|------------|------------|
| Element type | A single value: a number, a vector, a matrix, an id, a hash or a string | pds |
| Container type | How many elements a field holds: one, an optional one, a vector, an indexed vector | pds |
| Value type | An element type in a container type, for example a `Vector` of `FVec3` | pds |
| Built-in item type | A ready-made item: `ItemTable`, `DirectedGraph`, `BidirectionalMap`, `IndexedVector`, `Varying`, `OpaqueBinaryBlob` | pds |
| Item | A table of named fields, each a value type, a built-in item type or another item | User |
| Entity | The top-level item, with all the items it owns, stored as one file | User |

The lists come from [persistent-ds](https://github.com/Cooolrik/persistent-ds-old): `element_types.h`,
`container_types.h` and the type lists in `CodeGen/CodeGeneratorHelpers.py`, with the names of the
`mfm3` branch and the changes listed at the end.

## Naming

- **Standard names:** every element type and container type has a standard name in PascalCase,
  for example `Float`, `FVec3`, `ItemRef` and `OptionalValue`. The standard names are shared by all
  languages, and are used in schemas and in the names of composite tables.
- **C++ names:** lower case snake_case, like the types of the C++ standard library, for example
  `float`, `fvec3`, `item_ref` and `optional_value`, in the namespace `pds`. `Bool`, `Float` and
  `Double` are the built-in `bool`, `float` and `double`, and `String` is `std::string`.
- **Other languages:** may use the standard names, or their own style.
- **Classes**, such as the built-in item types `DirectedGraph` and `ItemTable`, are PascalCase in
  every language.
- **Composite tables:** the name of a template and its parameters, in standard names, joined by
  `_`, for example `DirectedGraph_ItemRef`. Standard names never contain `_`.

## Element types

There are 54 element types, in 21 base types. Each element type is one or more values of one
component type. The id is the base type number times 16, plus the number of the element type
within its base type, starting at 1. The ids are part of the file format, through
[`Varying`](Varying.md), so they must never change.

| Id | Standard name | C++ | Base type | Component | Values |
|----|---------------|-----|-----------|-----------|--------|
| 0x11 | `Bool` | `bool` | Bool | bool | 1 |
| 0x21 | `I8` | `i8` | Int | signed integer | 1 |
| 0x22 | `I16` | `i16` | Int | signed integer | 1 |
| 0x23 | `I32` | `i32` | Int | signed integer | 1 |
| 0x24 | `I64` | `i64` | Int | signed integer | 1 |
| 0x31 | `U8` | `u8` | UInt | unsigned integer | 1 |
| 0x32 | `U16` | `u16` | UInt | unsigned integer | 1 |
| 0x33 | `U32` | `u32` | UInt | unsigned integer | 1 |
| 0x34 | `U64` | `u64` | UInt | unsigned integer | 1 |
| 0x41 | `Float` | `float` | Float | floating point | 1 |
| 0x42 | `Double` | `double` | Float | floating point | 1 |
| 0x51 | `FVec2` | `fvec2` | Vec2 | floating point | 2 |
| 0x52 | `DVec2` | `dvec2` | Vec2 | floating point | 2 |
| 0x61 | `FVec3` | `fvec3` | Vec3 | floating point | 3 |
| 0x62 | `DVec3` | `dvec3` | Vec3 | floating point | 3 |
| 0x71 | `FVec4` | `fvec4` | Vec4 | floating point | 4 |
| 0x72 | `DVec4` | `dvec4` | Vec4 | floating point | 4 |
| 0x81 | `I8Vec2` | `i8vec2` | IVec2 | signed integer | 2 |
| 0x82 | `I16Vec2` | `i16vec2` | IVec2 | signed integer | 2 |
| 0x83 | `I32Vec2` | `i32vec2` | IVec2 | signed integer | 2 |
| 0x84 | `I64Vec2` | `i64vec2` | IVec2 | signed integer | 2 |
| 0x91 | `I8Vec3` | `i8vec3` | IVec3 | signed integer | 3 |
| 0x92 | `I16Vec3` | `i16vec3` | IVec3 | signed integer | 3 |
| 0x93 | `I32Vec3` | `i32vec3` | IVec3 | signed integer | 3 |
| 0x94 | `I64Vec3` | `i64vec3` | IVec3 | signed integer | 3 |
| 0xa1 | `I8Vec4` | `i8vec4` | IVec4 | signed integer | 4 |
| 0xa2 | `I16Vec4` | `i16vec4` | IVec4 | signed integer | 4 |
| 0xa3 | `I32Vec4` | `i32vec4` | IVec4 | signed integer | 4 |
| 0xa4 | `I64Vec4` | `i64vec4` | IVec4 | signed integer | 4 |
| 0xb1 | `U8Vec2` | `u8vec2` | UVec2 | unsigned integer | 2 |
| 0xb2 | `U16Vec2` | `u16vec2` | UVec2 | unsigned integer | 2 |
| 0xb3 | `U32Vec2` | `u32vec2` | UVec2 | unsigned integer | 2 |
| 0xb4 | `U64Vec2` | `u64vec2` | UVec2 | unsigned integer | 2 |
| 0xc1 | `U8Vec3` | `u8vec3` | UVec3 | unsigned integer | 3 |
| 0xc2 | `U16Vec3` | `u16vec3` | UVec3 | unsigned integer | 3 |
| 0xc3 | `U32Vec3` | `u32vec3` | UVec3 | unsigned integer | 3 |
| 0xc4 | `U64Vec3` | `u64vec3` | UVec3 | unsigned integer | 3 |
| 0xd1 | `U8Vec4` | `u8vec4` | UVec4 | unsigned integer | 4 |
| 0xd2 | `U16Vec4` | `u16vec4` | UVec4 | unsigned integer | 4 |
| 0xd3 | `U32Vec4` | `u32vec4` | UVec4 | unsigned integer | 4 |
| 0xd4 | `U64Vec4` | `u64vec4` | UVec4 | unsigned integer | 4 |
| 0xe1 | `FMat2` | `fmat2` | Mat2 | floating point | 4 (2x2) |
| 0xe2 | `DMat2` | `dmat2` | Mat2 | floating point | 4 (2x2) |
| 0xf1 | `FMat3` | `fmat3` | Mat3 | floating point | 9 (3x3) |
| 0xf2 | `DMat3` | `dmat3` | Mat3 | floating point | 9 (3x3) |
| 0x101 | `FMat4` | `fmat4` | Mat4 | floating point | 16 (4x4) |
| 0x102 | `DMat4` | `dmat4` | Mat4 | floating point | 16 (4x4) |
| 0x111 | `FQuat` | `fquat` | Quat | floating point | 4 |
| 0x112 | `DQuat` | `dquat` | Quat | floating point | 4 |
| 0x121 | `Uuid` | `uuid` | Uuid | 128-bit UUID | 1 |
| 0x131 | `Hash` | `hash` | Hash | multihash | 1 |
| 0x132 | `EntityRef` | `entity_ref` | Hash | multihash | 1 |
| 0x141 | `String` | `string` | String | UTF-8 text | 1 |
| 0x151 | `ItemRef` | `item_ref` | ItemRef | 64-bit item id | 1 |

- **`Uuid`:** a real UUID, for users who need to store one. It is not used to refer to items.
- **`ItemRef`:** refers to an item in the same entity. See [ItemRef](ItemRef.md).
- **`Hash`:** a [multihash](https://github.com/multiformats/multihash), so its length depends on
  its algorithm. There is no fixed-size hash type.
- **`EntityRef`:** a multihash that refers to another entity. See [EntityRef](EntityRef.md).
- **Short names in C++:** `uint` for `u32`, `vecN` for `fvecN`, `ivecN` for `i32vecN`, `uvecN` for
  `u32vecN`, and `matN` for `fmatN`.
- **Limits:** every element type has a zero value, a smallest value (`inf`) and a largest value
  (`sup`). Validation uses the zero value, for example for the `zero_keys` flag of `ItemTable`.
  `String` and `Hash` have no largest value.
- **Fixed size:** all element types except `String` and `Hash` have a fixed size. `EntityRef` is
  stored as a position in the header hash list, so it also has a fixed size.

## Container types

| Id | Standard name | C++ | Holds | Optional |
|----|---------------|-----|-------|----------|
| 0x00 | `None` | The element type itself | Exactly one element | No |
| 0x01 | `OptionalValue` | `optional_value<T>` | One element, or nothing | Yes |
| 0x10 | `Vector` | `vector<T>` | A list of elements | No |
| 0x11 | `OptionalVector` | `optional_vector<T>` | A list of elements, or nothing | Yes |
| 0x20 | `IdxVector` | `idx_vector<T>` | A list of values, and a list of indices into them | No |
| 0x21 | `OptionalIdxVector` | `optional_idx_vector<T>` | An indexed list, or nothing | Yes |

- The high digit of the id is the kind of container, and the low digit is 1 if it is optional.
- An optional container that holds nothing is different from one that holds an empty list.
- `IdxVector` of elements and the built-in item type [`IndexedVector`](IndexedVector.md) of items
  share one implementation.

## Value types

A value type is an element type in a container type, for example a `Vector` of `FVec3`, or an
`OptionalValue` of `String`. In C++ these are `vector<fvec3>` and `optional_value<string>`.

Every element type can be in every container type, so there are 54 x 6 = 324 value types. Every
field of a user item is a value type, a built-in item type, or another user item.

## Varying

[`Varying`](Varying.md) holds any one of the 324 value types, chosen at run time. It stores its
element type as a member of a FlatBuffers union, with one table per element type, and its
container type id next to it, so code can find out what it holds when it reads it.

## Storage of elements

Every element type is stored in the same way in every field, including in a `Varying`:

| Element types | Stored as |
|---------------|-----------|
| `Bool`, `I8` to `I64`, `U8` to `U64`, `Float`, `Double` | FlatBuffers scalars |
| Vectors, matrices, quaternions, `Uuid`, `ItemRef` | FlatBuffers structs, defined once by pds |
| `String` | A FlatBuffers string |
| `Hash` | A table with the multihash bytes |
| `EntityRef` | A struct with a position in the header hash list |

- **Vectors of scalars:** the code that `flatc` generates reads them in place, for example as a
  NumPy view in Python.
- **Vectors of structs:** the generated code only reads them one element at a time in some
  languages. The pds runtime of each language adds a typed view of the whole vector, read in place;
  in Python a NumPy view made with `numpy.frombuffer` on the buffer.

## Storage of containers

A field of an item is stored as one native FlatBuffers field, except for the indexed containers,
which are stored in a small composite table:

| Container | Item field, for example | When the field is left out |
|-----------|-------------------------|----------------------------|
| `None` | A plain field: `x: float;`, `pos: FVec3;`, a string, or a `Hash` table | A scalar reads as its default value. Any other type must be stored; validation checks it. |
| `OptionalValue` | A scalar is an optional scalar: `x: float = null;`. Any other type is a plain field. | Nothing |
| `Vector` | A vector: `points: [FVec3];` | An empty list |
| `OptionalVector` | A vector: `points: [FVec3];` | Nothing. An empty list is stored as an empty vector. |
| `IdxVector` | A composite table: `coords: Elements_FVec3;`, with the fields `values: [FVec3]` and `index: [uint]` | An empty list |
| `OptionalIdxVector` | The same composite table | Nothing. An empty list is stored as a table with empty vectors. |

- **One form for each value:** equal data must give equal bytes, so the same hash. pds therefore
  always writes each value in one fixed form:
  - a scalar that holds its default value is left out, as FlatBuffers does by default
  - an empty `Vector` or `IdxVector` is left out
  - an empty `OptionalVector` or `OptionalIdxVector` is stored, because leaving it out means nothing
- **Optional scalars** (`= null`) are supported by FlatBuffers in C++, C#, Python and Rust.
- **The shared `Elements` table:** `Elements_<element type>`, for example `Elements_FVec3`, holds
  `values` and `index`. The same table is used for indexed containers in item fields and for the
  data of a [`Varying`](Varying.md), so both share one reader. pds defines one for each of the 54
  element types. See Composite tables in the [design](../index.md).
- **Reading:** vectors of scalars are read in place by the generated code, and vectors of structs by
  the pds helper (see Storage of elements). Vector data is aligned to its element type, which is
  enough to cast it in place.
- **SIMD alignment:** if 16-byte alignment is needed, for example for vectors of `FVec4` or `FMat4`,
  the pds struct definitions can have `force_align: 16`. On structs this works in every language.
  The alignment is part of the stored bytes, so changing it needs a new format version (see
  [Envelope](Envelope.md)).
- **Validation:** the FlatBuffers verifier checks every field. pds also checks that a `None` field
  that is not a scalar is stored, and that every index of an indexed container points to a value.

## Changes from persistent-ds

| Change | persistent-ds | pds |
|--------|---------------|-----|
| Names | C++ names only, such as `f32` and `f64vec3` | Standard PascalCase names, such as `Float` and `DVec3`, and the C++ names of the `mfm3` branch, such as `float` and `dvec3` |
| `ItemRef` | A variant of `uuid`: a 128-bit UUID (0x122) | Its own base type: a 64-bit scrambled counter, local to its entity (0x151) |
| `Uuid` | Also used for `item_ref` | Only for real UUIDs |
| `Hash` | A fixed 256-bit hash | A multihash, whose length depends on its algorithm |
| `EntityRef` | A fixed 256-bit hash | A multihash, stored once in the header; the payload stores its position |

## Open questions

- The order of matrix components in memory: by row or by column.
- Whether containers may also hold user items, for example a `Vector` of a user table. FlatBuffers
  supports vectors of tables, but persistent-ds held items in the built-in item types, such as
  `ItemTable` and `IndexedVector`.
