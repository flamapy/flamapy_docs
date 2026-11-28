---
title: CNF to PySAT
layout: default
parent: Transformations
grand_parent: Flamapy as framework
permalink: /framework/transformations/cnf_to_pysat
nav_order: 9
metamodel: flamapy_sat
type: text_to_model
---

# CNF to PySAT

This transformation reads a feature model exported by FeatureIDE as a CNF formula (the `.txt` file of
FeatureIDE's CNF export) and converts it into a PySAT model representation. FeatureIDE writes the
formula in four notations (logical `∧ ∨ ¬`, textual `and or not`, Java `&& || !` and short `& | -`);
the reader accepts any of them, but only one per file, so keep one notation and remove the others.
For the standard DIMACS format, use the [DIMACS Reader](dimacs_reader).
**The file extension for this file is .txt**

---
## Code Examples

```python
from flamapy.metamodels.pysat_metamodel.transformations.cnf_to_pysat import CNFReader

# Load the FeatureIDE CNF export and convert it into a PySAT model
pysat_model = CNFReader('path/to/model.txt').transform()

print(pysat_model)
```
