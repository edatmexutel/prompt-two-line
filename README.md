# prompt-two-line

Two-line Bash prompt: time on the first line, current directory on the second. Settings live in one YAML file.

## Quick start

```sh
git clone https://github.com/edatmexutel/prompt-two-line.git
cd prompt-two-line
./install.sh
exec bash
```

`install.sh` copies the prompt to `~/.local/share/bash-prompt` and appends a marked source block to `~/.bashrc`. Re-running it is safe.

## Controls

| Name | Default | Meaning |
| --- | --- | --- |
| `PROMPT_CONFIG_FILE` | `~/.config/bash-prompt/prompt.yml` | YAML settings file |
| `PROMPT_AUTO_ENABLE` | `1` | Enable prompt when sourced |
| `time_format` | `%H:%M` | `date` format for line one |
| `time_color` | `36` | ANSI color for time |
| `dir_color` | `34` | ANSI color for directory |
| `max_dir_length` | `40` | Truncate long paths with `...` |
| `show_status` | `true` | Show non-zero exit code beside time |

Config keys are top-level YAML. Unknown keys are ignored. Invalid colors and lengths fall back to defaults.

```yaml
time_format: '%H:%M'
time_color: '36'
dir_color: '34'
max_dir_length: 40
show_status: true
```

## Sample output

```text
14:06
~/src/prompt-two-line $ false
14:07 [1]
~/src/prompt-two-line $
```

The `[1]` appears only when `show_status: true` and the previous command failed.

## Tests

```sh
./tests/run_tests.sh
```

The harness uses temporary config files and checks defaults, YAML parsing, path truncation, and PS1 assembly. It does not touch your shell config.

## Exit codes

`install.sh` exits `0` after a successful install, `1` when a source file is missing, and `2` when the config directory cannot be created.
