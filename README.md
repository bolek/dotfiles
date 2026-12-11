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

Then it does these steps:

1. It runs `dot`, which installs Homebrew, both Brewfiles and every
   `install.sh`. On a new machine this takes a long time.
2. It runs `macos/set-defaults.sh`. This applies the macOS settings and makes
   Zen the default browser. macOS asks you to confirm the browser change.
3. It opens a browser to log in to GitHub with `gh`.
4. It clones the private overlay to `~/.dotfiles-private`. Then it links the
   private SSH hosts and the 1Password `agent.toml`, and merges the private
   Claude Code settings. Then it installs the `gh` extensions, such as
   `gh dash`, and links the `gh dash` config.
5. It sets up commit signing with `dot signing` (see step 3). It waits until
   the 1Password SSH agent is on and has a key.

`script/bootstrap` skips each step that is already done, so it is safe to run
again. If a download fails, run `dot` again.

### 3. commit signing key

Git signs each commit with an SSH key from 1Password (`op-ssh-sign`), not GPG.
Use one key for each 1Password account: a work key on a work machine and a
personal key on a personal machine. Then a lost work account does not affect
your personal commits.

Do these steps when `script/bootstrap` asks for the 1Password SSH agent:

1. Sign in to 1Password.
2. In 1Password, turn on **Settings** › **Developer** › **Use the SSH agent**.
3. In 1Password, create an SSH key (Ed25519) in a vault that `agent.toml` lists.
4. In `script/bootstrap`, press Enter, then choose the key from the list.

`dot signing` writes the key to `~/.gitconfig.local`, signs a test commit and
adds the key to GitHub as a signing key. To change the key later, run
`dot signing` again.

### 4. AI tools

1. Open a new terminal window.
2. Log in to Claude Code (`claude`) and to Codex (`codex login`).

### 5. check

Run `dot doctor`. It checks macOS security settings, the links, the Brewfiles,
the 1Password SSH agent, GitHub and commit signing. It changes nothing. Each
failed check (✗) shows the command that fixes it.

### 6. work profile extras

On a work machine, `dot` also copies the iTerm profiles for work hosts from
`~/.dotfiles-private/iterm/` into iTerm. Open one from the **Profiles** menu,
or press ⌃⌘ and the letter of its profile.

To open `psql` on a database, run `pg`. It lists the 1Password Database items
with the tag `psql`, and it gets the password from 1Password, not `~/.pgpass`.
`psql/README.md` tells how to set up an item and gives the naming convention
for 1Password items.

Do these steps only on a work machine:

1. Build PostgreSQL and PostGIS with pgenv. `postgres/README.md` gives the commands.
2. In each project, run `mise install` to get the runtime versions that the project pins.
3. Install GAM7 in `~/bin/gam7`. The `gam` alias uses that path.
4. Import the VPN profile into OpenVPN Connect.

### 7. finish

1. Log out, then log in again. Some macOS settings, such as key repeat, need this.
2. Sign in to the other apps.
3. Clone your projects into `~/Projects`. Then `c <Tab>` completes their names.
4. Open iTerm one time, then quit it. In Terminal, run `~/.dotfiles/iterm/install.sh`.
   It sets the key bindings of the default iTerm profile. `dot` set the global
   key bindings and the hotkey before, but the profile did not exist yet.
5. Let iTerm read the data of other apps. If you do not, `op` (and so `pg`)
   finds no 1Password accounts in iTerm. `op account list` shows nothing.
   - Go to **System Settings** › **Privacy & Security** › **App Data**, then
     turn on iTerm. On older macOS, it is under **App Management** or
     **Files & Folders**.
   - If iTerm is not in the list, reset the permission. Then run
     `op account list` in iTerm, and click **Allow** when macOS asks:

     ```sh
     tccutil reset SystemPolicyAppData com.googlecode.iterm2
     ```

   - Alternatively, give iTerm **Full Disk Access** (in the same pane). This
     gives iTerm more access, but it also fixes the problem.

## keeping up to date

Run `dot` now and then. It pulls this repo and the private overlay
(fast-forward only), runs every installer, upgrades Homebrew packages and
lists anything installed that no Brewfile names.

`dot` shows the time of each step and marks it ✓ or ✗. A failed step does not
stop the run. At the end, `dot` lists the failed steps and exits with status 1.
Each run also goes to a log file in `~/Library/Logs/dotfiles/`, which keeps the
last 10 runs. To read the log of the last run, run `dot log`.

iTerm key bindings are in `iterm/keys.plist`: the global key map, the key map
of the default profile and the hotkey. `dot` writes them into iTerm. It cannot
do this while iTerm runs, because iTerm writes its own settings when it quits.
After you change a key binding in iTerm, run `iterm/install.sh --save`, then
commit `iterm/keys.plist`.

Global tool versions (Node.js, pnpm, Python, Erlang and Elixir) are in
`mise/config.toml`. A project pins its own versions in `mise.toml` or
`.tool-versions`, and those win. `dot` installs and upgrades the global
versions. It does not delete old versions: it lists the ones that no project
uses, and `mise prune` deletes them. To change a global version, run
`mise use -g node@26`. It edits `mise/config.toml`.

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
| Private but versioned | `~/.dotfiles-private/` (separate private repo): its `*.zsh` are loaded, its `install.sh` files are run and `claude/settings.json` is layered in |

This repo is public. Before each commit and push, gitleaks scans the change
for secrets (keys, tokens) and private information (the work name, private IP
addresses, email addresses, AWS ARNs). The rules are in `.gitleaks.toml`, the
hooks in `.githooks/`, and `git/install.sh` turns them on. When a finding stops
you, move the line to `~/.dotfiles-private` or 1Password. For a false positive,
add a `gitleaks:allow` comment on that line.

## AI tools

- `claude/install.sh` installs Claude desktop and Claude Code (native installer).
  It builds `~/.claude/settings.json` by layering repo defaults, then profile,
  then private, then existing settings. Settings you already have win.
- `openai/install.sh` installs ChatGPT desktop and the Codex CLI, and seeds
  `~/.codex/config.toml`.
