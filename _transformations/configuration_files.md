---
title: Configuration files
layout: default
parent: Transformations
grand_parent: Flamapy as framework
permalink: /framework/transformations/configuration_files
nav_order: 20
metamodel: flamapy_fw
type: text_to_model
---

# Configuration files

Operations such as [satisfiable configuration](/framework/operations/satisfiable_configuration) and
[filter](/framework/operations/filter) take a configuration: the features that you decide, with their values. A
feature that the configuration does not have is undecided.

## One configuration

The file extension tells the format:

| Extension | Content |
|-----------|---------|
| `.csvconf` | one line for each feature, `name,value` |
| `.json` | an object with the names and the values |
| `.uvl.json` | the same object in the key `config`; the other keys are ignored |

The same configuration in the three formats:

```
Pizza,True
Cheese,False
Size,3
```
```json
{"Pizza": true, "Cheese": false, "Size": 3}
```
```json
{"config": {"Pizza": true, "Cheese": false, "Size": 3}}
```

In the CLI, give the file after the model:

```bash
flamapy satisfiable_configuration model.uvl configuration.csvconf
```

In Python, the facade takes the path of the file, a dictionary or a `Configuration`:

```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel

fm = FLAMAFeatureModel("path/to/feature/model")
print(fm.satisfiable_configuration("configuration.csvconf").value)
print(fm.satisfiable_configuration({"Pizza": True, "Cheese": False}).value)
```

To read and write the files with the framework:

```python
from flamapy.core.discover import DiscoverMetamodels
from flamapy.metamodels.configuration_metamodel.models import Configuration

dm = DiscoverMetamodels()
dm.use_transformation_m2t(Configuration({"Pizza": True, "Cheese": False}), "configuration.json")
configuration = dm.use_transformation_t2m("configuration.json", "configuration")
print(configuration.get_selected_elements())  # ['Pizza']
```

The classes are `ConfigurationBasicReader` and `ConfigurationBasicWriter` (`.csvconf`),
`ConfigurationJSONReader` and `ConfigurationJSONWriter` (`.json`), and `UVLSJSONReader` and
`UVLSJSONWriter` (`.uvl.json`), in `flamapy.metamodels.configuration_metamodel.transformations`. If you give a
folder to one of these readers, it joins all the files of its format into one configuration.

## Many configurations

A `.csv` file holds a list of configurations, such as a sample. The first row has the names and each of the
others is a configuration. An empty cell is an undecided feature:

```
Pizza,Cheese,Size
True,False,3
True,True,
```

`ConfigurationSampleCSVReader` and `ConfigurationSampleCSVWriter` read and write it: see the example in
[sampling](/framework/operations/sampling#save-a-sample-and-read-it-again). The CLI and the REST API do not read
this format.

## Partial configurations

A partial configuration has only the features that you have already decided. With it,
[configurations](/framework/operations/configurations),
[number of configurations](/framework/operations/number_of_configurations) and
[sampling](/framework/operations/sampling) use only the products that include it. For example, those with
`Cheese`:

```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel

fm = FLAMAFeatureModel("path/to/feature/model")
partial = {"Cheese": True}  # or a Configuration, or the path of a file
print(fm.configurations_number(partial_configuration_path=partial).value)
print(fm.sampling(10, partial_configuration_path=partial).value)
```

`iter_configurations()` takes it too. In the CLI and the REST API it is a file:

```bash
flamapy configurations_number model.uvl --partial_configuration_path partial.csvconf

curl -X POST http://localhost:8000/api/v1/operations/configurations_number \
  -F "model=@model.uvl" -F "partial_configuration=@partial.csvconf"
```

The query planner chooses among the backends that take a partial configuration. If you name one that does not, the
call raises `NoCompatibleBackendError`.

In the framework API, use `set_partial_configuration()` of the operation:

```python
from flamapy.core.discover import DiscoverMetamodels
from flamapy.metamodels.configuration_metamodel.models import Configuration

dm = DiscoverMetamodels()
feature_model = dm.use_transformation_t2m("path/to/feature/model", "fm")
bdd_model = dm.use_transformation_m2m(feature_model, "bdd")
operation = dm.get_operation(bdd_model, "BDDSampling")
operation.set_sample_size(10)
operation.set_partial_configuration(Configuration({"Cheese": True}))
print(operation.execute(bdd_model).get_result())
```

These classes have it:

| Plugin | Operations |
|--------|------------|
| bdd | `BDDBackbone`, `BDDConfigurations`, `BDDConfigurationsNumber`, `BDDCoreFeatures`, `BDDDeadFeatures`, `BDDFeatureInclusionProbability`, `BDDPureOptionalFeatures`, `BDDSampling`, `BDDUniqueFeatures`, `BDDVariantFeatures` |
| dnnf | `DDNNFConfigurationsNumber` |
| pysat | `PySATConfigurations`, `PySATConfigurationsNumber`, `PySATMinimumConfiguration`, `PySATSampling` |
| sdd | `SDDConfigurationsNumber` |
| sharpsat | `SharpSATConfigurationsNumber`, `SharpSATSampling` |
| z3 | `Z3Configurations`, `Z3ConfigurationsNumber` |
