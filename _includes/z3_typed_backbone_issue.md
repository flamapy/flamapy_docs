{: .important }
> **Known issue in 2.9 with the Z3 backend.** On models with numbers or strings (typed features or
> attributes), the core and dead features computed with Z3 can be incomplete: some features that
> are core or dead may be missing from the result. Boolean models and the other backends are not
> affected by this problem.
>
> It is fixed in **3.0.0.dev1**. If you analyze typed models with Z3, move to that version as soon
> as it is published on [PyPI](https://pypi.org/project/flamapy/#history) (3.0.0.dev0 still has the
> problem):
> ```
> pip install "flamapy>=3.0.0.dev1"
> ```
