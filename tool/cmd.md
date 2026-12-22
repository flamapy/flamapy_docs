---
layout: default
title: Command line interface
parent: Flamapy as tool
permalink: /tool/command_line_interface
nav_order: 1
---

# Command line interface

Nonetheless, as mentioned above, {% include flamapy.html %} as a tool aims at being easily usable; therefore, it provides a simple command line interface that does not require learning the framework and enables the most common feature modelling operations. For example, if you want to execute a satisfiable operation just run:

```bash
flamapy satisfiable "path/to/feature/model"
```

All available operations could be read by running
```bash
flamapy -h
```

Operations implemented by several plugins take `--backend sat|bdd|z3|auto`, plus `sdd`,
`sharpsat` or `dnnf` when installed (`auto`, the default, lets the query planner choose), `-v` prints which plugin produced the result, and `flamapy plan
<operation> <model>` shows the planner's choice without running the operation. See
[Choosing the backend (query planner)](/tool/choosing_backend).

`--timeout <seconds>` and `--memory_limit_mb <MB>` stop an operation that takes too long or too much
memory. The exit status is 0 on success, 124 when the time runs out and 1 for any other error.

## Supported operations

However, below, you can find a comprehensive list of the supported operations for the command line and code snipets if you want to run them:

<ul>
  {% assign fm_operations = site.operations | where: "cmd", true %}
  {% for operation in fm_operations %}
    <li><a href="{{ operation.url }}">{{ operation.title }}</a></li>
  {% endfor %}
</ul>