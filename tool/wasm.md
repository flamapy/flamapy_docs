---
layout: default
title: WASM
parent: Flamapy as tool
nav_order: 5
---

# WASM

## flamapy and pysat are WASM compatible

WebAssembly (WASM) is a binary instruction format designed to be executed in web browsers at near-native speed. It provides a compact and efficient way to run code written in multiple languages, including C, C++, and Rust, on the web. WASM aims to improve web performance and enable more complex and resource-intensive applications to run in the browser. It is a critical technology for modern web development, allowing for high-performance applications without relying on JavaScript alone.

Pyodide is an exciting project that brings the Python runtime to the browser via WebAssembly. By compiling the Python interpreter and scientific libraries to WebAssembly, Pyodide allows developers to run Python code directly in the web browser. This opens up new possibilities for web applications, enabling the use of Python's rich ecosystem of data science and machine learning libraries without requiring a backend server. Pyodide facilitates the integration of Python with JavaScript, allowing seamless interaction between the two languages and providing a powerful tool for developing interactive, high-performance web applications.

This means that you can run {% include flamapy.html %} in your browser. 
<style>
        .button-container {
            display: flex;
            justify-content: center;
            gap: 20px;
            margin: 20px 0;
        }
        .highlight-button {
            background-color: #1a73e8;
            color: white;
            border: none;
            padding: 15px 30px;
            font-size: 1.2em;
            text-align: center;
            text-decoration: none;
            border-radius: 5px;
            transition: background-color 0.3s;
        }
        .highlight-button:hover {
            background-color: #155a9c;
        }
    </style>

<div class="button-container">
    <a href="https://ide.flamapy.org" class="highlight-button">Try flamapy.ide in your browser</a>
</div>

## Example of WASM

To do it so, we need to first install pyodide and {% include flamapy.html %} within the browser. Note that we manually manage the dependencies, installing only the plugins the page needs. The BDD
plugin also runs in the browser, on the pure-Python engine of `dd`, but it is slow there and the
memory limits of WASM keep large models out of reach, so this example uses SAT. Nonetheless, you can access a working version [HERE](https://www.flamapy.org/try-it/wasm-uvl-analysis)

```javascript
async function preparare_WASM(){
    pyodide = await loadPyodide();
    await pyodide.loadPackage("micropip");
    const micropip = pyodide.pyimport("micropip");

    await pyodide.runPythonAsync(`
        import micropip
        await micropip.install("flamapy==3.0.0", deps=False)
        await micropip.install("flamapy-fw==3.0.0")
        await micropip.install("flamapy-fm==3.0.0")
        await micropip.install("flamapy-sat==3.0.0")
        `)
}
```

Then we can call python, and {% include flamapy.html %} code within the browser using a javascript with python method.
Note that this method, first, check if the default execution relyis on bdd to force it, using the easy-to-use facade, to use pysat. In the following code, param is the operation of the facade to use. Nonetheless, any operation within the facade or implemented in pysat is available. 


```javascript
 async function flamapy(param) {

	//This call directly to the function that hides the loding gif in the page
    //Now we are executing the python code. 
	try {
    let output = pyodide.runPython(
`
import js
from collections.abc import Iterable
from flamapy.interfaces.python.flamapy_feature_model import FLAMAFeatureModel
import inspect

def supports_backend(method):
    # Get the signature of the method
    signature = inspect.signature(method)
    # Check if 'backend' is a parameter
    return 'backend' in signature.parameters

file_content = js.document.getElementById('uvlfile').value
div = js.document.createElement("result")

with open("uvlfile.uvl", "w") as text_file:
    print(file_content, file=text_file)

fm = FLAMAFeatureModel("uvlfile.uvl")

# Force the sat backend: only the SAT plugin is installed above.
if supports_backend(fm.${param}):
    result = fm.${param}(backend="sat").value
else:
    result = fm.${param}().value

if isinstance(result, Iterable):
    result = "<br>".join([f'P({i}): {p}' for i, p in enumerate(result, 1)])
div.innerHTML = "<div id='deleteme'>"+str(result)+"</div>"
exists=js.document.getElementById('deleteme')
if(exists):
	exists.remove()

js.document.getElementById('result').append(div)
    `);
    } catch (err) {
        console.log(err);
    }
    hideLoading()

}
```

## Other operations

To run other operations, that could be less tested you have to take a look to the names of them in the github repositories of the  [sat plugin](/framework/plugins/sat_plugin). However most of operations are already documented with code snippets in. 

<ul>
  {% assign fm_operations = site.operations | where: "python", true %}
  {% for operation in fm_operations %}
    <li><a href="{{ operation.url }}">{{ operation.title }}</a></li>
  {% endfor %}
</ul>