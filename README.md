# pkg

**Fuzzy package finder & installer for Arch Linux.** One short command that puts [`yay`](https://github.com/Jguer/yay) and [`fzf`](https://github.com/junegunn/fzf) together: search the official repos and the AUR, preview the package, hit Enter, done. Works in **fish, bash, zsh** — or any shell that can run an executable.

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
- **Works in every shell.** One bash script — no functions to source, no shell-specific config, no `exec fish` required.
- **Instant preview.** The right pane shows the full `yay -Si` output before you commit.
- **Multi-select.** Press `Tab` to mark several packages and install them in one go.
- **AUR included.** With a query, `yay -Ssq` searches official repos *and* the AUR.
- **Zero config.** No daemon, no build step, no dependencies beyond `yay` and `fzf`.

## Requirements

| Requirement | Why | Install |
|---|---|---|
| **Arch Linux** (or an Arch-based distro) | `pacman` / AUR | — |
| **[`yay`](https://github.com/Jguer/yay)** | Package search & installation | `sudo pacman -S --needed base-devel git && git clone https://aur.archlinux.org/yay.git && cd yay && makepkg -si` |
| **[`fzf`](https://github.com/junegunn/fzf)** | The fuzzy finder | `sudo pacman -S fzf` |
| **bash** | Runs the `pkg` script | Preinstalled on Arch |

## Install

```bash
git clone https://github.com/nu-code-dev/pkg-tui.git
cd pkg-tui
chmod +x install.sh
./install.sh
```

This copies `pkg` to `~/.local/bin/`. If that directory is not on your `PATH`, the installer prints the one-liner for your shell:

```fish
# fish
fish_add_path ~/.local/bin
```

```bash
# bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
```

```zsh
# zsh
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
```

Prefer a system-wide install?

```bash
sudo ./install.sh --prefix /usr/local/bin
```

### Manual install

No installer needed — it is one executable:

```bash
install -m 755 pkg ~/.local/bin/pkg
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

By default the install runs `yay -S --needed --noconfirm`, so already-installed packages are skipped and a selected package installs without another prompt. Pass `-a` / `--ask` if you want to confirm the transaction or choose providers yourself.

## Uninstall

```bash
./install.sh --uninstall
```

or simply:

```bash
rm ~/.local/bin/pkg
```

## How it works

```bash
yay -Slq | fzf --preview 'yay -Si {1}'
```

Everything else is just argument parsing, dependency checks and a `yay -S` call. Because `pkg` is an executable and not a shell function, fish, bash and zsh all just run it — the shebang picks bash, so nothing has to be sourced in your `~/.config/fish/`, `~/.bashrc` or `~/.zshrc`.

## License

[MIT](LICENSE)
