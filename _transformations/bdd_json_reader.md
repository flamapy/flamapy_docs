---
title: BDD JSON Reader
layout: default
parent: Transformations
grand_parent: Flamapy as framework
permalink: /framework/transformations/bdd_json_reader
nav_order: 6
metamodel: flamapy_bdd
type: text_to_model
---

# BDD JSON Reader

This transformation loads a BDD saved by the [BDD JSON Writer](bdd_json_writer) (the `dd` library's
JSON format) into an in-memory BDD model, ready for the BDD operations.
**The file extension for this file is .json**

---
## Code Examples

```python
from flamapy.metamodels.bdd_metamodel.transformations import JSONReader

# Load the BDD from a JSON file
bdd_model = JSONReader('path/to/bdd.json').transform()
```
