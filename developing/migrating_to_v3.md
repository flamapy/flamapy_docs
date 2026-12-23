---
layout: default
title: Migrating to 3.0
parent: Developing
nav_order: 5
---

# Migrating to flamapy 3.0

Flamapy 3.0 changes what the facade returns, how errors are reported and which backend runs by
default. This page lists what to change when coming from 2.9, and below it the results that 2.9
already changed with respect to 2.6 (2.7 and 2.8 were development lines that were never published).

## Breaking changes in 3.0

### Facade operations return an envelope

Every `FLAMAFeatureModel` operation returns an `OperationResult` instead of the bare value (`True`,
a list, an int). It carries the value and its provenance: which plugin and backend produced it,
whether it is exact and, if not, why (`caveats`), the reasons of the planner, the model's canonical hash and the wall time.
Append `.value` (or call `.unwrap()`):

```python
# 2.x
result = fm.satisfiable()
# 3.0
result = fm.satisfiable().value
```

Look for these two in your code:

- **An operation used as a condition**, such as `if fm.satisfiable():` or `if not fm.dead_features():`,
  raises a `TypeError` that asks for `.value`. An envelope is neither true nor false, so it cannot be
  taken for the answer.
- **An operation compared with a value**, such as `fm.satisfiable() == True`, gives **no error and is
  always `False`**. Compare the `.value`.

The CLI prints the value, and the provenance with `-v`.

### Operation errors raise instead of returning None

```python
# 2.x
if fm.commonality(config) is None:
    ...  # something went wrong
# 3.0
from flamapy.core.exceptions import FlamaException
try:
    fm.commonality(config)
except FlamaException as error:
    ...
```

`raise_errors=True` is still accepted; `raise_errors=False` is ignored with a `DeprecationWarning`,
and `FLAMAPY_RAISE_ERRORS` is no longer read. The CLI exits with status 1.

### The query planner chooses the backend

Calls that name no backend are routed by the [query planner](/tool/choosing_backend), which was
opt-in in 2.9 (`backend='auto'`). What to expect:

- The cheapest estimate wins. The bonus that 2.9 gave to the backends of 2.x is gone, so with
  optional plugins installed an operation may run on another backend: counting goes to SDD on small
  models when `flamapy-sdd` is installed. The value is the same; the order of a list may not be.
- **The planner never chooses an approximate implementation.** In 2.9, `allow_approximate=True` let
  it choose them; now name the backend, for example `core_features(backend='fm')` or
  `configurations_number(backend='sharpsat')`.
- It refuses a model that no installed plugin declares it can handle exactly, with a
  `NoCompatibleBackendError`. Naming a backend skips the limit on the number of features.
- To keep a backend of 2.x, name it in the call, in the model or in `FLAMAPY_BACKEND`. A backend
  named for the model or in the variable now applies to `atomic_sets` and `commonality` too.

### A backend that does not support the whole model is refused

Naming a backend below the model's language level (`sat` or `bdd` on a model with arithmetic
constraints) raises `NoCompatibleBackendError`. With `allow_partial_model=True` the backend analyses
the part it supports, warns, and marks the result as not exact.

This option was called `allow_approximate` in 2.9. It was renamed because it has nothing to do with
approximate algorithms, which you choose by naming their backend. The old name still works in
Python (with a `DeprecationWarning`), the CLI and REST, and so does `FLAMAPY_ALLOW_APPROXIMATE`, now
`FLAMAPY_ALLOW_PARTIAL_MODEL`. `FLAMAFeatureModel.plan()` no longer takes it.

### Generic operation names give exact results in the framework API

`DiscoverMetamodels().use_operation_from_file("CoreFeatures", path)` ran the first plugin with such
an operation, which for some names was the approximate one of the fm plugin. A generic name
(`CoreFeatures`, `Satisfiable`, `ConfigurationsNumber`...) now goes through the query planner, as in
the facade: the result is exact, or a `NoCompatibleBackendError` says that no plugin can give it.
The name of a class (`FMCoreFeatures`, `PySATCoreFeatures`) still runs that class.

The models that a UVL file imports are now part of the model in the framework API too, as they
already were in the facade.

### The metrics operation is removed

`metrics()` in the facade, the CLI and REST, and the classes `Metrics`, `FMMetrics`, `PySATMetrics`
and `BDDMetrics` are gone. Each of its metrics can be computed on its own:

