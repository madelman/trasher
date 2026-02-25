# Trasher

`trasher` is a command-line tool written in Swift for macOS. Instead of permanently deleting files, `trasher` moves files and directories to Trash so they can be recovered later.

I built it after a painful mistake: while tinkering in the terminal, I used `rm` and deleted a full day of work that I had not committed yet. I decided I needed something to help save me from that kind of stupidity in the future.

## Build

```bash
make build
```

Built binary:

```bash
.derived-data/Build/Products/Release/Trasher
```

## Install

Install to `/usr/local/bin/trasher`:

```bash
make install
```

`make install` writes to `/usr/local/bin`, which is a system location and typically requires `sudo` (or equivalent permissions):

```bash
sudo make install
```

If needed, override install location:

```bash
make install PREFIX="$HOME/.local"
```

## Use As `rm` Replacement

Add this to your shell config (`~/.zshrc`):

```bash
alias rm='trasher'
```

Reload your shell:

```bash
source ~/.zshrc
```

## Usage

```bash
trasher [options] file ...
```

### Options

- `-r`, `-R`: recurse into directories (required for directory operands)
- `-v`: print each path after it is moved to Trash
- `-h`: show help and exit
- `-i`, `-I`, `-f`: accepted for compatibility; no effect
- `--`: stop option parsing

## Exit Codes

- `0`: success (or help shown)
- `1`: one or more operand failures
- `64`: usage/argument error

## Examples

```bash
# Trash files
trasher notes.txt photo.jpg

# Trash a directory recursively
trasher -r old_folder

# Verbose output
trasher -v report.pdf

# Trash a filename that starts with "-"
trasher -- -weird-name

# Show help
trasher -h
```
