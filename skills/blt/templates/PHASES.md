# BLT Phases
<!-- Managed by BLTI. Do not edit manually after /blt:start completes. -->
<!--
  COLUMN ORDER IS FIXED. Hooks parse this with awk -F'|':
    $2 = id       (zero-padded, e.g. 01)
    $3 = name
    $4 = status   (pending | active | built | complete | skipped)
    $5 = medium
    $6 = est_hours
  Do not add, remove, or reorder columns.
-->

| id | name | status | medium | est_hours |
|----|------|--------|--------|-----------|
| 01 | Graph fundamentals | complete | implement-scratch | 3 |
| 02 | Layer construction | active | implement-scratch | 4 |
| 03 | Search traversal | pending | implement-scratch | 4 |
| 04 | Performance behavior | pending | instrument-benchmark | 3 |
