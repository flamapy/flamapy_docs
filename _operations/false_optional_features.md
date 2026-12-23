---
title: False Optional Features
layout: default
parent: Operations
grand_parent: Flamapy as framework
permalink: /framework/operations/false_optional_features
nav_order: 1

flamapy_sat: true
flamapy_bdd: true
flamapy_fm: false
flamapy_z3: true
flamapy_diagnosis: false
flamapy_sharpsat: false
flamapy_sdd: false
flamapy_dnnf: false
cmd: true
facade: true
python: true
rest: true
---

# False optional features
**Description**: 
Identifies features that are modeled as optional but, due to the constraints of the feature model, are selected in every valid configuration in which their parent is selected. These features are typically indicative of modeling errors.

**Application**: 
Helps in debugging feature models to ensure that the optional features behave as intended.

**Example**: 
An optional feature that a cross-tree constraint makes required whenever its parent is selected, for instance because a mandatory sibling requires it.


---
## Code Examples

### Command line usage
```bash
flamapy false_optional_features "path/to/feature/model"
```

### Python easy to use facade usage
```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel
# Load the feature model
fm = FLAMAFeatureModel("path/to/feature/model")
# Pass backend="sat" | "bdd" | "z3" to choose the analysis plugin (use "sat" to force pysat in WASM environments)
result = fm.false_optional_features().value 
print(result)
```

### Python flamapy framework usage
```python
from flamapy.core.discover import DiscoverMetamodels
# Initiallize the dicover metamodel
dm = DiscoverMetamodels()
# Call the operation. Transformations will be automatically executed
# Use BDDFalseOptionalFeatures or Z3FalseOptionalFeatures to rely on other solvers
result = dm.use_operation_from_file("PySATFalseOptionalFeatures","path/to/feature/model")
print(result)
```
### Python flamapy framework **ADVANCED** usage
```python
from flamapy.core.discover import DiscoverMetamodels
# Initiallize the dicover metamodel
dm = DiscoverMetamodels()
# Get the fm metamodel representation using the transformation 
# required to get to the fm metamodel
feature_model = dm.use_transformation_t2m("path/to/feature/model",'fm') 
# Manually call a M2M transformation to Pysat
sat_model = dm.use_transformation_m2m(feature_model,"pysat")
# Get the operation
operation = dm.get_operation(sat_model,'PySATFalseOptionalFeatures')
# Execute the operation
operation.execute(sat_model)
# Get and print the result
result = operation.get_result()
print(result)
```

---

<!-- BEGIN GENERATED: operation reference (bin/generate_operation_docs.py) -->

**Facade signature**: `false_optional_features(self, backend: Optional[str] = None, *, allow_partial_model: Optional[bool] = None, timeout: Optional[float] = None, memory_limit_mb: Optional[float] = None)`

**Backend**: chosen by the [query planner](/tool/choosing_backend), or named with `backend=`

**Implemented by**:

| plugin | exact | scale limit |
|--------|-------|-------------|
| z3 | yes | — |
| pysat | yes | — |
| bdd | yes | 1000 |

<!-- END GENERATED -->
