# term-color-swatch

A small set of terminal color definitions for webhook and payload reading. The
palette lives in `colors.toml`; `colors.bash` turns it into ANSI helpers you can
source from `.bashrc`, and `scripts/swatch.sh` prints a quick test sheet.

## Quick start

```sh
git clone https://github.com/imeyaisxerika/term-color-swatch.git
cd term-color-swatch
source ./colors.bash
./scripts/swatch.sh
```

Add the helper to your shell startup file when the palette looks right:

```sh
echo 'source "$HOME/term-color-swatch/colors.bash"' >> ~/.bashrc
```

## Usage

```sh
./scripts/swatch.sh --columns 2
```

`swatch.sh` reads `colors.toml` from the repository root by default. Use
`--config` to point at another palette, or `--no-color` when you only want the
color indexes.

### Flags and environment

| Flag | Environment | Default | Meaning |
| --- | --- | --- | --- |
| `--config PATH` | `TC_CONFIG` | `./colors.toml` | Palette file to read |
| `--columns N` | `TC_COLUMNS` | `4` | Swatches per row, 1 through 8 |
| `--no-color` | `NO_COLOR` | off | Print names and indexes without ANSI |
| `-h`, `--help` | none | none | Show usage and exit |

Exit codes: `0` success, `1` missing or unreadable config, `2` bad arguments.

## Sample output

```text
$ ./scripts/swatch.sh --columns 3 --no-color
prompt     39  ####    command    81  ####    path      114  ####
success    84  ####    warning   214  ####    error     203  ####
muted     245  ####    accent    177  ####
POST /hooks/github
  event: pull_request
  action: opened
```

The sample payload line comes from `tc_demo_payload` in `colors.bash`. It is
there to show the colors against realistic webhook text, not to call a network
service.

## Tests

```sh
./tests/run.sh
```

The test runner validates the TOML with Python's standard library, checks shell
syntax, and confirms that `--no-color` output still includes the palette names.
