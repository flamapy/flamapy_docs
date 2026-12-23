---
title: Commonality
layout: default
parent: Operations
grand_parent: Flamapy as framework
permalink: /framework/operations/commonality
nav_order: 1

flamapy_sat: true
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

# Commonality

**Description**: 
Measures the fraction of the valid configurations of a product line that contain a given (partial) configuration, for instance a single selected feature. The result is a number between 0 and 1; a feature whose commonality is 1 is a core feature.

**Application**: 
Useful for identifying the most important features that are common across all configurations.

**Example**: If a feature appears in 80 out of 100 possible product configurations, its commonality is 0.8.

The formats of the file are in [Configuration files](/framework/transformations/configuration_files).

---
## Code Examples

### Command line usage
```bash
flamapy commonality "path/to/feature/model" "path/to/configuration"
```

### Python easy to use facade usage
```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel
# Load the feature model
fm = FLAMAFeatureModel("path/to/feature/model")
# Commonality
commonality = fm.commonality(("path/to/configuration")).value
print(commonality)
```

### Python flamapy framework usage
```python
from flamapy.core.discover import DiscoverMetamodels
# Initiallize the dicover metamodel
dm = DiscoverMetamodels()
# Call the operation. Transformations will be automatically executed; 
# The BDD plugin computes it too: BDDCommonality (fm.commonality(cfg, backend="bdd").value in the
# facade; BDDCommonalityFactor is its legacy name)
result = dm.use_operation_from_file(operation_name="PySATCommonality",
                                  file="path/to/feature/model", 
                                  configuration_file='path/to/configuration')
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
# Get the configuration representation using the transformation 
# required to get to the configuration metamodel
configuration = dm.use_transformation_t2m('path/to/configuration','configuration')
# Manually call a M2M transformation to Pysat
sat_model = dm.use_transformation_m2m(feature_model,"pysat")
# Get the operation
operation = dm.get_operation(sat_model,'PySATCommonality')
# Set the configuration within the operation
operation.set_configuration(configuration)
# Execute the operation
operation.execute(sat_model)
# Get and print the result
result = operation.get_result()
print(result)
```

---

<!-- BEGIN GENERATED: operation reference (bin/generate_operation_docs.py) -->

**Facade signature**: `commonality(self, configuration_path: str, backend: Optional[str] = None, *, allow_partial_model: Optional[bool] = None, timeout: Optional[float] = None, memory_limit_mb: Optional[float] = None)`

**Inputs**:

| name | type | required | default |
|------|------|----------|---------|
| `configuration_path` | str | yes | — |

**Backend**: chosen by the [query planner](/tool/choosing_backend), or named with `backend=`

**Implemented by**:

| plugin | exact | scale limit |
|--------|-------|-------------|
| pysat | yes | 30 |
| bdd | yes | 1000 |

<!-- END GENERATED -->
