# Improving existing code

Rules applied line by line leave a poor structure in place, neatly formatted. Look at the whole first, decide what should exist, and only then edit.

## See what's there

List every class with its parents, then count who uses each one:

```bash
grep -rnE '^class ' src
grep -rnw 'ClassName' src tests README.md
```

Read the README and the entry point too. They say what the project is for, and which classes are meant to be extended.

## Give every class a verdict

Ask what would get worse if the class were gone. If the answer is "nothing", remove it.

| What you find | Verdict |
|---|---|
| No code creates it, checks for it or calls something only it has | Remove it |
| Empty, and exists only to label its children | Remove it, unless code branches on the label. Then consider a field |
| Several children with the same body | Move the body to the parent, or merge the children into one class |
| Children that differ only in a value | One class with a field |
| An enum with one member per subclass | Keep one of the two. The class already says which kind it is |
| One method and no state | A function |
| Two groups of methods that use different fields | Two classes |
| Only forwards to another object | Remove it, unless it hides something callers shouldn't see |
| Its rules live in the code that uses it | Move them onto it |
| None of these | Keep it, and don't touch it for the sake of change |

**Don't**

```python
class Vehicle(ABC):
    @abstractmethod
    def wheel_count(self) -> int: ...


class RoadVehicle(Vehicle, ABC): ...  # nothing ever asks for a RoadVehicle


class Car(RoadVehicle):
    def wheel_count(self) -> int:
        return 4


class Van(RoadVehicle):
    def wheel_count(self) -> int:
        return 4
```

**Do this instead**

```python
class VehicleKind(Enum):
    CAR = "car"
    VAN = "van"


@dataclass(frozen=True)
class Vehicle:
    kind: VehicleKind
    wheel_count: int = 4
```

**Unless** it's there for the users of a library, to subclass or to read. The project's own code can't show that, so look for other signs: it's exported, documented, or used only in tests. Then ask before removing it, together with your other questions.

## Look for the classes that are missing

Removing is half of the work. Code also gets simpler when an idea it keeps handling gets a name.

| What you find | Add |
|---|---|
| Tuples read by position in several places: `row[0]`, `for _, amount in sales` | A frozen dataclass. If every reader skips the same position, ask whether anyone needs it |
| Several dicts with the same keys | One dict of a dataclass |
| Attributes that share a prefix: `retry_count`, `retry_delay`, `retry_limit` | A class for the prefix |
| Several functions that take the same first argument and change it | A class with those methods |
| The same `if` on a type or enum in several functions | A method on that type, or a property on the enum |
| A number with rules, checked in several places | A small type that checks itself |

**Don't**

```python
if entry.kind is EntryKind.DEBIT:
    balance -= entry.amount
else:
    balance += entry.amount  # the same branch is in four other functions
```

**Do this instead**

```python
class EntryKind(Enum):
    DEBIT = "debit"
    CREDIT = "credit"

    @property
    def sign(self) -> int:
        match self:
            case EntryKind.DEBIT:
                return -1
            case EntryKind.CREDIT:
                return 1


balance += entry.kind.sign * entry.amount
```

## Carry each decision through

- **Apply it everywhere.** A new type used in one of five places is a sixth way of doing it.
- **Remove what it replaces:** the old class, its exports, its tests, its mentions in the docs.
- **Simplify what's left.** Removing a layer often leaves functions that only forward. See [simplifying.md](simplifying.md).
- **Name the result again.** A class that lost half its work rarely deserves its old name.

Before the first edit, record what the program produces for a realistic input, and compare it at the end. Tests often miss what a large change breaks. Work in the small steps that `refactoring.md` in the `organization` skill describes.

## Judge the result

The change is an improvement if a newcomer has fewer things to learn, or if the next likely change touches fewer places. Name that change, such as "adding an order type". If you can't, undo it. Fewer lines alone prove nothing.

In your reply, list what you removed, added, merged and kept, with a reason of one line each.
