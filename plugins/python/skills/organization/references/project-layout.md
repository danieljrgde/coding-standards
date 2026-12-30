# Project layout

## Pick the size that fits

| You're writing | Layout |
|---|---|
| One script | A single file, with its dependencies declared inline by `uv add --script` |
| Anything with tests, several modules or a release | A package under `src/`, created by `uv init --package` |
| A project whose framework prescribes a layout | The framework's |

A package looks like this:

```text
project/
├── pyproject.toml
├── uv.lock
├── README.md
├── src/
│   └── shop/
│       ├── __init__.py
│       ├── __main__.py      starts the program
│       ├── settings.py      reads configuration
│       ├── invoicing.py
│       ├── shipping/        an idea that outgrew one file
│       │   ├── __init__.py
│       │   ├── labels.py
│       │   └── rates.py
│       └── utils/           code that isn't about shops
│           ├── __init__.py
│           ├── text.py
│           └── timing.py
├── tests/
│   ├── test_invoicing.py
│   └── shipping/
│       └── test_rates.py
└── scripts/                 one-off tasks nothing imports
```

`src/` makes tests run against the installed package, so packaging mistakes show up early.

## Group by idea, not by kind

**Don't**

```text
shop/
├── models/       invoice.py, shipment.py
├── services/     invoice.py, shipment.py
└── exceptions/   invoice.py, shipment.py
```

**Do this instead**

```text
shop/
├── invoicing.py  the invoice class, its calculations and its errors
└── shipping.py
```

**Why:** a change to invoices then touches one file, not three folders.

**Unless** the framework expects those folders.

## Where common things go

| Code | Place |
|---|---|
| A constant, type or exception used by one module | That module |
| One shared by several modules in a package | The module that owns the idea, imported by the rest |
| A general function, such as a timer or a retry | `utils/`, in a module named after its topic, see [shared-code.md](shared-code.md) |
| The base exception of a library | `errors.py` |
| Reading environment variables and config files | One `settings.py`, and nowhere else |
| Starting the program | `__main__.py` or the framework's entry point, kept thin |
| Test helpers and fixtures | The nearest `conftest.py` |
| Data files the package needs | Inside the package, read with `importlib.resources` |

## Point dependencies one way

Entry points import features, and features import shared basics. Never the reverse.

**Don't**

```python
# utils/text.py
from shop.invoicing import Invoice  # a basic module now needs a feature
```

**Do this instead**

```python
# invoicing.py
from shop.utils.text import truncate
```

`utils/` is at the bottom and imports nothing from the project. A feature that needs to know about the command line is also in the wrong place.

## Split a module when it holds two ideas

Split when you can name both ideas, or when people changing one half never need the other. Length is only a hint: past about 500 lines, look for a second idea.

**Don't**

```text
invoicing.py
invoicing_helpers.py    named after a part of the first
invoicing_helpers2.py
```

**Do this instead**

```text
invoicing.py
late_fees.py            an idea of its own
```

Don't split when the pieces would import from each other.

## Turn a module into a package when it needs several modules

Turn `shipping.py` into `shipping/`, and re-export its public names from `shipping/__init__.py`, so callers don't change.

Avoid folders with a single module, except `utils/`, and nesting deeper than two levels below the main package.

## Don't reuse a standard library name

A module called `logging.py`, `types.py` or `email.py` confuses readers, and breaks imports when the file is run directly or sits at the top level. Use a more precise name, such as `audit_log.py`.

## Mirror the source in tests

`src/shop/shipping/rates.py` is tested by `tests/shipping/test_rates.py`. For how to write the tests, see the `testing` skill.
