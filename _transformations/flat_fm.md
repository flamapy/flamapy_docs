---
title: Flat feature model
layout: default
parent: Transformations
grand_parent: Flamapy as framework
permalink: /framework/transformations/flat_fm
nav_order: 6
metamodel: flamapy_fm
type: model_to_model
---

# Flat feature model

A UVL model can import others. The UVL reader keeps each import as a reference, and `FlatFM` returns a new model
with the imported features and constraints in their place. The original model does not change.

For example, with `sauces.uvl` next to this model:

```
imports
    sauces as s
features
    Pizza
        mandatory
            Dough
        optional
            s.Sauce
constraints
    s.Spicy => Dough
```

the flat model has the features of `sauces.uvl` under `s.Sauce`, with names such as `s.Spicy`. With
`set_maintain_namespaces(False)` the names have no prefix (`Spicy`).

You only need it to work with the flat model yourself, for example to write it in one file.

---
## Code Examples
```python
from flamapy.core.discover import DiscoverMetamodels
from flamapy.metamodels.fm_metamodel.transformations import FlatFM

dm = DiscoverMetamodels()
feature_model = dm.use_transformation_t2m("path/to/feature/model.uvl", "fm")
flat_model = FlatFM(feature_model).transform()
dm.use_transformation_m2t(flat_model, "path/to/flat_model.uvl")
```
