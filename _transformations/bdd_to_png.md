---
title: BDD image writers (PNG, SVG, PDF)
layout: default
parent: Transformations
grand_parent: Flamapy as framework
permalink: /framework/transformations/bdd_to_png
nav_order: 3
metamodel: flamapy_bdd
type: model_to_text
---

# BDD image writers (PNG, SVG, PDF)

These transformations draw the BDD of a feature model as an image, which is useful to inspect its
structure on small models. `PNGWriter`, `SVGWriter` and `PDFWriter` write the extensions `.png`,
`.svg` and `.pdf`. They render through Graphviz, so the `dot` program must be installed and on the
`PATH`.

---
## Code Examples

```python
from flamapy.metamodels.bdd_metamodel.transformations import PNGWriter, SVGWriter, PDFWriter

# Save the BDD as an image
PNGWriter(path='path/to/save/bdd.png', source_model=bdd_model).transform()
SVGWriter(path='path/to/save/bdd.svg', source_model=bdd_model).transform()
PDFWriter(path='path/to/save/bdd.pdf', source_model=bdd_model).transform()
```
