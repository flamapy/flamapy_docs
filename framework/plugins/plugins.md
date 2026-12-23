---
layout: default
title: Plugins
has_children: true
parent: Flamapy as framework
permalink: /framework/plugins
nav_order: 1
---

# Plugins
{: .no_toc }

The {% include flamapy.html %} framework is designed to support automated analysis of feature models through a modular and extensible architecture. This flexibility is primarily achieved through the use of plugins, each encapsulating specific functionality, metamodels, and operations.
{: .fs-6 .fw-300 }

## Table of contents
{: .no_toc .text-delta }

1. TOC
{:toc}

## Concept of plugins

**Plugins** in {% include flamapy.html %} are the fundamental building blocks that extend the framework’s capabilities. Each plugin is designed to handle a specific type of analysis or transformation related to feature models. The plugins encapsulate:

### Metamodel classes
Define the structure and constraints of the variability models.

### Operations
Implement the actual analyses or computations that can be performed on the models.

### Transformations
Handle the conversion between different model representations, crucial for leveraging various computational techniques.

## Architecture overview

### Core plugin
The core plugin provides the foundational elements of the framework, including interfaces for different transformations (Text-to-Model, Model-to-Text, Model-to-Model), and mechanisms for identifying and executing available operations.

### Metamodel plugins
These plugins define the specific variability models and their associated operations and transformations. Examples include the feature model plugin, PySAT plugin, and BDD plugin.

## Available plugins

{% include flamapy.html %} offers a variety of plugins, each tailored to specific analysis needs and model types. Here are some of the key plugins available. Each plugin is provided in the [Pypi](https://pypi.org/project/flamapy/) package manager:

### flamapy_fw
This is the main repository hosting the core components of {% include flamapy.html %}. It includes the essential infrastructure for the framework, enabling plugin management, and execution of operations and transformations. [Github](https://github.com/flamapy/flamapy_fw)

### fm_metamodel
Hosts the concrete classes for feature models. It supports multiple feature model formats and provides various operations such as counting leaf features, estimating the number of valid configurations, and identifying core features. [Github](https://github.com/flamapy/fm_metamodel)

### pysat_metamodel
Provides the integration with PySAT, a meta-solver that enables the analysis of feature models using various SAT solvers. This plugin is essential for performing constraint satisfaction problems and other complex analyses. [Github](https://github.com/flamapy/pysat_metamodel)

### bdd_metamodel
Supports Binary Decision Diagrams (BDDs) for the automated analysis of feature models. This plugin is particularly useful for operations that benefit from BDD techniques, such as counting valid configurations efficiently. [Github](https://github.com/flamapy/bdd_metamodel)

### z3_metamodel
Integrates the Z3 SMT solver to enable analysis of feature models with typed attributes (Integer, Real, String). Supports satisfiability checking, configuration enumeration, attribute bound computation, and attribute optimization beyond Boolean logic. [Github](https://github.com/flamapy/z3_metamodel)

### pysat_diagnosis_metamodel
Extends the PySAT plugin with diagnosis capabilities. Given a configuration and a test case, it computes conflict sets (minimal inconsistent subsets of constraints) and diagnoses (minimal corrections). Built on the QuickXPlain and FastDiag algorithms. [Github](https://github.com/flamapy/pysat_metamodel)

### sharpsat_metamodel
Provides scalable approximate model counting and almost-uniform sampling of configurations. It builds the CNF with the feature-model plugin's encoder and relies on ApproxMC and UniGen (through `pyunigen`), scaling beyond the exact enumeration of the SAT/Z3 backends and the memory-bound BDD backend. [Github](https://github.com/flamapy/sharpsat_metamodel)

### sdd_metamodel
Compiles a feature model into a Sentential Decision Diagram (SDD) for exact analysis (configurations number, satisfiable, core and dead features). SDDs are more succinct than OBDDs in some cases and are built on the feature-model CNF encoder with [PySDD](https://github.com/wannesm/PySDD). Optional extra `flamapy[sdd]`; see the [community plugins]({{site.baseurl}}/framework/plugins/community_plugins) page. [Github](https://github.com/flamapy/sdd_metamodel)

### dnnf_metamodel
Exact analysis via d-DNNF knowledge compilation (configurations number, satisfiable) that scales to large industrial models. It relies on the [d4](https://github.com/practical-kc/d4v2) compiler, a native program that **must be installed separately** (it has no PyPI package, but there are downloads for Linux, macOS and Windows) and exposed as `d4` on `PATH` or via `FLAMAPY_D4_PATH`. Optional extra `flamapy[dnnf]`; see the [community plugins]({{site.baseurl}}/framework/plugins/community_plugins) page. [Github](https://github.com/flamapy/dnnf_metamodel)

## External plugins

Plugins developed and maintained outside the flamapy organization. They may use any license
(see CONTRIBUTING) and are released on their own schedule.

### flamapy-countless
Exact d-DNNF backend built on the Rust knowledge compiler [countless](https://github.com/juaquicar/countless), shipped inside the wheel (no external binary): configurations number, satisfiable, commonality, core, dead and false-optional features, and uniform sampling. Licensed under MIT OR Apache-2.0 from version 0.2.0. See the [community plugins]({{site.baseurl}}/framework/plugins/community_plugins) page. [Github](https://github.com/juaquicar/countless)
