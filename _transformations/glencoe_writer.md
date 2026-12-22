---
title: Glencoe Writer
layout: default
parent: Transformations
grand_parent: Flamapy as framework
permalink: /framework/transformations/glencoe_writer
nav_order: 1
metamodel: flamapy_fm
type: model_to_text
---

# Glencoe Writer

Glencoe is an easy to use web application which enables you to visualize, analyze and configure multivariant product lines. It is backed by well-known and industry approved concepts as well as state-of-the-art approaches based on current research.

{% include flamapy.html %} relies on file extensions to identify which transformation is required. If you are not an expert we recommend to specify the correct extension for this file type. **The file extension for this file is .gfm.json**

Glencoe has one decomposition per feature: a feature with several groups, or with a group and other
children, is rejected. `GlencoeWriter(path, model, apply_refactorings=True)` refactors a copy of the
model first, adding abstract features that keep the configurations of the original features.

Arithmetic, aggregate and string constraints cannot be written in this format: by default the
writer raises a `FlamaException` for a model that has them, and with `boolean_only=True` it writes the
Boolean part of the model and warns about the constraints left out. The UVL writer keeps every constraint.

---
## Code Examples
```python
from flamapy.core.discover import DiscoverMetamodels
# Initiallize the dicover metamodel
dm = DiscoverMetamodels()
# Get the fm metamodel representation using the transformation 
# required to get to the fm metamodel
# the transformation is identified by file extension 
feature_model = dm.use_transformation_t2m("path/to/feature/model",'fm') 
# write to file
dm.use_transformation_m2t(feature_model,'path/to/feature/model.gfm.json')
```