# dotfiles

Personal macOS dotfiles, originally forked from
[holman/dotfiles](https://github.com/holman/dotfiles). **This repo is public**:
nothing secret or employer-internal goes in here.

## new machine

### 1. prepare macOS

1. Install all macOS updates, then restart.
2. Turn on FileVault in **System Settings** › **Privacy & Security**. The scripts only show a warning when it is off.
3. Install the Xcode Command Line Tools. Git does not work until you do this.

   ```sh
   xcode-select --install
   ```

### 2. bootstrap

```sh
git clone https://github.com/bolek/dotfiles.git ~/.dotfiles
~/.dotfiles/script/bootstrap
```

`script/bootstrap` asks for three things:

- The profile: work or personal. It writes `DOTFILES_PROFILE` to `~/.localrc`.
- The git name and email for this machine. On a work machine, use the work email.
- Your password, for the `sudo` commands in `macos/set-defaults.sh`.

Then it runs `dot`, which installs Homebrew, both Brewfiles and every
`install.sh`. On a new machine this takes a long time. If a download fails,
run `dot` again. It is safe to run more than one time. When it is done, open a
new terminal window.

### 3. sign in

1. Sign in to 1Password.
2. In 1Password, turn on **Settings** › **Developer** › **Use the SSH agent**.
3. Make sure that the agent shows your keys: `ssh-add -l`.
4. Log in to GitHub: `gh auth login`.
5. Log in to Claude Code (`claude`) and to Codex (`codex login`).

### 4. private overlay

1. Clone the private repo:

   ```sh
   git clone https://github.com/bolek/dotfiles-private.git ~/.dotfiles-private
   ```

2. Run `dot` again. It links the private SSH hosts and the 1Password
   `agent.toml`, and merges the private Claude Code settings.

### 5. commit signing

Git signs each commit with an SSH key from 1Password (`op-ssh-sign`), not GPG.
Use one key for each 1Password account: a work key on a work machine and a
personal key on a personal machine. Then a lost work account does not affect
your personal commits.

1. In 1Password, create an SSH key (Ed25519) in a vault that `agent.toml` lists.
2. In `~/.gitconfig.local`, set `signingkey` to the full public key from `ssh-add -L`.
   Keep the `ssh-ed25519 ` prefix, or git reads the value as a file path.
3. In the same file, uncomment `[commit]` and `gpgsign = true`.
4. Give `gh` permission to add signing keys:

   ```sh
   gh auth refresh -h github.com -s admin:ssh_signing_key
   ```

5. Add the public key to GitHub as a signing key:

   ```sh
   ssh-add -L | grep "<key title>" > /tmp/signing.pub
   gh ssh-key add /tmp/signing.pub --type signing --title "<key title>"
   ```

6. Push a commit, then open it on GitHub. It must show **Verified**.

### 6. work profile extras

Do these steps only on a work machine:

1. Build PostgreSQL and PostGIS with pgenv. `postgres/README.md` gives the commands.
2. In each project, run `mise install` to get the runtime versions that the project pins.
3. Install GAM7 in `~/bin/gam7`. The `gam` alias uses that path.
4. Import the VPN profile into OpenVPN Connect.

### 7. finish

1. Log out, then log in again. Some macOS settings, such as key repeat, need this.
2. Sign in to the other apps.
3. Clone your projects into `~/Projects`. Then `c <Tab>` completes their names.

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
