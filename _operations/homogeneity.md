---
title: Homogeneity
layout: default
parent: Operations
grand_parent: Flamapy as framework
permalink: /framework/operations/homogeneity
nav_order: 3

flamapy_sat: false
flamapy_bdd: true
flamapy_fm: false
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

# Homogeneity
**Description**: 
Measures how similar the valid configurations are to each other: the mean, over all features, of the fraction of configurations that contain each feature. A homogeneity of 1 means that all products are identical.

**Application**: 
Useful for assessing whether certain features are consistently included or excluded in configurations, indicating stability or variability within the product line.

**Example**: 
Evaluating if certain features are consistently present in all configurations of a software product line.

---
## Code Examples

### Python easy to use facade usage
```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel
# Load the feature model
fm = FLAMAFeatureModel("path/to/feature/model")
result = fm.homogeneity().value
print(result)
```

### Python flamapy framework usage
```python
from flamapy.core.discover import DiscoverMetamodels
# Initialize the discover metamodel
dm = DiscoverMetamodels()
# Call the operation. Transformations will be automatically executed
result = dm.use_operation_from_file("BDDHomogeneity", "path/to/feature/model")
print(result)
```
### Python flamapy framework **ADVANCED** usage
```python
from flamapy.core.discover import DiscoverMetamodels
# Initialize the discover metamodel
dm = DiscoverMetamodels()
# Get the fm metamodel representation using the transformation required to get to the fm metamodel
feature_model = dm.use_transformation_t2m("path/to/feature/model", 'fm')
# Manually call a M2M transformation to BDD
bdd_model = dm.use_transformation_m2m(feature_model, "bdd")
# Get the operation
operation = dm.get_operation(bdd_model, 'BDDHomogeneity')
# Execute the operation
operation.execute(bdd_model)
# Get and print the result
result = operation.get_result()
print(result)
```

---

<!-- BEGIN GENERATED: operation reference (bin/generate_operation_docs.py) -->

**Facade signature**: `homogeneity(self, *, timeout: Optional[float] = None, memory_limit_mb: Optional[float] = None)`

**Backend**: bdd

**Implemented by**:

| plugin | exact | scale limit |
|--------|-------|-------------|
| bdd | yes | 1000 |

<!-- END GENERATED -->
