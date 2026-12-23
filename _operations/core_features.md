---
title: Core Features
layout: default
parent: Operations
grand_parent: Flamapy as framework
permalink: /framework/operations/core_features
nav_order: 1

flamapy_sat: true
flamapy_bdd: true
flamapy_fm: true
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

# Core Features

{% include z3_typed_backbone_issue.md %}

**Description**: 
Identifies features that are present in all valid configurations of the feature model. These are mandatory features that cannot be excluded.

**Application**: 
Helps in defining the essential components of all configurations in the product line.

**Example**: 
In a mobile phone feature model, features like 'Call Functionality' might be core features as they are necessary in all phones.


---
## Code Examples

### Command line usage
```bash
flamapy core_features "path/to/feature/model"
```

### Python easy to use facade usage
```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel
# Load the feature model
fm = FLAMAFeatureModel("path/to/feature/model")
# Pass backend="sat" | "bdd" | "z3" to choose the analysis plugin (use "sat" to force pysat in WASM environments)
result = fm.core_features() 
print(result)
```

### Python flamapy framework usage
```python
from flamapy.core.discover import DiscoverMetamodels
# Initiallize the dicover metamodel
dm = DiscoverMetamodels()
# Call the operation. Transformations will be automatically executed
# Use BDDCoreFeatures, Z3CoreFeatures or SDDCoreFeatures to rely on other solvers;
# FMCoreFeatures is a structural estimate that ignores cross-tree constraints
result = dm.use_operation_from_file("PySATCoreFeatures","path/to/feature/model")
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
operation = dm.get_operation(sat_model,'PySATCoreFeatures')
# Execute the operation
operation.execute(sat_model)
# Get and print the result
result = operation.get_result()
print(result)
```

---

<!-- BEGIN GENERATED: operation reference (bin/generate_operation_docs.py) -->

**Facade signature**: `core_features(self, backend: Optional[str] = None, *, allow_approximate: Optional[bool] = None)`

**Default backend**: sat (selectable via `backend=`)

**Implemented by**:

| plugin | exact | scale limit |
|--------|-------|-------------|
| z3_metamodel | yes | — |
| sdd_metamodel | yes | 2000 |
| pysat_metamodel | yes | — |
| fm_metamodel | approximate | — |
| bdd_metamodel | yes | 1000 |

<!-- END GENERATED -->
