"""The hooks' behavior, event by event."""

import os
import subprocess
import time

import pytest

STANDARDS = "# Python standards"
PYPROJECT = '[project]\nname = "shop"\nversion = "0.1.0"\nrequires-python = ">=3.13"\n'
BILLING = """\
def late_fee(amount: int, days: int) -> int:
    return amount * days


def _rounded(value: float) -> int:
    return round(value)
"""
REFUND = """\
def refund(total: int) -> int:
    return -total


"""
HIDDEN_FAILURE = """\
def read(path):
    try:
        return path.read_text()
    except Exception:
        return ""
"""


@pytest.fixture
def shop(open_project):
    """A small Python project that passes every check."""
    return open_project({"pyproject.toml": PYPROJECT, "src/shop/billing.py": BILLING})


@pytest.fixture
def documented_shop(open_project):
    return open_project(
        {
            "pyproject.toml": PYPROJECT,
            "src/shop/billing.py": BILLING,
            "README.md": "# Shop\n\nUse `late_fee` for late payments.\n",
        }
    )


# --- LOADING THE STANDARDS ---


def test_a_python_project_gets_the_standards_at_the_start(shop):
    assert STANDARDS in shop.start().to_claude


def test_another_project_gets_them_when_the_user_mentions_python(open_project):
    session = open_project({"main.go": "package main\n"})

    assert session.start().to_claude == ""
    assert session.prompt("Rename the photos by date").to_claude == ""
    assert STANDARDS in session.prompt("Do it in Python").to_claude


def test_the_first_python_file_brings_the_standards_once(open_project):
    session = open_project({"main.go": "package main\n"})
    session.start()
    session.prompt("Write a small script that renames my photos by date")

    first = session.edit("rename.py", BILLING)
    second = session.edit("resize.py", BILLING)

    assert STANDARDS in first.to_claude
    assert second.to_claude == ""
    assert session.prompt().to_claude == ""


def test_a_subagent_gets_the_standards_unless_it_only_explores(shop):
    shop.start()

    assert STANDARDS in shop.start_subagent("general-purpose").to_claude
    assert shop.start_subagent("Explore").to_claude == ""


# --- REMINDING CLAUDE OF THE SKILLS ---


def test_a_new_function_asks_for_the_design_skill_once_per_message(shop):
    shop.start()
    shop.prompt()

    first = shop.edit("src/shop/billing.py", REFUND + BILLING)
    second = shop.edit("src/shop/billing.py", REFUND.replace("refund", "credit") + BILLING)

    assert "python:design" in first.to_claude
    assert second.to_claude == ""


def test_a_loaded_skill_is_not_asked_for(shop):
    shop.start()
    shop.prompt()
    shop.load_skill("python:design")

    answer = shop.edit("src/shop/billing.py", REFUND + BILLING)

    assert answer.to_claude == ""


def test_an_edit_inside_a_function_asks_for_no_skill(shop):
    shop.start()
    shop.prompt()

    assert shop.replace("src/shop/billing.py", "amount * days", "days * amount").to_claude == ""


# --- FORMATTING ---


def test_an_edited_file_is_formatted(shop):
    shop.prompt()

    shop.replace("src/shop/billing.py", "amount * days", "amount*days")

    assert shop.read("src/shop/billing.py") == BILLING


def test_a_file_that_was_not_formatted_before_is_left_alone(open_project):
    session = open_project({"pyproject.toml": PYPROJECT, "old.py": "x = {  'a':1 }\n"})
    session.prompt()

    session.replace("old.py", "1", "2")

    assert session.read("old.py") == "x = {  'a':2 }\n"


# --- CHECKING BEFORE CLAUDE FINISHES ---


def test_nothing_is_checked_when_nothing_changed(open_project):
    session = open_project({"pyproject.toml": PYPROJECT, "old.py": HIDDEN_FAILURE})
    session.prompt()

    assert not session.stop().sent_back


def test_only_new_problems_are_reported(open_project):
    session = open_project({"pyproject.toml": PYPROJECT, "old.py": HIDDEN_FAILURE})
    session.prompt()

    session.edit("old.py", HIDDEN_FAILURE + '\n\ndef answer() -> str:\n    return "a" + 1\n')
    answer = session.stop()

    assert answer.sent_back
    assert "unsupported-operator" in answer.to_claude
    assert "blind exception" not in answer.to_claude


def test_old_problems_stay_old_when_the_file_moves(open_project):
    session = open_project({"pyproject.toml": PYPROJECT, "old.py": HIDDEN_FAILURE})
    session.prompt()

    session.write("new.py", session.read("old.py"))
    (session.project / "old.py").unlink()

    assert not session.stop().sent_back


def test_claude_is_sent_back_twice_and_then_the_user_sees_the_rest(shop):
    shop.prompt()
    shop.edit("src/shop/reading.py", HIDDEN_FAILURE)

    first, second, third = shop.stop(), shop.stop(), shop.stop()

    assert first.sent_back
    assert second.sent_back
    assert not third.sent_back
    assert "blind exception" in third.to_user


def test_correct_library_code_passes_without_an_environment(shop):
    shop.prompt()

    shop.edit(
        "src/shop/rates.py",
        "import httpx\n\n\ndef page(url: str) -> str:\n    return httpx.get(url, timeout=10).text\n",
    )

    assert not shop.stop().sent_back


