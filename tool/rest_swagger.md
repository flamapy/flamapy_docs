---
layout: default
title: REST / SWAGGER
parent: Flamapy as tool
nav_order: 4
---

# REST / SWAGGER

## Using the flamapy-rest plugin

REST (Representational State Transfer) is an architectural style for designing networked applications. It relies on a stateless, client-server communication protocol, usually HTTP. RESTful services allow resources, identified by URIs (Uniform Resource Identifiers), to be manipulated using a standard set of HTTP methods such as GET, POST, PUT, DELETE. This approach simplifies interactions between clients and servers, making it easier to build scalable and flexible web services.

Swagger, now part of the OpenAPI Initiative, is a powerful toolset for developing and documenting RESTful APIs. It provides a standard way to describe the structure of your APIs, enabling both humans and computers to understand the capabilities of the service without direct access to the source code or documentation. Swagger includes an intuitive user interface that allows developers to interact with the API endpoints, try out various requests, and visualize responses. This makes it an invaluable resource for both creating and consuming APIs, ensuring consistency, and improving the overall developer experience.

{% include flamapy.html %} offers a package that enable REST/SWAGGER access to the {% include flamapy.html %} facade. To use it, it is mandatoy to install this plugin appart. Take into account that it will add several dependencies. 

The server's entry point (`app.py`) lives in the repository, so clone it, install the package
(`flamapy-rest` 3.0.0, which brings flamapy 3.0.0) and run the server from there:

```bash
git clone https://github.com/flamapy/flamapy_rest.git && cd flamapy_rest
pip install flamapy-rest
gunicorn --bind 0.0.0.0:8000 app:app
```

The easiest way is the published Docker image, which has everything installed:

```bash
docker run --rm -p 8000:8000 flamapy/flamapy-rest:v3.0.0
```

Also a working version is available on onRender [HERE](https://flamapy-rest.onrender.com)

## The same operations as the Python facade

Every operation of the [Python facade](/tool/python_facade) is a `POST` endpoint under
`/api/v1/operations/<operation>`, with the same parameters as the Python method sent as
multipart form fields: the model as the `model` file, files for the parameters that take a
path (`configuration`, `test_case`, `partial_configuration`), JSON text for the structured ones (`objectives`,
`configurations`), plain values for the rest. The one exception is the feature name, which is sent
as the `feature` field. The operations that return a feature model
(`generate_random_feature_model`, which needs no upload, and `generate_random_attribute`)
answer with a JSON string that holds the model in UVL.

```bash
curl -X POST http://localhost:8000/api/v1/operations/configurations_number \
  -F "model=@valid_model.uvl"
```

### Choosing the backend over REST

Without a `backend` field, the [query planner](/tool/choosing_backend) chooses among the exact
implementations. The field works like the Python argument: the name of a backend, or `auto`.
Name an approximate backend to use it. `allow_partial_model=true` lets a named backend that does not
support the whole model analyse the part it supports. A
[malformed model](/tool/choosing_backend#malformed-models) answers `400` with the reason;
`allow_malformed_model=true` analyses it anyway.

The response body is the bare value of the envelope the facade returns, and the rest of the envelope
comes back in headers: `X-Flamapy-Plugin`, `X-Flamapy-Backend`, `X-Flamapy-Exact`,
`X-Flamapy-Planner` (the planner's choice and reasons, or `explicit`), `X-Flamapy-Wall-Time`,
`X-Flamapy-Model-Hash` and `X-Flamapy-Artifact-Cache`. When the result is not exact,
`X-Flamapy-Caveats` is a JSON list with the reasons.

```bash
curl -i -X POST http://localhost:8000/api/v1/operations/configurations_number \
  -F "model=@valid_model.uvl"
# X-Flamapy-Backend: bdd
# X-Flamapy-Planner: auto: bdd: estimated 20 ms (transformation 19, operation 1)
# 816
```

`POST /api/v1/operations/<operation>/plan` returns the planner's decision without running the
operation (the facade's `plan()`). A call that cannot run (an unknown backend, invalid inputs,
or no installed plugin able to answer exactly on the model) answers `422` with the reason (`404` in
2.x). An unexpected error inside a plugin answers `500`. Setting `FLAMAPY_BACKEND` in the server's
environment fixes the backend of every call that does not name one.

## Swagger operations

Currently the SWAGGER documents the following operations

<ul>
  {% assign fm_operations = site.operations | where: "rest", true %}
  {% for operation in fm_operations %}
    <li><a href="{{ operation.url }}">{{ operation.title }}</a></li>
  {% endfor %}
</ul>