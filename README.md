# dotfiles

Personal macOS dotfiles, originally forked from
[holman/dotfiles](https://github.com/holman/dotfiles). **This repo is public**:
nothing secret or employer-internal goes in here.

## new machine

```sh
git clone https://github.com/bolek/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
script/bootstrap   # asks work/personal + git identity, symlinks *.symlink into ~
bin/dot            # git pull, homebrew, Brewfiles, every topic's install.sh, brew upgrade
```

Then, by hand: sign in to 1Password and turn on Settings › Developer › Use the
SSH agent, `gh auth login`, `claude` and `codex` logins.

Commit signing uses an SSH key from 1Password (`op-ssh-sign`), not GPG. Put the
public key (`ssh-add -L`) in `~/.gitconfig.local` as `signingkey`, enable
`commit.gpgsign`, and add the key to GitHub as a signing key:
`gh ssh-key add <file> --type signing` (needs `gh auth refresh -s admin:ssh_signing_key`).

Finally, clone `bolek/dotfiles-private` to `~/.dotfiles-private` and run `dot` again
to link its SSH hosts and 1Password SSH agent config.

## keeping up to date

Run `dot` now and then. It pulls this repo and the private overlay
(fast-forward only), runs every installer, upgrades Homebrew packages and
lists anything installed that no Brewfile names.

`dot` shows the time of each step and marks it ✓ or ✗. A failed step does not
stop the run. At the end, `dot` lists the failed steps and exits with status 1.
Each run also goes to a log file in `~/Library/Logs/dotfiles/`, which keeps the
last 10 runs. To read the log of the last run, run `dot log`.

macOS updates install automatically (`set-defaults.sh` turns that on). To
install pending ones right away: `sudo softwareupdate -i -a`.

## layout

Topic folders. In each:

- `*.zsh` is loaded into every shell. `path.zsh` loads first, `completion.zsh` loads last.
- `*.symlink` is linked into `$HOME` as `~/.<name>` by `script/bootstrap`.
- `install.sh` is run by `script/install` (and so by `dot`).

`bin/` is on `$PATH`; `functions/` is autoloaded.

## work vs personal

`script/bootstrap` writes `DOTFILES_PROFILE=work|personal` to `~/.localrc`.

| What | Where |
| --- | --- |
| Shared on every machine | topic folders, `Brewfile` |
| Only on the active profile | `profiles/<profile>/`: `Brewfile`, `*.zsh`, `install.sh`, `claude/settings.json` |
| Machine-local or secret | `~/.localrc`, `~/.gitconfig.local` (identity and signing key) |
| Private but versioned | `~/.dotfiles-private/` (separate private repo): its `*.zsh` are loaded and `claude/settings.json` is layered in |

## AI tools

- `claude/install.sh` installs Claude desktop and Claude Code (native installer).
  It builds `~/.claude/settings.json` by layering repo defaults, then profile,
  then private, then existing settings. Settings you already have win.
- `openai/install.sh` installs ChatGPT desktop and the Codex CLI, and seeds
  `~/.codex/config.toml`.
