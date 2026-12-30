# Imports

ruff sorts imports, removes unused ones, requires absolute paths and rejects `import *`.

## Import the module when the name is vague alone

**Don't**

```python
from json import loads
from shop.rates import load

rates = load(loads(text))
```

**Do this instead**

```python
import json

from shop import rates

current = rates.load(json.loads(text))
```

Import the name directly when it's clear on its own, as most classes are: `from shop.invoicing import Invoice`. Follow the usual form where there is one: `from pathlib import Path`, `import numpy as np`. Use `as` only for those, or to resolve a clash.

## Import lazily, not inside a function

Do this when a module is slow and rarely needed, or optional.

**Don't**

```python
def to_dataframe(rows: list[Row]) -> "pd.DataFrame":
    import pandas as pd

    return pd.DataFrame(rows)
```

**Do this instead**

```python
lazy import pandas as pd


def to_dataframe(rows: list[Row]) -> pd.DataFrame:
    return pd.DataFrame(rows)
```

A lazy import stays at the top of the file but loads on first use. A missing package then fails at first use, not at startup. If it's optional, declare it as an extra in `pyproject.toml`, and name that extra in the docstring of whatever needs it.

**Unless** importing the module does something you rely on, such as registering a plugin. Then import it normally.

### Before Python 3.15

`lazy` is a syntax error in older versions. If the project supports one, import inside the function that needs it, and say why:

```python
if TYPE_CHECKING:
    import pandas as pd


def to_dataframe(rows: list[Row]) -> "pd.DataFrame":
    import pandas as pd  # noqa: PLC0415 - slow to load, and most runs never need it

    return pd.DataFrame(rows)
```

## Fix a circular import by moving the shared part

Two modules that import each other are either one idea or missing a third.

**Don't**

```python
# orders.py
from shop.customers import Customer


# customers.py
def recent_orders(customer: Customer) -> list[Order]:
    from shop.orders import find_orders  # hides the circle

    return find_orders(customer.id)
```

**Do this instead**

```python
# orders.py is the only one that knows both
from shop.customers import Customer


def recent_orders(customer: Customer) -> list[Order]:
    return find_orders(customer.id)
```

Take the first that fits:

1. **Move the shared part** into the module that knows both, or into a third one that both import. This is the usual fix.
2. **Merge them,** if they always change together.
3. **Pass the value in** as an argument, so one module no longer needs the other.
4. **Import it lazily,** if neither module uses the other while it's loading. A base class, decorator or module-level call needs the real module immediately, so there it doesn't help.

A lazy import also replaces `if TYPE_CHECKING:`. Unlike that, it works for frameworks that read annotations at runtime.

## Keep `__init__.py` empty, or only re-export

**Don't**

```python
# shipping/__init__.py
CARRIERS = load_carriers()


def find_rate(weight_grams: int) -> Rate: ...
```

**Do this instead**

```python
# shipping/__init__.py
from shop.shipping.labels import print_label
from shop.shipping.rates import Rate, find_rate

__all__ = ["Rate", "find_rate", "print_label"]
```

Re-export when callers outside the package should ignore its inner files. Inside the package, import from the defining module, because going through `__init__.py` causes circular imports.
