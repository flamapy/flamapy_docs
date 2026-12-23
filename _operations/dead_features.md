---
title: Dead Features
layout: default
parent: Operations
grand_parent: Flamapy as framework
permalink: /framework/operations/dead_features
nav_order: 1

flamapy_sat: true
flamapy_bdd: true
flamapy_fm: false
flamapy_z3: true
flamapy_diagnosis: false
flamapy_sharpsat: false
flamapy_sdd: true
flamapy_dnnf: false
cmd: true
facade: true
python: true
rest: true
---

# Dead Features

**Description**: 
Identifies features that cannot be included in any valid product configuration due to constraints and dependencies in the model. These are typically indicative of errors in the feature model.

**Application**: 
Helps in debugging and ensuring the correctness of the feature model.

***Example***: 
A feature that is excluded by all other features or cannot be selected due to contradictory constraints.

---
## Code Examples

### Command line usage
```bash
flamapy dead_features "path/to/feature/model"
```

### Python easy to use facade usage
```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel
# Load the feature model
fm = FLAMAFeatureModel("path/to/feature/model")
# Pass backend="sat" | "bdd" | "z3" to choose the analysis plugin (use "sat" to force pysat in WASM environments)
result = fm.dead_features().value 
print(result)
```

### Python flamapy framework usage
```python
from flamapy.core.discover import DiscoverMetamodels
# Initiallize the dicover metamodel
dm = DiscoverMetamodels()
# Call the operation. Transformations will be automatically executed
# Use BDDDeadFeatures, Z3DeadFeatures or SDDDeadFeatures to rely on other solvers
result = dm.use_operation_from_file("PySATDeadFeatures","path/to/feature/model")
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
operation = dm.get_operation(sat_model,'PySATDeadFeatures')
# Execute the operation
operation.execute(sat_model)
# Get and print the result
result = operation.get_result()
print(result)
```

---

<!-- BEGIN GENERATED: operation reference (bin/generate_operation_docs.py) -->

**Facade signature**: `dead_features(self, backend: Optional[str] = None, *, allow_partial_model: Optional[bool] = None, timeout: Optional[float] = None, memory_limit_mb: Optional[float] = None)`

**Backend**: chosen by the [query planner](/tool/choosing_backend), or named with `backend=`

**Implemented by**:

| plugin | exact | scale limit |
|--------|-------|-------------|
| z3 | yes | — |
| sdd | yes | 2000 |
| pysat | yes | — |
| bdd | yes | 1000 |

<!-- END GENERATED -->
