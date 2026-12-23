---
title: Clafer Writer
layout: default
parent: Transformations
grand_parent: Flamapy as framework
permalink: /framework/transformations/clafer_writer
nav_order: 1
metamodel: flamapy_fm
type: model_to_text
---

# Clafer Writer

Writes a feature model in [Clafer](https://www.clafer.org), a modeling language for structure and
variability. **The file extension for this file is .txt**

- Clafer names have only letters, digits and `_`, and start with a letter. The names that do not are
  changed, and `mapping_names` of the writer tells the new name of each feature.
- A Clafer feature has a single group. A model with several groups under a feature, or a group next to other
  children, is rejected. With `apply_refactorings=True` the writer adds abstract features to a copy of the
  model to separate them, and the configurations of the original features are the same.

Arithmetic, aggregate and string constraints cannot be written in this format: by default the writer
raises a `FlamaException` for a model that has them, and with `boolean_only=True` it writes the Boolean part
of the model and warns about the constraints left out.

---
## Code Examples
```python
from flamapy.core.discover import DiscoverMetamodels
from flamapy.metamodels.fm_metamodel.transformations import ClaferWriter

dm = DiscoverMetamodels()
feature_model = dm.use_transformation_t2m("path/to/feature/model", "fm")
# The transformation is identified by the file extension
dm.use_transformation_m2t(feature_model, "path/to/output.txt")

# Or call the writer directly, to use its options and to get the new names
writer = ClaferWriter("path/to/output.txt", feature_model, apply_refactorings=True)
writer.transform()
print(writer.mapping_names)
```
