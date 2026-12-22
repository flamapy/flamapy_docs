---
layout: default
title: Python facade
parent: Flamapy as tool
nav_order: 2
---

# Python facade

## Easy to use python facade

Using Python as a scripting language can be highly convenient for developing scripts and integrating our analysis into other processes. However, learning a framework as complex as {% include flamapy.html %} can initially seem overwhelming. To alleviate this, {% include flamapy.html %} provides a straightforward method for executing the most common operations in Python.

After installing {% include flamapy.html %} we can use the tool as easy as 
```python
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel
# Load the feature model
fm = FLAMAFeatureModel("path/to/feature/model")
# Pass backend="sat" | "bdd" | "z3" to choose the analysis plugin (use "sat" to force pysat in WASM environments)
result = fm.satisfiable()
print(result.value)
```

Every operation returns an `OperationResult`: `value` is the answer, and `backend`, `plugin`,
`exact`, `planner`, `wall_time` and `model_hash` say where it comes from. When `exact` is `False`,
`caveats` [says why](/tool/choosing_backend#why-a-result-is-not-exact). An operation that cannot
run raises a `FlamaException` (since 3.0; [migrating from 2.x](/developing/migrating_to_v3)).

When more than one plugin implements an operation, the query planner picks the cheapest one that
gives an exact answer on the model; `backend=` names one instead. See
[Choosing the backend (query planner)](/tool/choosing_backend).

`timeout=` (seconds) and `memory_limit_mb=` stop an operation that takes too long or too much memory.
See [Time and memory limits](/tool/choosing_backend#time-and-memory-limits).

As you might notice, this interface is heavily inspired in the way [FAMILIAR](https://doi.org/10.1016/j.scico.2012.12.004) worked in the java 6 years 

## Supported operations

You can find a comprehensive list of the supported operations for the command line and code snipets if you want to run them:

<ul>
  {% assign fm_operations = site.operations | where: "facade", true %}
  {% for operation in fm_operations %}
    <li><a href="{{ operation.url }}">{{ operation.title }}</a></li>
  {% endfor %}
</ul>