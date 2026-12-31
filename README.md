# mojo-yaml 🔥

**YAML Lite parser for Mojo** - Native, zero-dependency YAML reader

[![License: Apache 2.0](https://img.shields.io/badge/License-Apache%202.0-yellow.svg)](https://www.apache.org/licenses/LICENSE-2.0)
[![Mojo](https://img.shields.io/badge/Mojo-🔥-orange)](https://www.modular.com/mojo)
[![Status](https://img.shields.io/badge/Status-v0.1.0%20Lite-brightgreen)](https://github.com/DataBooth/mojo-yaml)
[![Tests](https://img.shields.io/badge/Tests-91%2F91%20passing-brightgreen)](https://github.com/DataBooth/mojo-yaml)
[![CodeQL](https://github.com/DataBooth/mojo-yaml/workflows/CodeQL/badge.svg)](https://github.com/DataBooth/mojo-yaml/actions/workflows/codeql.yml)

Parse YAML configuration files in native Mojo with zero Python dependencies.

## Status: ✅ YAML Lite reader · Forge package `0.10.0` (Mojo 1.3)

This is a **working YAML Lite parser** covering ~80% of common YAML patterns.

**Current Capabilities:**
- ✅ Nested mappings and sequences
- ✅ Inline list-mappings: `- name: Alice\n  age: 30`  
- ✅ All scalar types (int, float, bool, null, string)
- ✅ Comments anywhere
- ✅ 91/91 tests passing (100%)
- ✅ Works with real configs (pre-commit, custom YAMLs)

**Limitations:** See [COMPATIBILITY.md](docs/COMPATIBILITY.md) for details

## Quick Start

```mojo
from yaml import parse

# Parse YAML string
var config = parse("""
server:
  host: localhost
  port: 8080
  debug: true
users:
  - name: Alice
    role: admin
  - name: Bob
    role: user
""")

# Access values with type-safe methods
var server = config.get("server")
print(server.get("host").as_string())   # localhost
print(server.get("port").as_int())      # 8080
print(server.get("debug").as_bool())    # True

# Navigate nested structures
var users = config.get("users")
var first_user = users.get_at(0)
print(first_user.get("name").as_string())  # Alice
print(first_user.get("role").as_string())  # admin
```

## Features

### ✅ Fully Supported

- **Nested Mappings**: Any depth, e.g., `server: {nested: {deep: value}}`
- **Nested Sequences**: Any depth, e.g., `- [- item]`
- **Inline List-Mappings**: `- name: value\n  key2: value2`
- **All Scalar Types**: `42`, `3.14`, `true`, `null`, `"string"`
- **Comments**: `# anywhere in file`
- **Mixed Structures**: Lists in dicts, dicts in lists

### ⚠️ Requires Quoting

- **Multi-word strings**: Must use `"Hello world"` not `Hello world`
- **Version numbers**: Must use `"1.0.0"` not `1.0.0`
- **Single-word strings work**: `host: localhost` ✅

### ❌ Not Supported (v0.1.0)

- **Flow style**: `[1, 2, 3]` or `{key: value}` → use block style
- **Empty values**: `key:` → use `key: null` or `key: ""`
- **Anchors/Aliases**: `&anchor`, `*reference`
- **Multi-document**: `---` separator
- **Literal/Folded**: `|`, `>`
- **Writing YAML**: Reader-only in v0.1.0

## Installation

### Option 1: Git Submodule (Recommended)

```bash
# Add as submodule
git submodule add https://github.com/databooth/mojo-yaml vendor/mojo-yaml

# Use in your code
mojo -I vendor/mojo-yaml/src your_app.mojo
```

### Option 2: Direct Copy

```bash
# Copy source files
cp -r mojo-yaml/src/yaml your-project/lib/yaml

# Use in your code  
mojo -I your-project/lib your_app.mojo
```

### Option 3: pixi / Mojo Forge (recommended)

```toml
channels = [
  "https://conda.modular.com/max",
  "conda-forge",
  "https://forge.mojolang.org",  # last on purpose
]
```

```bash
pixi add mojo-yaml
# from yaml import parse
```

Requires Mojo `>=1.3.0,<1.4.0`. Package: [mojo-yaml on Forge](https://prefix.dev/channels/mojo-forge/packages/mojo-yaml).

## Usage

### Basic Parsing

```mojo
from yaml import parse
from pathlib import Path

# From string
var config = parse("name: value")
print(config.get("name").as_string())  # value

# From file
var content = Path("config.yaml").read_text()
var data = parse(content)
```

### Type-Safe Access

```mojo
# Check type before accessing
if value.is_string():
    print(value.as_string())
elif value.is_int():
    print(value.as_int())

# Or handle errors
try:
    var num = value.as_int()
    print("Got number:", num)
except:
    print("Not a number")
```

### Working with Nested Data

```mojo
var yaml_str = """
config:
  database:
    host: localhost
    port: 5432
  servers:
    - name: web1
      ip: 192.168.1.10
    - name: web2
      ip: 192.168.1.11
"""

var data = parse(yaml_str)

# Navigate nested mappings
var config = data.get("config")
var db = config.get("database")
print(db.get("host").as_string())  # localhost
print(db.get("port").as_int())     # 5432

# Navigate sequences
var servers = config.get("servers")
for i in range(len(servers.sequence_value)):
    var server = servers.get_at(i)
    print(server.get("name").as_string())
    print(server.get("ip").as_string())
```

### Compatibility Tips

**✅ Do:**
```yaml
version: "1.0.0"           # Quote version numbers
description: "My app"      # Quote multi-word strings  
host: localhost            # Single words OK unquoted
list:
  - item1                  # Use block style
  - item2
```

**❌ Don't:**
```yaml
version: 1.0.0             # ❌ Multiple dots fail
description: My app        # ❌ Spaces in unquoted strings
list: [item1, item2]       # ❌ Flow style not supported  
key:                       # ❌ Empty values fail
```

## Examples

See `examples/` directory for working code:
- `quickstart.mojo` - Quick start from README
- `basic_usage.mojo` - Type-safe access patterns  
- `nested_data.mojo` - Navigate complex structures
- `read_file.mojo` - Reading YAML from disk

Run with: `pixi run example-quickstart` (or `example-all` for all)

Real-world YAML files in `fixtures/`:
- `yaml_lite_working.yaml` - Reference implementation
- `yaml_lite_example.yaml` - Comprehensive demo
- `pre_commit.yaml` - Actual pre-commit config

For detailed compatibility info, see [COMPATIBILITY.md](docs/COMPATIBILITY.md).

## Benchmarking

Compare mojo-yaml performance against Python's pyyaml:

```bash
pixi run benchmark-mojo     # Run mojo-yaml benchmarks
pixi run benchmark-python   # Run Python baseline
pixi run benchmark-all      # Run both and compare
```

### Performance Results

**Apple M1 Pro:**

| Test Case | mojo-yaml | Python pyyaml | Speedup |
|-----------|-----------|---------------|----------|
| Simple sequence (5 items) | 8 μs | 111 μs | **14x** |
| Simple mapping (5 pairs) | 9 μs | 185 μs | **21x** |
| Sequence of mappings (9 keys) | 19 μs | 367 μs | **19x** |
| Nested structure (2 levels) | 22 μs | 433 μs | **20x** |
| Large document (30+ values) | 60 μs | 1.1 ms | **18x** |
| Real-world config file | 133 μs | 1.2 ms | **9x** |

**Summary:** mojo-yaml is **9-21x faster** than Python's pyyaml for typical YAML Lite parsing tasks! 🚀

Detailed reports are saved to `benchmarks/reports/` after running benchmarks.

## Roadmap

**Shipped baseline — package line `0.10.0` (Mojo 1.3 + Mojo Forge):** install with `pixi add mojo-yaml` from [`https://forge.mojolang.org`](https://forge.mojolang.org) (list the Forge channel **last**). Import as `yaml`.
- Scope today: **YAML Lite** reader (~common configs); see [COMPATIBILITY.md](docs/COMPATIBILITY.md).
- Packaging notes: [ROADMAP.md](ROADMAP.md).

### Near term
- Clarify and keep **COMPATIBILITY.md** honest as the supported subset.
- Harden quoting / scalar edge cases that show up in real configs.
- Track Mojo ownership changes that affect Layout / boxing in the value tree.

### Later
- Selected YAML 1.1/1.2 features by demand (e.g. flow style, empty values) without pretending full-spec parity.
- Optional **writer** (`to_yaml`) once read-path stability is boring.
- Anchors/aliases and multi-document only if there is a clear user need (high complexity).

### Interop & perf
- Keep pyyaml benchmark comparisons in `benchmarks/` as a regression signal, not a full-spec claim.

### Maintenance (shared family practice)
- Keep Mojo `>=1.3.0,<1.4.0` and Pixi **≥ 0.87** for local/CI Forge builds (build-api v7).
- Prefer `actions/checkout@v5` in GitHub workflows.
- Release ritual: merge packaging to default branch → bind trusted publisher to `publish-forge.yml` → tag **only** from `origin/main` (tag must match `workspace.version`).
- After each tag, smoke-test a **live** Forge install (not only `file://`).
- Dual-publish to modular-community only if existing consumers still need it; Forge is the primary channel.
## Documentation

- [CHANGELOG.md](CHANGELOG.md) - Version history and changes
- [docs/planning/](docs/planning/) - Technical documentation and design docs
- [examples/](examples/) - Usage examples
- [benchmarks/](benchmarks/) - Performance benchmarks and reports

## Related Projects

- [mojo-toml](https://github.com/databooth/mojo-toml) - TOML 1.0 parser/writer for modern configs
- [mojo-ini](https://github.com/databooth/mojo-ini) - INI/ConfigParser for Mojo  
- [mojo-dotenv](https://github.com/databooth/mojo-dotenv) - Environment variable management

Together these provide comprehensive configuration file support for Mojo! 🎯

## Contributing

Contributions welcome! Please:
1. Follow existing code style (see mojo-toml for reference)
2. Add tests for new features
3. Update documentation
4. Australian or US English fine for docs, US spelling for code

## License

Apache 2.0 License - see [LICENSE](LICENSE) file for details

---

Open source project with initial development sponsored by [DataBooth](https://github.com/databooth) 🔥



