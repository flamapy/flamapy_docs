---
title: FeatureIDE Writer
layout: default
parent: Transformations
grand_parent: Flamapy as framework
permalink: /framework/transformations/featureide_writer
nav_order: 1
metamodel: flamapy_fm
type: model_to_text
---

# FeatureIDE Writer

Writes a feature model in the XML format of [FeatureIDE](https://featureide.github.io), which the
[FeatureIDE reader](/framework/transformations/featureide_reader) reads.

**The file extension for this file is .fide**, the same as for the reader. FeatureIDE itself uses `.xml`, which in {% include flamapy.html %} is
the format of FaMa: to write a file with that name, call the writer directly.

FeatureIDE has no groups `[0..1]` nor other cardinalities, such as `[2..3]`, and a feature has a single group. A
model that needs them is rejected. With `apply_refactorings=True` the writer changes a copy of the model
to express them with abstract features and constraints, and the configurations of the original features are
the same.

Arithmetic, aggregate and string constraints cannot be written in this format: by default the writer
raises a `FlamaException` for a model that has them, and with `boolean_only=True` it writes the Boolean part
of the model and warns about the constraints left out.

---
## Code Examples
```python
from flamapy.core.discover import DiscoverMetamodels
from flamapy.metamodels.fm_metamodel.transformations import FeatureIDEWriter

dm = DiscoverMetamodels()
feature_model = dm.use_transformation_t2m("path/to/feature/model", "fm")
# The transformation is identified by the file extension
dm.use_transformation_m2t(feature_model, "path/to/output.fide")

# Or call the writer directly, to use its options or another file name
FeatureIDEWriter("path/to/output.xml", feature_model, apply_refactorings=True).transform()
```