| Metric | In 3.0 |
|---|---|
| Satisfiable; core, dead, variant, unique, pure optional and false-optional features; configurations and their number | the facade operation of that name |
| Total and partial variability | `variability()`, a pair |
| Homogeneity, product distribution, feature inclusion probabilities | `homogeneity()`, `product_distribution()`, `feature_inclusion_probability()` |
| Descriptive statistics | `BDDProductDistribution().execute(bdd_model).descriptive_statistics()` |
| Leaf features, branching factor, maximum depth | `leaf_features()`, `average_branching_factor()`, `max_depth()` |
| Mandatory and optional features; alternative and or groups | `get_mandatory_features()`, `get_optional_features()`, `get_alternative_group_features()`, `get_or_group_features()` of `fm.fm_model` |
| Mutex and cardinality groups | `is_mutex_group()`, `is_cardinality_group()` of each feature |
| Abstract, compound, top and grouped features; children per feature | `is_abstract`, `is_leaf()`, `parent`, `get_children()` of each feature in `fm.fm_model.get_features()` |
| Constraints of each kind | `get_constraints()`, `get_simple_constraints()`, `get_requires_constraints()`, `get_excludes_constraints()`, `get_complex_constraints()`, `get_pseudocomplex_constraints()`, `get_strictcomplex_constraints()` of `fm.fm_model` |
| Constraints per feature | `get_features()` of each constraint |

Ratios are the size of one list over the size of another.

### Malformed models are rejected

