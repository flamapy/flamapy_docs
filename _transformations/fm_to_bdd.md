---
title: FM to BDD
layout: default
parent: Transformations
grand_parent: Flamapy as framework
permalink: /framework/transformations/fm_to_bdd
nav_order: 2
metamodel: flamapy_bdd
type: model_to_model
---

# FM to BDD

This transformation converts a feature model into a Binary Decision Diagram (BDD) representation. BDDs are efficient for representing and manipulating logical functions, making them ideal for feature model analysis.

Only Boolean constraints go into the BDD: arithmetic, aggregate and string constraints are left out
with a `UserWarning`, so the results are those of the Boolean part of the model; use the Z3 plugin for
such models. A constraint that names a feature the model does not declare raises a `FlamaException`.

---
## Code Examples

```python
from flamapy.metamodels.fm_metamodel.transformations.featureide_reader import FeatureIDEReader
from flamapy.metamodels.bdd_metamodel.transformations.fm_to_bdd import FmToBDD

# Load the feature model from a FeatureIDE file
feature_model = FeatureIDEReader('path/to/feature/model.xml').transform()

# Transform the feature model into a BDD representation
bdd_model = FmToBDD(feature_model).transform()

print(bdd_model)
```

---
## Building large BDDs

The size of a BDD, and the cost of building it, depend on the order of its variables.
`FmToBDD` builds the BDD clause by clause over a feature-tree variable order. With `dd`
built against CUDD it also reorders variables dynamically. The `fast` extra
(`pip install "flamapy-bdd[fast]"`) installs flamapy-cudd, a native builder (Logic2BDD on CUDD, by
D. Fernández-Amorós, UNED), which `FmToBDD` uses when it is installed: it reaches larger models,
and is slower to start on small ones. These options can
be passed to `FmToBDD(...)` or set with environment variables:

| Option | Environment variable | Values (default first) |
|--------|----------------------|------------------------|
| `builder` | `FLAMAPY_BDD_BUILDER` | `auto` (native if installed, else Python), `native`, `python` |
| `var_order` | `FLAMAPY_BDD_VAR_ORDER` | `tree`, `force`, `model` |
| `build` | `FLAMAPY_BDD_BUILD` | `incremental`, `monolithic` (Python builder) |
| `clause_order` | `FLAMAPY_BDD_CLAUSE_ORDER` | `minspan`, `minmax`, `model` (Python builder) |
| `reorder` | `FLAMAPY_BDD_REORDER` | `auto`, `1`, `0` (Python builder) |

```python
bdd_model = FmToBDD(feature_model, builder="python", var_order="force").transform()
```

The options change how the BDD is built, never the configurations it represents.
