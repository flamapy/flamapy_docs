---
title: Estimated number of configurations
layout: default
parent: Operations
grand_parent: Flamapy as framework
permalink: /framework/operations/estimated_number_of_configurations

flamapy_sat: false
flamapy_bdd: false
flamapy_fm: true
flamapy_z3: false
flamapy_diagnosis: false
flamapy_sharpsat: false
flamapy_sdd: false
flamapy_dnnf: false
cmd: true
facade: true
python: true
rest: true
---

# Estimated number of configurations
**Description**: 
Provides an estimate of the total number of configurations of a feature model from its tree structure only: cross-tree constraints are ignored, so the result is an upper bound on the exact number of configurations.

**Application**: 
Useful for assessing the variability and potential complexity of the product line.

**Example**: 
A feature model with numerous optional and alternative features will have a high estimated number of configurations.


---
## Code Examples

### Command line usage
```bash
flamapy estimated_number_of_configurations "path/to/feature/model"
```

### Python easy to use facade usage
```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel
# Load the feature model
fm = FLAMAFeatureModel("path/to/feature/model")
operation = fm.estimated_number_of_configurations().value
print(operation)
```

### Python flamapy framework usage
```python
from flamapy.core.discover import DiscoverMetamodels
# Initialize the discover metamodel
dm = DiscoverMetamodels()
# Call the operation. Transformations will be automatically executed
result = dm.use_operation_from_file("FMEstimatedConfigurationsNumber","path/to/feature/model")
print(result)
```
### Python flamapy framework **ADVANCED** usage
```python
from flamapy.core.discover import DiscoverMetamodels
# Initialize the discover metamodel
dm = DiscoverMetamodels()
# Get the fm metamodel representation using the transformation 
# required to get to the fm metamodel
feature_model = dm.use_transformation_t2m("path/to/feature/model",'fm') 
# Call the operation, no automatic transformations will be needed
result = dm.use_operation(feature_model,'FMEstimatedConfigurationsNumber').get_result()
print(result)
```

---

<!-- BEGIN GENERATED: operation reference (bin/generate_operation_docs.py) -->

**Facade signature**: `estimated_number_of_configurations(self, *, timeout: Optional[float] = None, memory_limit_mb: Optional[float] = None)`

**Backend**: none (runs on the feature model)

**Implemented by**:

| plugin | exact | scale limit |
|--------|-------|-------------|
| fm | approximate | — |

<!-- END GENERATED -->
