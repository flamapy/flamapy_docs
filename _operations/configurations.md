---
title: Configurations
layout: default
parent: Operations
grand_parent: Flamapy as framework
permalink: /framework/operations/configurations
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

# Configurations

**Description**: 
Generates all possible valid configurations of a feature model. Each configuration represents a valid product that can be derived from the feature model.

**Application**: 
Useful for exhaustive analysis of all potential configurations in a product line.

**Example**: 
Listing all valid combinations of features that can form different product variants.

---
## Code Examples

### Command line usage
```bash
flamapy configurations "path/to/feature/model"
```

### Python easy to use facade usage
```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel
# Load the feature model
fm = FLAMAFeatureModel("path/to/feature/model")
# Pass backend="sat" | "bdd" | "z3" to choose the analysis plugin (use "sat" to force pysat in WASM environments)
configurations = fm.configurations().value 
print(configurations)
```

#### One configuration at a time
A model can have too many configurations to list them all. With `timeout=`, `configurations()` raises an
error and returns nothing if it does not finish. `iter_configurations()` gives each configuration as soon
as the solver finds it, so you can stop when you want and keep what you have:
```python
import time
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel

fm = FLAMAFeatureModel("path/to/feature/model")
found = []
end = time.monotonic() + 10
for configuration in fm.iter_configurations():
    found.append(configuration)
    if time.monotonic() > end:  # after 10 seconds
        break
```
It uses the SAT plugin. With `backend="bdd"` or `backend="z3"` it computes all the configurations before
it gives the first one. The configurations found are not a random sample: use
[sampling](/framework/operations/sampling) for that.

To get only the configurations with some features, see
[partial configurations](/framework/transformations/configuration_files#partial-configurations).

### Python flamapy framework usage
```python
from flamapy.core.discover import DiscoverMetamodels
# Initiallize the dicover metamodel
dm = DiscoverMetamodels()
# Call the operation. Transformations will be automatically executed
# Use BDDConfigurations or Z3Configurations to rely on other solvers
result = dm.use_operation_from_file("PySATConfigurations","path/to/feature/model")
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
operation = dm.get_operation(sat_model,'PySATConfigurations')
# Execute the operation
operation.execute(sat_model)
# Get and print the result
result = operation.get_result()
print(result)
```
In the case of willing to use BDD solving techniques
```python
from flamapy.core.discover import DiscoverMetamodels
# Initiallize the dicover metamodel
dm = DiscoverMetamodels()
# Get the fm metamodel representation using the transformation 
# required to get to the fm metamodel
feature_model = dm.use_transformation_t2m("path/to/feature/model",'fm') 
# Manually call a M2M transformation to BDD
bdd_model = dm.use_transformation_m2m(feature_model,"bdd")
# Get the operation
operation = dm.get_operation(bdd_model,'BDDConfigurations')
# Execute the operation
operation.execute(bdd_model)
# Get and print the result
result = operation.get_result()
print(result)
```

---

<!-- BEGIN GENERATED: operation reference (bin/generate_operation_docs.py) -->

**Facade signature**: `configurations(self, backend: Optional[str] = None, *, partial_configuration_path: str = None, allow_partial_model: Optional[bool] = None, timeout: Optional[float] = None, memory_limit_mb: Optional[float] = None)`

**Inputs**:

| name | type | required | default |
|------|------|----------|---------|
| `partial_configuration_path` | str | no | None |

**Backend**: chosen by the [query planner](/tool/choosing_backend), or named with `backend=`

**Implemented by**:

| plugin | exact | scale limit |
|--------|-------|-------------|
| z3 | yes | 30 |
| pysat | yes | 30 |
| bdd | yes | 50 |

<!-- END GENERATED -->
