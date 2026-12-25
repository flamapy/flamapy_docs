---
layout: default
title: Community and lab plugins
parent: Plugins
grand_parent: Flamapy as framework
permalink: /framework/plugins/community_plugins
nav_order: 10
---

# Community and lab plugins
{: .no_toc }

Plugins that extend {% include flamapy.html %} beyond its core distribution: community-contributed
knowledge-compilation backends and research prototypes from the flamapy team.
{: .fs-6 .fw-300 }

## Table of contents
{: .no_toc .text-delta }

1. TOC
{:toc}

## SDD metamodel plugin

The `sdd_metamodel` plugin (`flamapy-sdd`) compiles a feature model into a **Sentential Decision
Diagram (SDD)** for **exact** analysis. SDD is a knowledge-compilation language (a subset of
d-DNNF, strictly more succinct than OBDD in cases), so it supports exact polytime queries — model
counting, consistency and conditioning — and can stay compact on models where a BDD blows up. It
is built on the CNF of the feature-model plugin's encoder (the same encoding as the SAT plugin) using the [PySDD](https://github.com/wannesm/PySDD)
library.

{: .highlight }
> Official repository
>
> ```
> https://github.com/flamapy/sdd_metamodel
> ```

### Operations

<ul>
  {% assign sdd_operations = site.operations | where: "flamapy_sdd", true %}
  {% for operation in sdd_operations %}
    <li><a href="{{ operation.url }}">{{ operation.title }}</a></li>
  {% endfor %}
</ul>

### Installation

```
pip install flamapy-sdd
```

or, together with the distribution, `pip install "flamapy[sdd]"`.

### Usage

Through the Python facade, pick the backend with `backend="sdd"`:

```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel

fm = FLAMAFeatureModel("path/to/feature/model")
print(fm.configurations_number(backend="sdd").value)
```

Or through the framework, with the `sdd` model extension:

```python
from flamapy.core.discover import DiscoverMetamodels

dm = DiscoverMetamodels()
feature_model = dm.use_transformation_t2m("path/to/feature/model", 'fm')
sdd_model = dm.use_transformation_m2m(feature_model, "sdd")
operation = dm.get_operation(sdd_model, 'SDDConfigurationsNumber')
operation.execute(sdd_model)
print(operation.get_result())
```

## d-DNNF metamodel plugin

The `dnnf_metamodel` plugin (`flamapy-dnnf`) provides **exact** analysis via **d-DNNF knowledge
compilation** using the [d4](https://github.com/practical-kc/d4v2) compiler. d-DNNF (deterministic
Decomposable Negation Normal Form) is a highly succinct compilation target that supports exact,
polytime model counting and scales to large industrial models where OBDD compilation explodes.

It complements the counting backends: `flamapy-bdd` (OBDD, exact) and `flamapy-sdd` (SDD, exact,
more succinct) compile in-process, `flamapy-sharpsat` gives an *approximate* count for very large
models, and `flamapy-dnnf` gives an **exact** count at scale.

{: .highlight }
> Official repository
>
> ```
> https://github.com/flamapy/dnnf_metamodel
> ```

### Requirements: install the d4 compiler

