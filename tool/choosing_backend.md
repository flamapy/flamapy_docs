---
layout: default
title: Choosing the backend (query planner)
parent: Flamapy as tool
permalink: /tool/choosing_backend
nav_order: 6
---

# Choosing the backend (query planner)
{: .no_toc }

## Table of contents
{: .no_toc .text-delta }

1. TOC
{:toc}

Most analysis operations are implemented by more than one plugin: `satisfiable` by the SAT,
BDD, SDD, d-DNNF and Z3 plugins, `configurations_number` by BDD, SDD, d-DNNF, sharpSAT, SAT and
Z3, and so on.
The *query planner* picks the backend of each call from what the installed plugins declare about
themselves. **Since 3.0 it runs by default**; you can always name a backend yourself. It only
chooses exact implementations.

## The three ways to pick a backend

```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel

fm = FLAMAFeatureModel("valid_model.uvl")

fm.configurations_number()               # 1. the planner decides
fm.configurations_number(backend="auto") # 2. the same, said explicitly
fm.configurations_number(backend="sat")  # 3. a fixed backend: "sat", "bdd", "z3", "fm",
                                         #    "sdd", "sharpsat" or "dnnf" when installed
```

A backend can also be fixed once for a model, or for the whole process:

```python
fm = FLAMAFeatureModel("valid_model.uvl", backend="bdd")   # every call of this model
```

```bash
export FLAMAPY_BACKEND=bdd      # every FLAMAFeatureModel and every CLI call
flamapy satisfiable valid_model.uvl --backend bdd   # or per CLI call
```

A per-call `backend=` always wins over the model's setting, which wins over the environment
variable; `backend="auto"` in a call goes back to the planner. Operations that only one plugin
implements (for example `explain_void_model`, which needs the diagnosis plugin) ignore the
setting.

## Seeing what was chosen

Every operation returns an envelope with the value and its provenance (also kept in
`fm.last_result`). Its `planner` field tells which backend was picked and why; with a fixed backend
it says `explicit`.

```python
fm = FLAMAFeatureModel("valid_model.uvl")

result = fm.satisfiable()
result.value     # True
result.backend   # 'pysat'
result.exact     # True
result.planner   # 'auto: pysat: estimated 2 ms (transformation 1, operation 1)'

fm.configurations_number().planner
# 'auto: bdd: estimated 20 ms (transformation 19, operation 1)'

fm.configurations_number().planner   # the BDD is already built: nothing to pay for it
# 'auto: bdd: estimated 1 ms (transformation 0, operation 1), bdd model already built'
```

The CLI prints the same information with `-v`, and `flamapy plan` shows the decision without
running the operation:

```
$ flamapy plan configurations_number valid_model.uvl
operation:            configurations_number
chosen backend:       bdd (extension 'bdd')
transformation chain: fm -> bdd
estimated cost:       20 ms (heuristic)
rationale:            bdd: estimated 20 ms (transformation 19, operation 1)
alternatives:         pysat, z3
```

## How the decision is made

Each plugin ships a *manifest* describing what it can do (see
[the framework page on plugins](/framework/plugins)). For an operation on a given model the
planner:

1. **Keeps the plugins that can answer exactly**: the plugin must implement the operation, be
   usable (the d-DNNF plugin declares itself unavailable without the `d4` binary), give exact
   results, support the model's language level (a model with string constraints or aggregate
   functions only fits Z3; group cardinalities fit every solver), and accept the model's size.
   Each plugin declares the number of features beyond which it is not worth trying: 1,000 for the
   BDD plugin, 2,000 for SDD and sharpSAT, 30 for the SAT and Z3 operations that enumerate every
   configuration, 50 for listing configurations with the BDD.
