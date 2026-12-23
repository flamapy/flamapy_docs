---
layout: default
title: BDD plugin
parent: Plugins
grand_parent: Flamapy as framework
permalink: /framework/plugins/bdd_plugin
nav_order: 4
---

# BDD plugin
{: .no_toc }

The BDD model plugin provides the metaclases required to work with 
BDD models and to transform feature models into BDD.
{: .fs-6 .fw-300 }

## Table of contents
{: .no_toc .text-delta }

1. TOC
{:toc}

{: .highlight }
> Official repository
>
> ```
> https://www.github.com/flamapy/bdd_metamodel
> ```

## BDD metamodel plugin of flamapy framework

The `bdd_metamodel` plugin is an integral part of the {% include flamapy.html %} framework, designed to support Binary Decision Diagrams (BDDs) representations for feature models. This plugin enhances the framework's capability to handle complex feature model analyses using BDDs, which are efficient for various computational tasks.

### Features of the BDD Metamodel Plugin

1. **BDD Integration**
   - Utilizes the `dd` library to manipulate BDDs.
   - Efficiently represents and processes feature models using BDDs, which can handle large and complex models effectively.

2. **Metamodel Classes**
   - Provides necessary classes to represent BDD-based feature models.
   - Supports various transformations and operations to facilitate detailed analysis.

3. **Operations**
   - Implements numerous operations such as counting the number of configurations, sampling configurations, and calculating feature inclusion probabilities.
   - Supports partial configurations for more targeted analyses.

4. **Transformations**
   - **Text-to-Model (T2M)**: Reads feature models from textual representations.
   - **Model-to-Model (M2M)**: Transforms feature models into BDD representations for analysis.
   - **Model-to-Text (M2T)**: Serializes BDD representations into different formats, including PNG, SVG, and DDDMP.

### Installation instructions

To install the `bdd_metamodel` plugin, follow these steps:

1. **Install Python**: Ensure that Python 3.11 or later is installed on your system.

2. **Install the BDD Metamodel Plugin**:
   - Using pip, the Python package manager, you can install the `bdd_metamodel` plugin directly from PyPI:
     ```bash
     pip install flamapy-bdd
     ```
   - For models with more than a few hundred features, we recommend the `fast` extra:
     ```bash
     pip install "flamapy-bdd[fast]"
     ```
     It installs flamapy-cudd, a native builder that `FmToBDD` then uses by default. In our tests
     it built the BDD of a 439-feature model in 0.2 seconds, while the pure Python builder had not
     finished after a minute. On small models it is slightly slower to start. See
     [Building large BDDs](/framework/transformations/fm_to_bdd#building-large-bdds).

### Several operations on the same BDD

Visiting a BDD node by node through `dd` is slow in Python. In 3.0.0.dev1 and later, `BDDModel`
reads the BDD once into lists of integers and keeps them, and these operations share them: core
and dead features, backbone, feature inclusion probability, variant and pure optional features,
homogeneity and variability. So run them on the same `BDDModel` (or the same
[`FLAMAFeatureModel`](/tool/python_facade#running-several-operations-on-one-model)): on a BDD of
92,000 nodes, the first one takes about 0.2 seconds and the following ones about 0.02. The copy
takes about 90 bytes per node.

With a partial configuration, the BDD is restricted and read each time.

Your own operations can use the copy too:

```python
compact = bdd_model.compact()
can_be_selected, can_be_deselected = compact.possible_values()  # one value per variable
total, selected = compact.count_models()  # configurations, and how many select each variable
```

The variables are in the order of `bdd_model.vars_order`. Do not modify the copy: it is read again
by itself when `root` or `vars_order` change.

### Links

- **PyPI**: [bdd_metamodel on PyPI](https://pypi.org/project/flamapy-bdd/)
- **GitHub Repository**: [bdd_metamodel on GitHub](https://github.com/flamapy/bdd_metamodel)


## Operations

Currently, this plugin enables the following operations:

<ul>
  {% assign fm_operations = site.operations | where: "flamapy_bdd", true %}
  {% for operation in fm_operations %}
    <li><a href="{{ operation.url }}">{{ operation.title }}</a></li>
  {% endfor %}
</ul>


## Transformations supported

Currently this plugins enables a set of TextToModel transformations (a.k.a Parsers) and ModelToText transformations (a.k.a serializations) for the most common variability serializations found in the literatures. Concretely we support:

### Model to text transformations
<ul>
  {% assign transformations = site.transformations | where: "metamodel", "flamapy_bdd" %}
  {% assign m2t_transformations = transformations | where: "type", "model_to_text" %}
  {% for transformation in m2t_transformations %}
    <li><a href="{{ transformation.url }}">{{ transformation.title }}</a></li>
  {% endfor %}
</ul>

{: .note }
> The plugin can also draw a compiled BDD as an image with `PNGWriter`, `SVGWriter` or
> `PDFWriter` (`flamapy.metamodels.bdd_metamodel.transformations`), for instance
> `PNGWriter('bdd.png', bdd_model).transform()`. They need Graphviz (the `dot` program) and
> are only useful on small models.

### Text to model transformations
<ul>
  {% assign transformations = site.transformations | where: "metamodel", "flamapy_bdd" %}
  {% assign t2m_transformations = transformations | where: "type", "text_to_model" %}
  {% for transformation in t2m_transformations %}
    <li><a href="{{ transformation.url }}">{{ transformation.title }}</a></li>
  {% endfor %}
</ul>

### Model to model transformations
<ul>
  {% assign transformations = site.transformations | where: "metamodel", "flamapy_bdd" %}
  {% assign m2m_transformations = transformations | where: "type", "model_to_model" %}
  {% for transformation in m2m_transformations %}
    <li><a href="{{ transformation.url }}">{{ transformation.title }}</a></li>
  {% endfor %}
</ul>
