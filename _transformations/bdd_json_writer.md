---
title: BDD JSON Writer
layout: default
parent: Transformations
grand_parent: Flamapy as framework
permalink: /framework/transformations/bdd_json_writer
nav_order: 6
metamodel: flamapy_bdd
type: model_to_text
---

# BDD JSON Writer

This transformation saves an in-memory BDD to a JSON file with the `dd` library's JSON format. It
works with both `dd` engines (the pure-Python one and CUDD), so it is the portable way to store a
compiled BDD and load it back later with the [BDD JSON Reader](bdd_json_reader).
**The file extension for this file is .json**

---
## Code Examples

```python
from flamapy.metamodels.bdd_metamodel.transformations import JSONWriter

# Save the BDD to a JSON file
JSONWriter(path='path/to/save/bdd.json', source_model=bdd_model).transform()
```
