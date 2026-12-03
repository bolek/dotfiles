# pg: psql with logins from 1Password

`pg` opens `psql` on a database. It gets the host, port, database, user and
password from a 1Password Database item. No password is written to disk:
`pg` gives it to `psql` in `PGPASSWORD`.

```sh
pg                              # pick a database (most used first)
pg orders-prod                  # connect to the item with this name
pg orders-prod -c 'select 1'    # arguments after the name go to psql
pg --all                        # pick from every Database item that you can see
eval "$(pg --env orders-prod)"  # set PGHOST, PGPASSWORD, ... in this shell
```

## Requirements

- 1Password with **Settings › Developer › Integrate with 1Password CLI** turned on.
- `op`, `jq` and `fzf`. The shared `Brewfile` installs them.
- `psql`. On a work machine, pgenv builds it (see `postgres/README.md`).

## Set up a database

1. In 1Password, make a **Database** item. Do not use a Login or Password item.
2. Fill in **host**, **user** and **password**. Fill in **port** and **database** if they are not the defaults.
3. Give the item a name that follows the naming convention below.
4. Add the tag `psql`. `pg` lists only items with this tag.
5. Add one environment tag: `prod`, `staging` or `dev`.
6. Run `pg --names`. The new name shows in the list, and Tab completion gets it.

The **alias** field is optional. If it is set, `pg` shows and matches the alias in place of the item name.

## Naming convention

Use this convention for all 1Password items that people use from the command
line: databases, SSH keys and API credentials.

**Name:** `<system>-<env>[-<route>][-<role>]`, in lowercase, with no spaces.

| Part | Necessary | Values |
|---|---|---|
| system | yes | The service or database, for example `orders` or `billing`. |
| env | yes | `prod`, `staging` or `dev`. |
| route | no | Only if there is more than one way in, for example `pooler` or `direct`. |
| role | no | Only if the login is not yours, for example `admin`, `readonly` or `etl`. |

Examples:

| Item | Name | Tags |
|---|---|---|
| Your login to the orders database | `orders-prod` | `psql`, `prod` |
| The same login, through a connection pooler | `orders-prod-pooler` | `psql`, `prod` |
| The admin login to the orders database | `orders-prod-admin` | `psql`, `prod` |
| A read-only login to billing on staging | `billing-staging-readonly` | `psql`, `staging` |
| The SSH key for the orders hosts | `orders-hosts-ssh` | `ssh`, `prod` |

Put all other data in fields and tags, not in the name:

- Host, port, database and user go in the item fields.
- The environment goes in a tag. The use goes in a tag too: `psql`, `ssh` or `ansible`.

Why this convention:

- You can type the name. `pg orders-prod` matches it exactly, with no picker.
- The name is safe in an `op://vault/item/field` reference, with no quotes.
- Items sort by system in 1Password.

**Warning:** Do not rename an item that a script reads by name, for example
`op read op://vault/item/password`. The script stops working. Search the repos
for the old name first. If a script uses the item, change the script to use the
item ID, or keep the old name.

## Files

| File | Use |
|---|---|
| `bin/pg` | The command. `pg --help` shows the options. |
| `psql/completion.zsh` | Tab completion for `pg`. |
| `~/.local/state/pg/history` | The items of the last 200 connections. `pg` lists the most used first. |
| `~/.local/state/pg/names` | The names for Tab completion. Each `pg` run updates it. |

## Claude Code

Claude Code does not connect to databases by default. `claude/settings.json`
makes Claude ask before it runs `pg`, `psql`, `pg_dump` or `pg_restore`. It also
stops Claude from reading `~/.pgpass`. `claude/CLAUDE.md` tells Claude to connect
only when the user asks.
