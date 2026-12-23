---
title: Propositional logic Writer
layout: default
parent: Transformations
grand_parent: Flamapy as framework
permalink: /framework/transformations/pl_writer
nav_order: 1
metamodel: flamapy_fm
type: model_to_text
---

# Propositional logic Writer

Writes a feature model as propositional formulas, one per line, in the format that the Logic2BDD tool
reads. **The file extension for this file is .exp**

For example, a model `R` with a mandatory feature `M`, an optional feature `A` and the constraint `A => M` is:

```
R
R <-> M
A -> R
A -> M
```

Names have only letters, digits and `_`. The names that do not are changed, and `mapping_names` of the
writer tells the new name of each feature. Typed features are written as Boolean ones.

Arithmetic, aggregate and string constraints cannot be written in this format: by default the writer
raises a `FlamaException` for a model that has them, and with `boolean_only=True` it writes the Boolean part
of the model and warns about the constraints left out.

---
## Code Examples
```python
from flamapy.core.discover import DiscoverMetamodels
from flamapy.metamodels.fm_metamodel.transformations import PLWriter

dm = DiscoverMetamodels()
feature_model = dm.use_transformation_t2m("path/to/feature/model", "fm")
# The transformation is identified by the file extension
dm.use_transformation_m2t(feature_model, "path/to/output.exp")

# Or call the writer directly, to get the new names
writer = PLWriter("path/to/output.exp", feature_model)
writer.transform()
print(writer.mapping_names)
```