def test_type_errors_are_reported_without_an_environment(shop):
    shop.prompt()

    shop.edit("src/shop/sizes.py", "def size(text: str) -> str:\n    return len(text)\n")

    assert "expected `str`, found `int`" in shop.stop().to_claude


def test_an_old_ruff_in_the_project_does_not_hide_problems(shop):
    subprocess.run(["uv", "venv", "--quiet", shop.project / ".venv"], check=True)
    old_ruff = shop.project / ".venv" / "bin" / "ruff"
    old_ruff.write_text("#!/bin/sh\necho 'ruff failed: unknown rule' >&2\nexit 2\n")
    old_ruff.chmod(0o755)
    shop.prompt()

    shop.edit("src/shop/reading.py", HIDDEN_FAILURE)
    answer = shop.stop()

    assert "blind exception" in answer.to_claude
    assert "not formatted" not in answer.to_claude


def test_the_ruff_settings_of_the_project_win(open_project):
    session = open_project({"pyproject.toml": PYPROJECT + '\n[tool.ruff.lint]\nselect = ["F"]\n'})
    session.prompt()

    session.edit("reading.py", "import os\n\n\n" + HIDDEN_FAILURE)
    answer = session.stop()

    assert "`os` imported but unused" in answer.to_claude
    assert "blind exception" not in answer.to_claude


# --- QUESTIONING WEAKER CHECKS ---

TEST_BILLING = """\
from shop.billing import late_fee


def test_late_fee_grows_each_day():
    assert late_fee(2, 3) == 6
"""


@pytest.mark.parametrize(
    ("old", "new", "expected"),
    [
        pytest.param(
            "== 6\n", "== 6  # noqa: PLR2004\n", "weaker check: # noqa: PLR2004", id="suppression"
        ),
        pytest.param(
            "from shop.billing import late_fee\n\n\n",
            "import pytest\nfrom shop.billing import late_fee\n\n\n@pytest.mark.skip\n",
            "weaker check: pytest.mark.skip",
            id="skipped test",
        ),
        pytest.param(
            "test_late_fee_grows_each_day",
            "check_late_fee",
            "removed or renamed test: test_late_fee_grows_each_day",
            id="removed test",
        ),
    ],
)
def test_a_weaker_check_is_questioned(open_project, old, new, expected):
    session = open_project(
        {
            "pyproject.toml": PYPROJECT,
            "src/shop/billing.py": BILLING,
            "tests/test_billing.py": TEST_BILLING,
        }
    )
    session.prompt()

    session.replace("tests/test_billing.py", old, new)

    assert expected in session.stop().to_claude


def test_changed_settings_are_questioned(open_project):
    settings = PYPROJECT + '\n[tool.ruff.lint]\nselect = ["F", "B"]\n'
    session = open_project({"pyproject.toml": settings, "billing.py": BILLING})
    session.prompt()

    session.replace("pyproject.toml", '"F", "B"', '"F"')

    assert "changed the settings of ruff" in session.stop().to_claude


# --- ASKING ABOUT THE DOCUMENTATION ---


@pytest.mark.parametrize(
    ("old", "new"),
    [
        pytest.param("round(value)", "round(value + 1)", id="inside a private function"),
        pytest.param(
            "def late_fee", "def _" + REFUND[4:] + "def late_fee", id="new private function"
        ),
    ],
)
def test_the_documentation_is_not_mentioned_after_a_private_change(documented_shop, old, new):
    documented_shop.prompt()

    documented_shop.replace("src/shop/billing.py", old, new)

    assert not documented_shop.stop().sent_back


def test_a_page_that_names_the_changed_function_is_listed_once(documented_shop):
    documented_shop.prompt()

    documented_shop.replace("src/shop/billing.py", "amount * days", "amount * days * 2")
    first, second = documented_shop.stop(), documented_shop.stop()

    assert "- README.md" in first.to_claude
    assert not second.sent_back


@pytest.mark.parametrize(
    ("old", "new"),
    [
        pytest.param("days: int)", "days: int, limit: int = 9)", id="parameter"),
        pytest.param("def late_fee", REFUND + "def late_fee", id="function"),
    ],
)
def test_a_new_public_name_asks_whether_to_document_it(open_project, old, new):
    session = open_project(
        {"pyproject.toml": PYPROJECT, "billing.py": BILLING, "README.md": "# Shop\n"}
    )
    session.prompt()

    session.replace("billing.py", old, new)

    assert "the documentation didn't" in session.stop().to_claude


def test_a_name_that_is_gone_but_still_documented_is_reported(documented_shop):
    documented_shop.prompt()

    documented_shop.replace("src/shop/billing.py", "late_fee", "overdue_fee")

    assert "README.md:3: late_fee" in documented_shop.stop().to_claude


def test_edited_documentation_is_not_asked_about(documented_shop):
    documented_shop.prompt()

    documented_shop.replace("src/shop/billing.py", "amount * days", "amount * days * 2")
    documented_shop.write("README.md", "# Shop\n\n`late_fee` counts each day twice.\n")
    later = time.time() + 5  # some shells compare file times in whole seconds
    os.utime(documented_shop.project / "README.md", (later, later))

    assert not documented_shop.stop().sent_back
