# OpaqueBinaryBlob

> Status: planned. How it is implemented is not decided yet.

Bytes stored exactly as given.

## Purpose

For data that does not fit the pds structure, for example:

- data in a file format that would lose information if converted, such as a JPEG file
- data in an undocumented format
- data that must only be passed on, or must be reproduced exactly

Same as `OpaqueBinaryBlob` in persistent-ds.

## Contents

- the bytes
- optionally, the original file name

## Open questions

- An entity is at most 2 GB, so a blob must be smaller than that. Larger data could be split into
  parts, or stored in another way.