2. **Estimates the time of each candidate**: the cost of building the plugin's model from the
   feature model (free when this `FLAMAFeatureModel` already built it, or when it is in the
   artifact cache, on by default since 3.0) plus the cost of the operation at the model's size.
   The estimates are milliseconds measured on 1,597 models, see
   [below](#measured-costs-per-plugin-30). They are pessimistic (90th percentile), so the actual
   run is usually faster, and they only need to be right relative to each other.
3. **Takes the cheapest.** Two details: plugins whose manifest names no calibration run
   (third-party plugins without measured costs) are only chosen when no calibrated plugin
   qualifies; and when the estimates reach the 300-second limit of the calibration, which means
   "may not finish", the plugin that failed on fewer models of that size goes first.

There is no preference for the backends of 2.x: the bonus that 2.9 gave them is gone.

### When the chosen backend fails

An estimate can be wrong. If the model of the chosen backend cannot be built, for example because
its encoding is too large, the next exact one runs. With a [limit](#time-and-memory-limits), the
same happens when its process crashes or runs out of memory. With a `timeout=` and no memory limit,
if there is no answer after half of the time, the next backend starts alongside the first and
whichever ends first gives the result. The `planner` field says what happened:

```
auto: pysat: estimated 34 ms (...); chosen after bdd: no result after 30.0 s
```

A backend that you name is never replaced.

### Approximate implementations

Some implementations are approximate: sharpSAT counting and sampling, the structural
`core_features` and `atomic_sets` of the fm plugin, which ignore the cross-tree constraints, and
the SAT sampler, which returns valid configurations in the solver's order instead of uniformly at
random. **The planner never chooses them.** They can be wrong more often than one expects: on the
calibration models, the structural core features differ from the exact ones on 17% of the models,
and the structural atomic sets on 26%. To use one, name its backend; the result says it is not
exact:

```python
result = fm.core_features(backend="fm")
result.exact     # False
result.caveats   # ('approximate algorithm',)
```

### Backends that support only part of the model

A fixed backend that does not support the model's language level (for example `sat` on a model
with arithmetic constraints) is refused with a `NoCompatibleBackendError`. With
`allow_partial_model=True` it analyses the part of the model it supports, warns, and marks the
result as not exact:

```python
fm.satisfiable(backend="sat", allow_partial_model=True)             # per call
FLAMAFeatureModel(path, backend="sat", allow_partial_model=True)    # per model
# or FLAMAPY_ALLOW_PARTIAL_MODEL=1 in the environment; allow_partial_model=False on the model
# overrides the variable
```

This is all `allow_partial_model` does: it does not change what the planner chooses. In 2.9 it was
called `allow_approximate`, a name that still works.

### Malformed models

Some models can be read but do not say clearly what their author meant, so an analysis would have
to guess. They raise a `MalformedModelError` when they are loaded, whatever the backend:

- two features with the same name, or the same attribute twice in one feature,
- a constraint on a feature or an attribute that is not declared,
- an import whose file is not there.

```
Malformed model: feature 'A' is declared twice (lines 4 and 5).
```

This is unrelated to satisfiability. A model without products (`A` mandatory and the constraint
`!A`) is well formed, and `satisfiable()` answers `False`. A feature may also use in a constraint an
attribute that only other features declare, as in `Pizza.Price == sum(Price, Pizza)`.

`allow_malformed_model=True` analyses the model anyway, with a warning, and marks the results as
not exact:

```python
fm = FLAMAFeatureModel(path, allow_malformed_model=True)
# or --allow_malformed_model in the CLI, or FLAMAPY_ALLOW_MALFORMED_MODEL=1 in the environment
```

### Why a result is not exact

`result.exact` is `False` for any of the three reasons above, and `result.caveats` lists the ones
that apply:

| Question | What you control | Caveat |
|---|---|---|
| Is the algorithm exact? | the backend you name | `approximate algorithm` |
| Does the backend support the whole model? | `allow_partial_model` | `partial model: the 'sat' backend ignored 1 constraint(s)` |
| Is the model clearly written? | `allow_malformed_model` | `malformed model: feature 'A' is declared twice (lines 4 and 5)` |

An exact result has no caveats.

## Time and memory limits

Every analysis operation takes a time limit in seconds and a memory limit in MB:

```python
from flamapy.core.exceptions import MemoryLimitExceeded, OperationTimeout

try:
    fm.configurations_number(timeout=60, memory_limit_mb=4000)
except OperationTimeout:
    ...
except MemoryLimitExceeded:
    ...
```

```bash
flamapy configurations_number valid_model.uvl --timeout 60 --memory_limit_mb 4000
```

The CLI exits with status 124 when the time runs out. The limits cover the construction of the
backend model and the operation, not reading the file. They work by running both in a separate
process, which is stopped at the limit, so:

- the backend models built in that process are not kept in `fm`; compiled BDDs are still found in
  the cache on disk,
- memory is measured four times per second, so a fast operation can go over the limit for a moment,
- on Windows, a script needs the usual `if __name__ == "__main__":` guard of `multiprocessing`, and
  there is no memory limit,
- in the browser (flamapy.ide) there are no processes, and passing a limit is an error.

`run_async` takes them too. Without them a job runs in a thread, and one that is inside solver code
cannot be interrupted: until it ends, calls to the same backend raise `BackendBusy`.

## What you get in practice

With the plugins of the `flamapy` distribution (SAT, BDD, Z3):

| Model | satisfiable, core/dead, false-optional, satisfiable_configuration, atomic_sets | configurations_number, commonality | configurations | sampling |
|---|---|---|---|---|
| Boolean, up to 50 features | SAT | BDD | BDD | BDD |
| Boolean, 51 to 1,000 features | SAT | BDD | refused | BDD |
| Boolean, more than 1,000 features | SAT | refused | refused | refused |
| Typed attributes, strings, aggregates | Z3 (atomic_sets: refused) | counting: Z3 up to 30 features; commonality: refused | Z3 up to 30 features | refused |

With flamapy-cudd installed (`pip install "flamapy-bdd[fast]"`), counting on models of up to 25
features goes to SAT: starting the native BDD builder costs more than enumerating so few products.

`refused` means that no installed plugin declares that it finishes on a model of that size.
Listing every configuration is limited by how many there are rather than by the BDD: about
1 KB and 3 µs per configuration, so a million already needs 1 GB. On the SoSyM benchmark
corpus, 76% of the UVLHub models of 31 to 50 features have at most a million configurations
and only 36% of those of 51 to 75, hence the 50-feature limit. Beyond the
BDD's reach, `sampling(size, backend="sat")` still returns valid configurations, but not uniformly
drawn.

Two optional plugins count further than the BDD. `flamapy-sdd` is the cheapest counter on small
models and counts up to 2,000 features. `flamapy-dnnf`, with the `d4` compiler installed, takes over
from about 200 features on and has no feature limit: 90% of the calibration models of 2,001 to
5,000 features were counted within 300 seconds, and about three quarters of those of up to
10,000.
`flamapy-sharpsat` adds approximate counting and sampling with `backend="sharpsat"`.

When no installed plugin can run the operation exactly, the planner refuses with the reason for
every candidate: the facade raises `NoCompatibleBackendError`, and `flamapy plan` prints it:

```
$ flamapy plan sampling betty_1500.uvl
No compatible backend: No installed backend can run 'sampling' on this model (Major: BOOLEAN,
Minor: {}, 1500 features): pysat: approximate, never chosen automatically (name the backend to
use it); bdd: model has 1500 features, declared limit is 1000
```

A fixed backend is never refused for the size of the model:
`fm.configurations_number(backend="bdd")` on a larger model simply tries.

## Measured costs per plugin (3.0)

The numbers behind the manifests come from a run finished on 2026-12-20: 1,597 models of 3 to
18,616 features (the UVL corpus of our journal benchmark plus synthetic models of up to 10,000
features), on Linux (Intel i9-9900K), one process per model with 300 seconds per step and 8 GB of
memory. Each value is the 90th percentile of the models of that size, in milliseconds, counting a
failure as the limit. *limit* means that more than 10% of the models did not finish; the share that
failed is in parentheses.

| Plugin, operation | ≤ 50 f | ≤ 100 f | ≤ 200 f | ≤ 500 f | ≤ 1,000 f | ≤ 2,000 f | ≤ 10,000 f | Feature limit |
|---|---|---|---|---|---|---|---|---|
| SAT, build model | 1 | 2 | 5 | 22 | 110 | 110 | 430 | none |
| SAT, satisfiable | 1 | 2 | 3 | 15 | 61 | 71 | 830 | none |
| SAT, core / dead | 1 | 1 | 2 | 3 | 76 | 76 | 77 | none |
| SAT, false_optional_features | 1 | 1 | 3 | 20 | 38 | 38 | 450 | none |
| SAT, atomic_sets | 2 | 6 | 22 | 730 | 930 | 1,500 | 46,000 | none |
| SAT, configurations_number, commonality | limit (25%) | limit (78%) | limit (97%) | limit | limit | limit | limit | 30 |
| BDD (pure Python), build model | 19 | 39 | 860 | limit (50%) | limit (85%) | limit (100%) | — | 1,000 |
| BDD (dd with CUDD), build model | 19 | 27 | 140 | 110,000 | limit (27%) | limit (98%) | — | 1,000 |
| BDD (flamapy-cudd), build model | 59 | 71 | 610 | 39,000 | 39,000 | limit (98%) | — | 1,000 |
| BDD (dd with CUDD), configurations_number | 1 | 2 | 11 | 370 | 560 | — | — | |
| BDD (dd with CUDD), sampling | 3 | 4 | 23 | 820 | 1,200 | — | — | |
| SDD, build model | 4 | 9 | 91 | limit (37%) | limit (65%) | limit (100%) | — | 2,000 |
| SDD, configurations_number | 2 | 5 | 66 | 7,700 | 7,700 | — | — | |
| d-DNNF, configurations_number (compiles) | 22 | 22 | 27 | 35 | 210 | 6,100 | limit (27%) | none |
| sharpSAT, configurations_number (approximate) | 20 | 55 | 580 | limit (50%) | limit (72%) | — | — | 2,000 |
| Z3, build model | 20 | 24 | 38 | 76 | 450 | 450 | 1,200 | none |
| Z3, satisfiable | 3 | 4 | 7 | 28 | 92 | 110 | 680 | none |
| Z3, core / dead | 3 | 4 | 12 | 22 | 180 | 180 | 610 | none |
| Z3, false_optional_features | 5 | 9 | 22 | 150 | 370 | 370 | 24,000 | none |

The operation rows only count the models whose backend model was built. A dash means that no model
of that size was measured: the smaller ones already failed, so the larger ones were skipped, or none could be built. Pure-Python
`dd` is what macOS, Windows and Pyodide get; `dd`'s Linux x86_64 wheels include CUDD. The planner
uses the row of the engine that is installed. Listing every configuration depends on how many there
are rather than on the size, so it is not in the table.

Replaying those models through the planner, the time of its choices is 1.4% above the best
possible one with the default plugins on Linux, and 1.7% with SDD, d-DNNF and sharpSAT added
(measured on the models the costs come from).

## For plugin authors

A plugin takes part in the planning by declaring a `MANIFEST` in its package `__init__`:

```python
from flamapy.core.manifest import OperationCapability, PluginManifest
from flamapy.core.models.language_level import LanguageLevel, MajorLevel, MinorLevel

MANIFEST = PluginManifest(
    name='sdd',
    extension='sdd',                         # the model extension the operations run on
    supported_level=LanguageLevel(MajorLevel.BOOLEAN, {MinorLevel.GROUP_CARDINALITY}),
    max_features=2000,                       # plugin-wide ceiling (compilation)
    calibration='2026-12-20',                # the run the costs come from
    transformation_cost_curve=((50, 4), (100, 9), (200, 91), (2000, 300000)),
    transformation_failure_curve=((200, 0.0), (500, 0.37), (1000, 0.65), (2000, 1.0)),
    operations={                             # keyed by the facade operation name
        'satisfiable': OperationCapability(cost=1),
        'configurations_number': OperationCapability(
            cost_curve=((50, 2), (100, 5), (200, 66), (1000, 7700))),
        'core_features': OperationCapability(
            cost_curve=((50, 2), (100, 5), (200, 210), (1000, 300000)),
            failure_curve=((200, 0.0), (1000, 0.1))),
    },
)
```

A cost curve is a tuple of `(features, milliseconds)` pairs: the cost applies up to that many
features, and beyond the last pair it grows in proportion to the size. Count a run that did not
finish as 300,000 ms, the limit of our calibration, and give the share of the models that did not in
the optional failure curve: `(features, share)` pairs that only order the plugins whose estimates
reach that limit. An operation without an
entry gets the plugin's `default_cost` and `max_features`; a plugin without a manifest gets a
default one (Boolean level, exact, default costs) that the planner ranks last. `exact=False`
marks an approximate implementation, which only runs when its backend is named (declare `exact = False` on the operation class too, so the
result envelope reports it), and `available=False` with `unavailable_reason` a plugin whose
native dependency is missing. Set `calibration` to the date or name of the run your costs come
from (`calibration='2026-12-20'` in the in-tree plugins): a manifest without it is ranked after
every calibrated one, so estimates that were never measured cannot win.
