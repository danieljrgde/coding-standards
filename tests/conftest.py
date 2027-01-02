"""Sends events to the plugin's hooks as Claude Code does, from a throwaway project. No model runs."""

import json
import os
import re
import subprocess
from collections.abc import Callable, Iterator, Mapping
from dataclasses import dataclass
from pathlib import Path

import pytest

PLUGIN = Path(__file__).parent.parent / "plugins" / "python"
EVENTS = json.loads((PLUGIN / "hooks" / "hooks.json").read_text())["hooks"]
PLAIN_TEXT_EVENTS = {"SessionStart", "UserPromptSubmit"}  # elsewhere, Claude sees only JSON


@dataclass(frozen=True)
class Answer:
    """What the hooks of one event answered."""

    to_claude: str = ""
    to_user: str = ""
    sent_back: bool = False  # Claude has to continue instead of finishing


class Session:
    """A Claude Code session in one project."""

    def __init__(self, project: Path, temporary: Path) -> None:
        self.project = project
        self._environment = {
            **os.environ,
            "CLAUDE_PLUGIN_ROOT": str(PLUGIN),
            "CLAUDE_PROJECT_DIR": str(project),
            "TMPDIR": str(temporary),
        }
        self._environment.pop("VIRTUAL_ENV", None)  # the one that runs these tests

    def start(self, source: str = "startup") -> Answer:
        return self._send("SessionStart", source=source)

    def prompt(self, text: str = "Go on") -> Answer:
        return self._send("UserPromptSubmit", prompt=text)

    def edit(self, path: str, text: str) -> Answer:
        """Write a file with the Edit tool."""
        self.write(path, text)
        return self._use_tool("Edit", file_path=str(self.project / path))

    def replace(self, path: str, old: str, new: str) -> Answer:
        """Change part of a file with the Edit tool."""
        text = (self.project / path).read_text()
        assert old in text
        return self.edit(path, text.replace(old, new))

    def load_skill(self, name: str) -> Answer:
        return self._use_tool("Skill", skill=name)

    def start_subagent(self, kind: str) -> Answer:
        return self._send("SubagentStart", subject=kind, agent_type=kind)

    def stop(self) -> Answer:
        return self._send("Stop")

    def write(self, path: str, text: str) -> None:
        """Write a file without any hook noticing, as the user or a script does."""
        target = self.project / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text)

    def read(self, path: str) -> str:
        return (self.project / path).read_text()

    def _use_tool(self, tool: str, **tool_input: str) -> Answer:
        return self._send("PostToolUse", subject=tool, tool_name=tool, tool_input=tool_input)

    def _send(self, event: str, *, subject: str = "", **fields: object) -> Answer:
        message = json.dumps({"session_id": "test", "hook_event_name": event, **fields})
        answers = [self._run(event, command, message) for command in _commands(event, subject)]
        return Answer(
            to_claude="\n".join(answer.to_claude for answer in answers if answer.to_claude),
            to_user="\n".join(answer.to_user for answer in answers if answer.to_user),
            sent_back=any(answer.sent_back for answer in answers),
        )

    def _run(self, event: str, command: list[str], message: str) -> Answer:
        result = subprocess.run(
            command,
            input=message,
            env=self._environment,
            capture_output=True,
            text=True,
            check=False,
            timeout=60,
        )
        if result.returncode == 2:
            return Answer(to_claude=result.stderr, sent_back=True)
        assert result.returncode == 0, f"{command[-1]} failed: {result.stderr}"
        assert result.stderr == "", f"{command[-1]} printed an error"
        if result.stdout.startswith("{"):
            output = json.loads(result.stdout)
            context = output.get("hookSpecificOutput", {}).get("additionalContext", "")
            return Answer(to_claude=context, to_user=output.get("systemMessage", ""))
        return Answer(to_claude=result.stdout if event in PLAIN_TEXT_EVENTS else "")


def _commands(event: str, subject: str) -> Iterator[list[str]]:
    for group in EVENTS[event]:
        if _matches(group.get("matcher", ""), subject):
            for hook in group["hooks"]:
                arguments = [
                    part.replace("${CLAUDE_PLUGIN_ROOT}", str(PLUGIN)) for part in hook["args"]
                ]
                yield [hook["command"], *arguments]


def _matches(matcher: str, subject: str) -> bool:
    """Plain names have to be equal. Anything else is a regular expression."""
    if re.fullmatch(r"[\w|]*", matcher):
        return not matcher or subject in matcher.split("|")
    return re.search(matcher, subject) is not None


@pytest.fixture
def open_project(tmp_path: Path) -> Callable[[Mapping[str, str]], Session]:
    """Return a function that creates a project from its files, and opens a session in it."""

    def create(files: Mapping[str, str]) -> Session:
        project, temporary = tmp_path / "project", tmp_path / "temporary"
        project.mkdir()
        temporary.mkdir()
        subprocess.run(["git", "init", "--quiet", project], check=True)
        session = Session(project, temporary)
        for path, text in files.items():
            session.write(path, text)
        return session

    return create