A model that does not say clearly what its author meant raises a `MalformedModelError`, with the
line numbers for UVL files. In 2.9 it was analysed, sometimes with a warning. See
[Malformed models](/tool/choosing_backend#malformed-models) for what counts as malformed. To analyse
such a model anyway, pass `allow_malformed_model=True`; the result is then marked as not exact.

`UVLReader(path, strict=True)` is deprecated. It only concerned the characters that the UVL lexer
skips, which are still reported with a warning.

### Configurations are checked

A configuration that names a feature that is not in the model is an error in every operation.
In 2.9, `satisfiable_configuration` answered `False` and sampling ignored the feature. A value that
the feature cannot take (`maybe` for a Boolean feature) and two different values for the same
feature are errors too.

### Large `[min..max]` groups no longer enumerate the selections

Groups with tens of children, which did not finish in 2.9, are now encoded in milliseconds by every
backend. The results are the same, but the clauses of a `[min..max]` group are not: there are fewer, and
a group that needs more than 1,000 of them gets auxiliary variables. Pass `cnf_method='distributive'` to
get a CNF without them. See [CNF encodings]({{ site.baseurl }}/framework/cnf_encodings).

### BDD sampling returns Configuration objects

`sampling` returned dictionaries with the BDD backend, the one it uses by default, and `Configuration`
objects with the others. It now always returns `Configuration` objects. The dictionary, with every feature
of the model as `True` or `False`, is in `elements`:

```python
# 2.x
for name, selected in configuration.items(): ...
# 3.0
for name, selected in configuration.elements.items(): ...
```

In the REST API, each configuration of a sample now has the same fields as in the other operations, with
the features in `elements`.

### An XOR is not an excludes constraint

`A XOR B` needs exactly one of the two features, and an excludes also accepts neither. It is now a complex constraint:
`is_excludes_constraint()` is false for it, `get_excludes_constraints()` and `get_simple_constraints()` leave
it out, and `get_complex_constraints()` has it.

### Errors are FlamaExceptions

- A missing file raises `InputFileNotFound`. It is also a `FileNotFoundError`, so code that catches
  that one still works.
- An input that is missing or of the wrong type (`sampling(size="ten")`) raises `InvalidInput`
  before anything runs. It used to be a `TypeError` from inside a solver.
- A feature that is not in the model raises `ElementNotFound` in the diagnosis operations, which
  raised `KeyError`. The readers and writers no longer raise `ValueError` or `NotImplementedError`
  for what they do not support.
- The CLI prints every error on the standard error and exits with status 1. Some went to the
  standard output, with status 0.

### Time and memory limits

Every analysis operation takes `timeout=` and `memory_limit_mb=`; see
[Time and memory limits](/tool/choosing_backend#time-and-memory-limits). The `--timeout` option of the
CLI uses it, so the operation is really stopped. After a job of `run_async` is cancelled inside solver code, other
calls to its backend raise `BackendBusy` instead of waiting for it.

### Writers do not drop constraints

The Glencoe, AFM and FaMa XML writers reject a model with arithmetic, aggregate or string
constraints, as the other writers have done since 2.9; `boolean_only=True` writes its Boolean part.
`XMLWriter` (FaMa XML) also rejects the Boolean constraints that are not equivalent to requires and
excludes relations; `skip_unsupported_constraints=True` leaves them out with a warning.

### The REST API answers 422 when an operation cannot run

2.x answered `404`. The body of a successful response is still the bare value, and an operation
whose answer is `None` returns `null` instead of an error. The `/plan` endpoints no longer take
`allow_approximate`. A malformed model answers `400`.

### Compiled models are cached on disk by default

Set `FLAMAPY_NO_CACHE=1` to turn the cache off. `FLAMAPY_CACHE=1`, which turned it on in 2.9, is no
longer read. `FLAMAPY_CACHE_DIR` and `FLAMAPY_CACHE_MAX_MB` (500 by default) configure it.

### Plugins

- **Entry points are required.** The scan of the `flamapy.metamodels` namespace is gone:

  ```toml
  [project.entry-points."flamapy.plugins"]
  myplugin = "flamapy.metamodels.myplugin_metamodel"
  ```

- **The name of a plugin is its entry-point name**: `pysat`, `bdd`... instead of `pysat_metamodel`,
  `bdd_metamodel`, also in results and in the output of `plan`. `get_plugin_by_name()` accepts the
  old names during 3.x.
- **Planner API**: `flamapy.core.planner.plan()` loses `allow_approximate`, and `PlannerPolicy`
  loses `default_backend_bonus`.
- **Manifests** can declare the share of the calibration models that did not finish
  (`failure_curve`, `transformation_failure_curve`); see
  [For plugin authors](/tool/choosing_backend#for-plugin-authors).

### Imports that moved

| 2.x | 3.0 |
|---|---|
| `LanguageLevel`, `MajorLevel`, `MinorLevel` from the fm metamodel | `flamapy.core.models.language_level` |
| `FastDiag`, `QuickXPlain`, `HSDAG` and the labelers from `pysat_diagnosis_metamodel.operations.diagnosis` | `flamapy.core.reasoning` (`HSDAG` in its `hsdag.hsdag` module, the labelers in `hsdag.labeler`) |

### Optional native BDD builder

`pip install "flamapy-bdd[fast]"` installs flamapy-cudd, which `FmToBDD` then uses by default. The
set of configurations is the same, but the variable order, and with it seeded samples and exports,
may change. `FLAMAPY_BDD_BUILDER=python` keeps the previous builder.

## Behaviour changes in 2.9

No call that worked in 2.6 stops working, but these results or outputs differ:

### Cross-tree constraints are encoded with `cnf_method='auto'`

The CNF builders (`FmToPysat`, `FmToDiagPysat`, `FmToSDD`, `FmToSharpSAT`, `FmToDDNNF`) default to
`cnf_method='auto'`: a constraint is expanded distributively unless the expansion would be larger
than its Tseytin encoding, which then gets auxiliary variables. Operation results are identical
and the auxiliaries never appear in them; the clauses only differ on models with constraints that
blow up (129 of the 1,538 benchmark models). What this changes for code that reads the raw CNF:

- The CNF can hold variables that are not features. Use `PySATModel.feature_variables()` and
  `top_variable()` (new variables must start above it) instead of `len(variables) + 1`, or pass
  `cnf_method='distributive'` to get the 2.6 clauses.
- `DimacsWriter` counts every variable in the `p cnf` header and names only the features;
  `DimacsReader` marks the unnamed variables of such a file as auxiliary.
- `PysatToFM` refuses a SAT model with auxiliary variables and says how to build one it can
  convert.
- `PySATModel` records the encoding in a new `cnf_method` attribute, `None` for models flamapy did
  not encode (e.g. read from DIMACS).

### Analysis results

- **Commonality** of a configuration with several features is the fraction of products that
  include all of them (the FLAME definition); 2.6 used the first feature only. A feature that is
  not in the model is now an error.
- **Diagnoses and conflicts** (HSDAG) follow the reference algorithm: 2.6 took different label
  sets with the same sum for the same node, so it missed some diagnoses, and it reported some
  non-minimal ones.
- **BDD build defaults** change the variable order (feature-tree pre-order, clause by clause, with
  reordering on CUDD). The set of configurations is the same, but the order of
  `BDDConfigurations`, seeded samples, the DDDMP/JSON/graph exports and `get_expression()` differ.
  `FmToBDD(fm, build="monolithic", var_order="model", reorder=False)` is the closest to 2.6. Invalid build options raise a `FlamaException` (still a
  `ValueError`). `PLModel.variables` is a list in feature-tree pre-order instead of a set.
- **Metrics** (removed in 3.0) from a backend model report the metrics of every metamodel the model can reach, and
  skip (recording the reason in `Metrics.get_skipped()`) a metamodel whose plugin is unavailable
  or whose `max_features` the model exceeds, instead of raising.
- **AFM writer**: XOR is written as `NOT (A IFF B)`, `read_relation` is an instance method and
  `read_attribute` returns `None` for attributes AFM cannot hold.

### Facade

- `atomic_sets` and `commonality` accept `backend=`; in 2.9 only a per-call `backend=` changes
  them, not the model's default backend or `FLAMAPY_BACKEND`, so code that sets a default keeps
  its 2.6 results.

### REST API

A failing operation still answers `404`, as in 2.6, now with its reason instead of "Not valid
result"; an unexpected error inside a plugin answers `500`. Responses carry the provenance of the result in
`X-Flamapy-*` headers.

### Optional solver extras

`pip install "flamapy[sharpsat]"`, `[dnnf]`, `[sdd]` or `[all-solvers]` add the optional backends
(since 2.9). `flamapy.core.execution.run_and_wrap` executes any operation class and returns its
envelope, which is useful for benchmarks and services.
