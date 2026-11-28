---
title: FM to diagnosis model
layout: default
parent: Transformations
grand_parent: Flamapy as framework
permalink: /framework/transformations/fm_to_diag_pysat
nav_order: 13
metamodel: flamapy_diagnosis
type: model_to_model
---

# FM to diagnosis model

This transformation converts a feature model into the diagnosis model used by the conflict,
diagnosis and explanation operations. It builds the same CNF as [FM to PySAT](fm_to_pysat), with the
same `cnf_method` argument (`auto` by default), and also keeps which clauses come from each
relation and constraint, so that the operations can report conflicts and diagnoses in terms of the
model. Arithmetic, aggregate and string constraints are left out with a `UserWarning`.

---
## Code Examples

```python
from flamapy.metamodels.fm_metamodel.transformations import UVLReader
from flamapy.metamodels.pysat_diagnosis_metamodel.transformations import FmToDiagPysat

# Load the feature model from a UVL file
feature_model = UVLReader('path/to/feature/model.uvl').transform()

# Transform the feature model into a diagnosis model
diagnosis_model = FmToDiagPysat(feature_model).transform()
```
