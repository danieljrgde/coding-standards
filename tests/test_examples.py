"""The code under "Do this instead" in the skills passes the ruff rules that the plugin sets up."""

import json
import re
import subprocess
from pathlib import Path

import pytest

SKILLS = Path(__file__).parent.parent / "plugins" / "python" / "skills"
STANDARD = SKILLS / "setup" / "assets" / "pyproject.toml"

# The examples leave out their imports and classes, and some are the inside of a function. One is for
# Python versions that still need quotes around some annotations (UP037).
NOT_A_WHOLE_PROGRAM = "ANN001,B018,E401,E402,F401,F704,F706,F811,F821,I001,PLE1142,UP037"
IMPORTS = """\
import asyncio, hashlib, hmac, httpx, json, logging, os, random, re, secrets, sqlite3, subprocess, sys
import time, tracemalloc
from abc import ABC, abstractmethod
from collections.abc import Callable, Generator, Iterable, Iterator, Mapping, Sequence
from concurrent.futures import ThreadPoolExecutor
from contextlib import closing, contextmanager
from dataclasses import asdict, dataclass, field
from datetime import UTC, date, datetime, timedelta
from decimal import ROUND_HALF_UP, Decimal
from enum import Enum, StrEnum
from functools import cache, wraps
from pathlib import Path
from typing import TYPE_CHECKING, Any, NewType, Protocol, Self, TypedDict
from unittest.mock import create_autospec
from urllib.request import urlopen
from uuid import uuid4
from zoneinfo import ZoneInfo

import pytest

logger = logging.getLogger(__name__)
"""


def _good_examples():
    """Find the examples that Claude should copy, each as its place and its code."""
    for page in sorted(SKILLS.rglob("*.md")):
        is_good = True
        for block in re.finditer(
            r"^\*\*(?P<label>Don't|Do this instead)|^```python\n(?P<code>.*?)^```",
            page.read_text(),
            re.MULTILINE | re.DOTALL,
        ):
            if block["label"]:
                is_good = block["label"] != "Don't"
                continue
            line = page.read_text()[: block.start()].count("\n") + 2
            code = re.sub(r"(?ms)^# Don't\n.*?^# Do this instead\n", "", block["code"])
            if is_good:
                yield f"{page.relative_to(SKILLS)}:{line}", code


EXAMPLES = dict(_good_examples())


@pytest.fixture(scope="session")
def findings(tmp_path_factory):
    """Check all examples in one run, and return what ruff found in each."""
    folder = tmp_path_factory.mktemp("examples")
    places = {}
    for number, (place, code) in enumerate(EXAMPLES.items()):
        prefix = "test_" if "def test_" in code or place.startswith("testing/") else "example_"
        file = folder / f"{prefix}{number}.py"
        file.write_text(IMPORTS + code)
        places[file.name] = place
    result = subprocess.run(
        [
            *("uvx", "--quiet", "ruff", "check", "--no-cache", "--output-format=json"),
            *("--target-version=py315", "--config", STANDARD),
            *("--extend-ignore", NOT_A_WHOLE_PROGRAM),
            folder,
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode in {0, 1}, result.stderr
    found = {}
    for finding in json.loads(result.stdout):
        place = places[Path(finding["filename"]).name]
        found.setdefault(place, []).append(f"{finding['code']} {finding['message']}")
    return found


def test_the_examples_are_found():
    assert len(EXAMPLES) > 100


KNOWN_FAILURE = pytest.mark.xfail(
    strict=True, reason="S310 rejects urlopen with a variable address"
)


@pytest.mark.parametrize(
    "place",
    [
        pytest.param(place, marks=KNOWN_FAILURE if "urlopen(" in code else ())
        for place, code in EXAMPLES.items()
    ],
)
def test_a_recommended_example_passes_the_standard(place, findings):
    assert findings.get(place, []) == []