{: .important }
> `pip install flamapy-dnnf` is **not enough on its own**: the plugin calls the
> [d4](https://github.com/practical-kc/d4v2) knowledge compiler, a native program that has **no
> PyPI package** and must be installed separately.

1. Download the zip for your system from the
   [releases of d4 v2](https://github.com/practical-kc/d4v2/releases): `linux`, `darwin` (macOS)
   or `windows`, for `x86_64` processors, or `aarch64` for ARM ones such as Apple silicon (not on
   Windows). There is nothing to compile.
2. Extract it and keep its folders together: the program is `bin/d4`, and on Linux and macOS it
   needs the libraries in `lib`. The plugin tells the system where they are.
3. Point the `FLAMAPY_D4_PATH` environment variable at the program, or put its `bin` folder on
   your `PATH`:
   ```bash
   export FLAMAPY_D4_PATH=/path/to/d4/bin/d4
   ```
   In the Windows PowerShell:
   ```powershell
   $env:FLAMAPY_D4_PATH = "C:\path\to\d4\bin\d4.exe"
   ```
4. macOS may block programs downloaded with a browser. This allows it:
   ```bash
   xattr -dr com.apple.quarantine /path/to/d4
   ```
5. Check that flamapy finds it:
   ```bash
   python -c "from flamapy.metamodels.dnnf_metamodel.models import locate_d4; print(locate_d4())"
   ```

Set the variable before starting Python: the query planner checks once whether d4 is available.

If d4 cannot be found, every d-DNNF operation fails with `The d4 compiler was not found (or is not
executable)` (the Python facade raises it as a `FlamaException`; the query planner skips the
plugin). If d4 itself fails, the error shows its message.

{: .note }
> On Windows, the plugin turns off the partitioning step of d4, which makes version 2.3.2 stop
> halfway there. The answers are the same, but some models take much longer: in our tests, most of
> those of 600 to 1,500 features.

{: .note }
> The [original d4](https://github.com/crillab/d4) also works, and the plugin recognises which one
> is installed. It has to be compiled, and it includes PaToH, a library that is free only for
> non-commercial research use. The times the query planner uses for this plugin were measured with
> the original d4.

### Operations

<ul>
  {% assign dnnf_operations = site.operations | where: "flamapy_dnnf", true %}
  {% for operation in dnnf_operations %}
    <li><a href="{{ operation.url }}">{{ operation.title }}</a></li>
  {% endfor %}
</ul>

### Installation

```
pip install flamapy-dnnf
```

or, together with the distribution, `pip install "flamapy[dnnf]"`. Remember to also install d4
(see the requirements above).

### Usage

Through the Python facade, pick the backend with `backend="dnnf"`:

```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel

fm = FLAMAFeatureModel("path/to/feature/model")
print(fm.configurations_number(backend="dnnf").value)
```

Or through the framework, with the `dnnf` model extension:

```python
from flamapy.core.discover import DiscoverMetamodels

dm = DiscoverMetamodels()
feature_model = dm.use_transformation_t2m("path/to/feature/model", 'fm')
dnnf_model = dm.use_transformation_m2m(feature_model, "dnnf")
operation = dm.get_operation(dnnf_model, 'DDNNFConfigurationsNumber')
operation.execute(dnnf_model)
print(operation.get_result())
```

## countless plugin (external)

`flamapy-countless` is an **external plugin**, developed and maintained outside the flamapy
organization by Juanma Quijada ([@juaquicar](https://github.com/juaquicar)). It adds an exact
**d-DNNF** backend built on [countless](https://github.com/juaquicar/countless), a knowledge
compiler written in Rust. Unlike `flamapy-dnnf`, it needs no external binary: the compiler ships
inside the Python wheel (Linux, macOS and Windows; Python 3.11 or later).

{: .highlight }
> Repository
>
> ```
> https://github.com/juaquicar/countless
> ```

{: .note }
> From version 0.2.0, `flamapy-countless` is licensed under **MIT OR Apache-2.0** (0.1.0 was
> AGPL-3.0-or-later). It is an external plugin: it is not part of the flamapy distribution or of
> any `flamapy[...]` extra, and issues and questions about it go to its own repository.

### Operations

`CountlessConfigurationsNumber` (exact, also with a partial configuration),
`CountlessSatisfiable`, `CountlessSatisfiableConfiguration`, `CountlessCommonality`,
`CountlessCoreFeatures`, `CountlessDeadFeatures`, `CountlessFalseOptionalFeatures`,
`CountlessSampling` (uniform), `CountlessFeatureCounts` and
`CountlessFeatureInclusionProbability`.

The plugin works at the Boolean level with group cardinalities: typed features count as
selected or not, and arithmetic, aggregate and string constraints are left out with a warning.
Compilation stops with a `FlamaException` when the circuit exceeds `max_nodes` (4 million
nodes by default, or the `FLAMAPY_COUNTLESS_MAX_NODES` environment variable).

### Installation

```
pip install flamapy flamapy-countless
```

The plugin registers itself through the `flamapy.plugins` entry point, so once it is installed
`backend='auto'` can choose it.

### Usage

Through the Python facade, pick the backend with `backend="countless"`:

```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel

fm = FLAMAFeatureModel("path/to/feature/model")
print(fm.configurations_number(backend="countless").value)
```

Or through the framework, with the `countless` model extension:

```python
from flamapy.core.discover import DiscoverMetamodels

dm = DiscoverMetamodels()
feature_model = dm.use_transformation_t2m("path/to/feature/model", 'fm')
countless_model = dm.use_transformation_m2m(feature_model, "countless")
operation = dm.get_operation(countless_model, 'CountlessConfigurationsNumber')
operation.execute(countless_model)
print(operation.get_result())
```

## BDD for colosal feature models

{: .warning }
> This plugin is archived and is no longer maintained. Use [flamapy-bdd](bdd_plugin) instead: it comes with flamapy
> and has the same operations (sampling, feature inclusion probability and product distribution). For very large models, install it
> with `pip install "flamapy-bdd[fast]"`, which builds the BDD with the native library flamapy-cudd.

The BDD model plugin provides the metaclases required to work with 
colosal feature models and transform them to BDD.

However, this implementation relies on the optimizations performed in the paper by Ruben Heradio, David Fernández-Amorós, José A. Galindo, David Benavides, and Don S. Batory: "Uniform and scalable sampling of highly configurable systems" (*Empirical Software Engineering*, 27(2): 44, 2022), which enables better scalability of the analysis.

{: .highlight }
> Archived repository
>
> ```
> https://github.com/flamapy/bdd_metamodel_colosal
> ```

### Operations
This plugin has the following operations.

* Sampling
* Feature Inclusion Probability
* Product distribution

### Transformations supported
This plugin has a set of transformations for CNF and feature models.

## SMT Metamodel plugin of flamapy framework

The `smt_metamodel` plugin is a key component of the {% include flamapy.html %} framework, providing integration with SMT (Satisfiability Modulo Theories) solvers to enable advanced feature model analyses. This plugin leverages SMT solvers to perform detailed constraint-solving tasks, offering robust capabilities for handling complex feature models. More information in [this publication](https://doi.org/10.1016/j.cose.2023.103669).

{: .highlight }
> Official repository
>
> ```
> https://github.com/flamapy/smt_metamodel
> ```

## Dependency network metamodel plugin of flamapy framework
The dependency_network_metamodel plugin has been designed to manage and analyze dependency networks. This plugin provides the necessary tools to represent and manipulate dependencies among features, facilitating detailed dependency analysis. More information in [this publication](https://doi.org/10.1016/j.cose.2023.103669).

{: .highlight }
> Official repository
>
> ```
> https://github.com/flamapy/dependency_network_metamodel
> ```
