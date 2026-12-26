# ItemRef

> Status: planned. How it is implemented is not decided yet.

An element type: an opaque value that identifies an item within its entity.

## Purpose

- Items refer to each other with an `ItemRef`, for example as keys in an
  [`ItemTable`](ItemTable.md) or as nodes in a [`DirectedGraph`](DirectedGraph.md).
- An `ItemRef` is only valid inside the entity that created it.
- In C++ it is `pds::item_ref`.
- persistent-ds also had `item_ref`, but as a 128-bit UUID. In pds it is its own element type, and
  [`Uuid`](ValueTypes.md) is a separate element type for storing real UUIDs.

## Rules

- An `ItemRef` can be copied, compared, sorted and used as a map key.
- An `ItemRef` cannot be created from an integer. Only the entity creates new ids, and only pds
  rebuilds ids from stored data.
- The id "no item" exists, and is the default value.
- In languages without this kind of access control, such as Python, creating an id by hand is only
  discouraged.

## Creating ids

- The entity keeps an item id counter, which only increases. Each new id comes from the next
  counter value, so an id is never given out twice, not even after its item is removed.
- The entity stores its counter when it is written. When a written entity is copied into its edit
  class, the counter is copied too, so new ids continue from it.
- Ids are 64 bits.

## Validation

All item references of an entity must come from its own counter. An entity is checked before it is
packed, and when a stored entity is validated. The checks run at run time, so they work the same in
every language, including Python, which cannot stop users from creating ids by hand.

- **Range check:** the scramble can be undone, so pds turns every `ItemRef` in the entity back into
  its counter value. The value must be between 1 and the entity's counter. 0 is "no item", and is
  only allowed where the field allows it.
  - **Catches:** made-up ids, which give a huge counter value, and ids from an entity whose counter
    has gone further.
  - **Misses:** an id from another entity whose counter value is also in range. Ids are only unique
    within one entity, so two entities give out the same ids in the same order.
- **Reference check:** every `ItemRef` that refers to an item must be the key of an item that
  exists in the entity. The schema names the table that a field refers to, for example
  `parent: ItemRef (in: nodes);`. The attribute name is not decided yet.
  - **Catches:** most ids from other entities, and ids of removed items.
  - **Misses:** an id from another entity that matches an existing key in this entity.
- **Stored entities:** files written with plain FlatBuffers tools, or by other languages, do not go
  through the pds API. Validating a stored entity runs the same checks, and also checks that the
  stored counter is at least the counter value of every id in the entity.

| Language | Creating ids from integers blocked at compile time | Run-time checks |
|----------|-----------------------------------------------------|-----------------|
| C++ | Yes: private constructor, `friend` | Yes |
| C# | Yes: `internal` constructor | Yes |
| Rust | Yes: private field, module privacy | Yes |
| Python | No: `_value` is only a convention | Yes |

## Later: owner tags

A possible extension, for example as a debug option, that catches every id from another entity.
It is meant to find user errors. After packing, the stored ids are trusted as they are.

- **Only in edit classes:** each edit entity gets a unique tag at run time. When a locked entity is
  copied into an edit, every `ItemRef` in the copy gets the tag of the new edit. Every `ItemRef`
  that the edit creates later gets it too.
- **Thrown away when packed:** the tags only exist until the entity is packed. The stored bytes
  do not change, so files and hashes are the same with and without the option.
- **Check:** every `ItemRef` in the edit entity must carry its tag. Any id added after the copy is
  checked: an id from another entity has another tag or none, and is rejected even if its value is
  in range.
- **When:** the tag of an id never changes, so the check can run as soon as an id is assigned, for
  example in a setter or when a key is inserted into an `ItemTable`. The error then points to the
  code that made the mistake. Validation checks all ids again before packing, because ids written
  through a mutable reference to a container, such as `std::vector<item_ref> &`, are not seen when
  they are assigned. The reference check stays at validation only, because an item can be added or
  removed after its id is assigned.
- **Ids from the locked entity:** an id read from the locked entity that the edit was copied from
  has no tag, so it is rejected too. This is intended: the edit is a separate object, and may
  already differ from the original, for example when the item has been removed from the edit. Code
  always takes ids from the edit itself.
- **To solve:**
  - The read-only `ItemRef` must keep the stored layout, so that vectors of ids can be read in
    place. The tag is therefore only in the edit form, which then differs from the read-only form.
  - To check on assignment, every edit item must know the tag of its entity, for example through
    the table that owns it.

## Order

- An id is not the counter value itself, but the counter value scrambled by a fixed bijection. A
  bijection gives every counter value a different id, so ids never collide.
- Ids therefore sort in a fixed but pseudo-random order, so code cannot depend on the order items
  were created in.
- The scramble is the same in all entities and all languages, and must never change, because
  stored ids depend on it.
