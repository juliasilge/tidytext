# sep must be a single string

    Code
      reorder_func("a___b", sep = c("_", "__"))
    Condition
      Error in `reorder_func()`:
      ! `sep` must be a single string, not a character vector.

---

    Code
      reorder_func("a___b", sep = NULL)
    Condition
      Error in `reorder_func()`:
      ! `sep` must be a single string, not NULL.

---

    Code
      reorder_func("a___b", sep = NA_character_)
    Condition
      Error in `reorder_func()`:
      ! `sep` must be a single string, not a character `NA`.

---

    Code
      reorder_within("a", 1, "g1", sep = c("_", "__"))
    Condition
      Error in `reorder_within()`:
      ! `sep` must be a single string, not a character vector.

