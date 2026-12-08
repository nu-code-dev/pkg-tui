# pkg

**Fuzzy package finder & installer for Arch Linux.** One short command that puts [`yay`](https://github.com/Jguer/yay) and [`fzf`](https://github.com/junegunn/fzf) together: search the official repos and the AUR, preview the package, hit Enter, done.

```console
$ pkg firefox
┌──────────────────────────────────────────────────────────────┐
│ pkg> firefox_                                                 │
│   1/3 ──────────────────────────────────────────────────────  │
│ > firefox                      120.0.1-1    extra           │
│   firefox-esr                  128.5.0-1    extra           │
│   firefox-nightly-bin          ...          AUR             │
│                                                              │
│            Repository      : extra                           │
│            Name            : firefox                         │
│            Version         : 120.0.1-1                       │
│            Description     : Standalone web browser from ... │
│            Download Size   : 71.82 MiB                       │
└──────────────────────────────────────────────────────────────┘
```

## Why another one?

- **Three letters.** `pkg` is quick to type and easy to remember.
- **Instant preview.** The right pane shows the full `yay -Si` output before you commit.
- **Multi-select.** Press `Tab` to mark several packages and install them in one go.
- **AUR included.** With a query, `yay -Ssq` searches official repos *and* the AUR.
- **Zero config.** A single fish function; no daemon, no build step, no dependencies beyond `yay` and `fzf`.

## Requirements

| Requirement | Why | Install |
|---|---|---|
| **Arch Linux** (or an Arch-based distro) | `pacman` / AUR | — |
| **[`yay`](https://github.com/Jguer/yay)** | Package search & installation | `sudo pacman -S --needed base-devel git && git clone https://aur.archlinux.org/yay.git && cd yay && makepkg -si` |
| **[`fzf`](https://github.com/junegunn/fzf)** | The fuzzy finder | `sudo pacman -S fzf` |
| **[`fish`](https://fishshell.com/)** | Shell that loads the function | `sudo pacman -S fish` |

## Install

```bash
git clone https://dev.tail3b9e4a.ts.net:3000/nu-code-dev/pkg-tui.git
cd pkg-tui
chmod +x install.sh
./install.sh
```

The installer copies `pkg.fish` to `${XDG_CONFIG_HOME:-~/.config}/fish/functions/` and warns about any missing dependency. Open a new shell (or run `exec fish`) and type:

```fish
pkg --help
```

### Manual install

No installer needed — it is one file:

```fish
mkdir -p ~/.config/fish/functions
cp pkg.fish ~/.config/fish/functions/
```

## Usage

```fish
pkg                 # browse every package in the sync repos
pkg firefox         # search official repos + AUR, then pick
pkg python nodejs   # search for several terms at once
pkg -a firefox      # let yay ask for confirmation instead of --noconfirm
```

| Key | Action |
|---|---|
| <kbd>Tab</kbd> | Mark / unmark multiple packages |
| <kbd>Enter</kbd> | Install the selection |
| <kbd>Ctrl</kbd>+<kbd>/</kbd> | Toggle the preview pane |
| <kbd>Esc</kbd> | Cancel |

By default the install runs `yay -S --needed --noconfirm`, so a selected package installs without another prompt. Pass `-a` / `--ask` if you want to confirm the transaction or choose providers yourself.

## Uninstall

```bash
./install.sh --uninstall
```

or simply:

```fish
rm ~/.config/fish/functions/pkg.fish
```

## How it works

```fish
yay -Slq | fzf --preview 'yay -Si {1}'
```

Everything else is just argument parsing, dependency checks and a `yay -S` call. The function is not on `PATH` — fish autoloads it from `~/.config/fish/functions/pkg.fish` the first time you run `pkg`.

## License

[MIT](LICENSE)
