---
title: Sampling
layout: default
parent: Operations
grand_parent: Flamapy as framework
permalink: /framework/operations/sampling
nav_order: 6

flamapy_sat: true
flamapy_bdd: true
flamapy_fm: false
flamapy_z3: false
flamapy_diagnosis: false
flamapy_sharpsat: true
flamapy_sdd: false
flamapy_dnnf: false
cmd: true
facade: true
python: true
rest: true
---

# Sampling
**Description**: 
Generates a sample set of valid configurations from the feature model, providing a representative subset for analysis.

**Application**: 
Useful for performance testing, validation, and analysis without the need to process all possible configurations.

**Example**: 
Generating a sample set of valid smartphone configurations for testing purposes.

---
## Code Examples

### Command line usage
```bash
flamapy sampling "path/to/feature/model" 10
```

### Python easy to use facade usage
```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel
# Load the feature model
fm = FLAMAFeatureModel("path/to/feature/model")
# size: number of configurations to sample; with_replacement defaults to False
result = fm.sampling(size=10).value
print(result)
```

#### Save a sample and read it again
A CSV file holds many configurations: the first row has the names of the features and each of the others is
a configuration.
```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel
from flamapy.metamodels.configuration_sample_metamodel.models import ConfigurationSample
from flamapy.metamodels.configuration_sample_metamodel.transformations import (
    ConfigurationSampleCSVReader,
    ConfigurationSampleCSVWriter,
)

fm = FLAMAFeatureModel("path/to/feature/model")
sample = ConfigurationSample(fm.sampling(size=10).value)
features = [feature.name for feature in fm.fm_model.get_features()]
ConfigurationSampleCSVWriter("sample.csv", sample, elements=features, complete=True).transform()

read = ConfigurationSampleCSVReader("sample.csv").transform()
print(len(read), read[0])
print(fm.coverage(read, t=2).value)
```
`elements` sets the columns; by default they are the features that appear in the configurations. A feature
that a configuration does not have is undecided and its cell is empty. With `complete=True`, for complete
products, the cell is `False`. See [Configuration files](/framework/transformations/configuration_files) for the format.

To sample only the products with some features, see
[partial configurations](/framework/transformations/configuration_files#partial-configurations).

### Python flamapy framework usage
```python
from flamapy.core.discover import DiscoverMetamodels
# Initialize the discover metamodel
dm = DiscoverMetamodels()
# Get the fm metamodel and transform it to SAT
feature_model = dm.use_transformation_t2m("path/to/feature/model", 'fm')
sat_model = dm.use_transformation_m2m(feature_model, "pysat")
# The sample size must be set (it defaults to 0, which returns an empty sample)
operation = dm.get_operation(sat_model, 'PySATSampling')
operation.set_sample_size(10)
operation.execute(sat_model)
print(operation.get_result())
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
# Get the operation, in this case, the bdd version
operation = dm.get_operation(bdd_model, 'BDDSampling')
# Set the sample size (it defaults to 0, which returns an empty sample)
operation.set_sample_size(10)
# Execute the operation
operation.execute(bdd_model)
# Get and print the result
result = operation.get_result()
print(result)
```

---

<!-- BEGIN GENERATED: operation reference (bin/generate_operation_docs.py) -->

**Facade signature**: `sampling(self, size: int, with_replacement: bool = False, backend: Optional[str] = None, *, partial_configuration_path: str = None, allow_partial_model: Optional[bool] = None, timeout: Optional[float] = None, memory_limit_mb: Optional[float] = None)`

**Inputs**:

| name | type | required | default |
|------|------|----------|---------|
| `size` | int | yes | — |
| `with_replacement` | bool | no | False |
| `partial_configuration_path` | str | no | None |

**Backend**: chosen by the [query planner](/tool/choosing_backend), or named with `backend=`

**Implemented by**:

| plugin | exact | scale limit |
|--------|-------|-------------|
| sharpsat | approximate | 2000 |
| pysat | approximate | — |
| bdd | yes | 1000 |

<!-- END GENERATED -->
