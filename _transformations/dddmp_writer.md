---
title: DDDMP Writer
layout: default
parent: Transformations
grand_parent: Flamapy as framework
permalink: /framework/transformations/dddmp_writer
nav_order: 5
metamodel: flamapy_bdd
type: model_to_text
---

# DDDMP Writer

This transformation serializes an in-memory BDD representation into a DDDMP file. This is useful for saving and sharing BDDs.

Writing DDDMP needs the CUDD engine of `dd` (`dd.cudd`). A plain `pip install flamapy-bdd` includes it on
Linux x86_64 with Python 3.11 to 3.13. On other systems it installs the pure-Python engine, which cannot
write DDDMP: the writer raises an error, and you can save the BDD with the
[BDD JSON Writer](bdd_json_writer) instead, or
[build `dd` with CUDD](https://github.com/flamapy/bdd_metamodel#readme). The `flamapy-cudd` package does
not add it: it builds BDDs faster, but does not replace the engine of `dd`.

---
## Code Examples

```python
from flamapy.metamodels.bdd_metamodel.transformations import DDDMPWriter

# Save the BDD to a DDDMP file
DDDMPWriter(path='path/to/save/bdd.dddmp', source_model=bdd_model).transform()
```
