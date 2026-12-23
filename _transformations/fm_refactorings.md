---
title: Refactorings
layout: default
parent: Transformations
grand_parent: Flamapy as framework
permalink: /framework/transformations/fm_refactorings
nav_order: 6
metamodel: flamapy_fm
type: model_to_model
---

# Refactorings

A refactoring changes the structure of a feature model and keeps its products. They are in
`flamapy.metamodels.fm_metamodel.transformations.refactorings`, and they **change the model they are
given**: make a copy first if you need the original.

| Class | What it removes |
|-------|-----------------|
| `MutexGroupRefactoring` | groups `[0..1]` |
| `CardinalityGroupRefactoring` | groups with other cardinalities, such as `[2..3]` |
| `MultipleGroupDecompositionRefactoring` | several groups under the same feature |
| `OrMandatoryRefactoring`, `XorMandatoryRefactoring` | or-groups and alternative groups with a mandatory feature |
| `FeatureCardinalityRefactoring` | features with cardinality |
| `PseudoComplexConstraintRefactoring` | constraints that are several requires or excludes together |
| `StrictComplexConstraintRefactoring` | the other complex constraints, with new abstract features and simple constraints |
| `RequiresConstraintRefactoring` | constraints `A => B` |
| `ExcludesConstraintRefactoring` | constraints `A => !B` |

## Requires and excludes

These two move the constraint into the tree: the products with `A` and the products without it go to two
branches of an alternative group. A feature that is needed in both branches is copied, and the copy gets a
new name, because a model cannot repeat names. `copies` tells which feature each copy stands for:

```python
import copy
from flamapy.core.discover import DiscoverMetamodels
from flamapy.metamodels.fm_metamodel.transformations.refactorings import RequiresConstraintRefactoring

dm = DiscoverMetamodels()
feature_model = dm.use_transformation_t2m("path/to/feature/model", "fm")

refactoring = RequiresConstraintRefactoring(copy.deepcopy(feature_model))
refactored = refactoring.transform()  # None if the model has no products
print(refactoring.copies)  # for example {'B_1': 'B'}
```

No product has a feature and its copy, so there is one product for each original one.

- Each constraint can double the size of the tree. More than 100,000 features raise a
  `RefactoringException`.
- A constraint between a copied feature and another one can become a complex constraint.
- Models with imports, features with cardinality, and constraints on the values or attributes of the
  features that change are rejected with a `RefactoringException`, and the model does not change.

## Force or remove a feature

`CommitmentFeature` keeps only the products with a feature, and `DeletionFeature` only the products without
it. They are not refactorings, since the products change. Both return `None` when no product is left:

```python
from flamapy.metamodels.fm_metamodel.transformations.refactorings import DeletionFeature

deletion = DeletionFeature(feature_model)
deletion.set_feature(feature_model.get_feature_by_name("A"))
without_a = deletion.transform()
```
