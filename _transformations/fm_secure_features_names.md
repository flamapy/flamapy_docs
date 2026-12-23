---
title: Secure feature names
layout: default
parent: Transformations
grand_parent: Flamapy as framework
permalink: /framework/transformations/fm_secure_features_names
nav_order: 6
metamodel: flamapy_fm
type: model_to_model
---

# Secure feature names

Some formats and tools do not accept spaces or symbols in names. `FMSecureFeaturesNames` returns a new model
whose names have only letters, digits and `_`, in the features and in the constraints. The original model does
not change.

- Each other character becomes `_`, and a name that starts with a digit gets a `_` before it.
- Names stay unique: `A B` and `A_B` do not get the same one.
- Names that solvers read as something else, such as `True`, change too.
- A model that repeats feature names raises a `FlamaException`.

The [Clafer](/framework/transformations/clafer_writer) and
[propositional logic](/framework/transformations/pl_writer) writers already use it.

---
## Code Examples
```python
from flamapy.core.discover import DiscoverMetamodels
from flamapy.metamodels.fm_metamodel.transformations import FMSecureFeaturesNames

dm = DiscoverMetamodels()
feature_model = dm.use_transformation_t2m("path/to/feature/model", "fm")
secure_names = FMSecureFeaturesNames(feature_model)
new_model = secure_names.transform()
print(secure_names.mapping_names)  # the original name of each feature, and the new one
```
