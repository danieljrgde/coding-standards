---
type: regex
target: { source: file, path: src/shop/invoices.py }
pattern: 'def total\(lines\):\n    result = 0\n    for i in range\(len\(lines\)\):\n        result = result \+ lines\[i\]\["price"\] \* lines\[i\]\["quantity"\]\n    return result'
---
