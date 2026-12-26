# Envelope

> Status: planned. The header schema is not decided yet.

The common layout of every stored entity file.

## Purpose

- Gives every entity file the same layout, whatever the entity type is.
- Holds everything pds needs without reading the entity itself.

## File layout

An entity file holds two FlatBuffers one after the other. The payload is not nested inside the
header, so it does not need to be copied into a second buffer when it is written.

```
[ header: size-prefixed FlatBuffer ][ zero padding ][ payload: FlatBuffer, to the end of the file ]
```

- **File identifier:** bytes 8 to 11 of every entity file are `PDSE`, the FlatBuffers file
  identifier of the header. They follow the 4-byte size prefix and the 4-byte root offset. Tools
  can detect a pds entity file by reading the first 12 bytes.
- **Header:** a size-prefixed FlatBuffer, so its length is known without extra fields.
- **Padding:** zero bytes, up to the next multiple of 32 bytes. 32 is the largest alignment that
  FlatBuffers uses.
- **Payload offset:** the header length rounded up to a multiple of 32.
- **Payload size:** the file size minus the payload offset.
- **Alignment:** FlatBuffers pads every finished buffer to its own alignment, and a memory mapped
  file starts on a page boundary. A payload that starts at a multiple of 32 is therefore correctly
  aligned when it is read in place.

## Contents

- **Header:**
  - the pds format version of the file (see Format version)
  - the type name of the entity, for example `game.Player`
  - the hashes of all entities it references, each once
  - the item id counter of the entity (see [ItemRef](ItemRef.md))
- **Payload:** the entity itself, read in place from the memory mapped file.

## Format version

- **Purpose:** detects files written with a pds storage format that this build cannot read. The
  file identifier only tells that a file is a pds entity file; the version tells which format.
- **Stored as:** `format_version: uint` in the header. The header is read first, so the version is
  known before any other part of the file is read. The current version is 1.
- **What it covers:** pds-defined parts of the file that cannot change by the FlatBuffers schema
  evolution rules:
  - the file layout: header, padding and payload alignment
  - the pds struct layouts, including their size and alignment (`force_align`)
  - the member order of the `VaryingElements` union
  - the rules for storing each value in one fixed form
- **What it does not cover:**
  - changes to the user's entity schemas: these follow the FlatBuffers evolution rules
  - new fields in pds tables: these also follow the FlatBuffers evolution rules
- **Writing:** pds always writes the current version.
- **Reading:**
  - pds reads only the versions it knows, and rejects every other version with an error
  - a missing version reads as 0, the default, and is rejected
- **Hashes:** the version is part of the hashed bytes, so the same data written with two versions
  gets two different hashes.

## Reading

- **Graph walks read headers only.** This is a requirement, for graph walks and for the collect
  step that removes unreferenced entities:
  - The header lists every referenced entity, so the payload is never needed.
  - The header is first in the file, and its size prefix tells how many bytes to read.
  - The header schema belongs to pds, so no generated code of the entity types is needed.
- Checking a file means checking the header, the payload offset, and the payload, each with the
  FlatBuffers verifier.

## Hash

- The hash of an entity is the hash of the whole file: header, padding and payload.
- Hashes are stored in the [multihash](https://github.com/multiformats/multihash) format.

## Drawbacks

- The file as a whole is not one FlatBuffer, so generic FlatBuffers tools, such as `flatc`
  converting to JSON, must read the header and the payload separately. A planned `pds dump`
  command would do this split (see Later in the [design](../index.md)).
