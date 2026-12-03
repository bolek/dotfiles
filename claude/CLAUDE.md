# Global instructions

Linked to `~/.claude/CLAUDE.md` by `claude/install.sh` in `~/.dotfiles`.

## Databases

Logins for PostgreSQL databases are 1Password Database items with the tag `psql`.
Do not read or add passwords in `~/.pgpass`. Use `pg` (`~/.dotfiles/bin/pg`):

- Run `pg --names` to list the databases.
- To run SQL, use `pg <name> -c '<sql>'` or `pg <name> -f <file>`. The arguments after the name go to `psql`.
- For a script that runs `psql` itself, use `eval "$(pg --env <name>)"` first. It sets `PGHOST`, `PGPASSWORD` and the other variables in that shell.

1Password can ask the user for Touch ID. If `pg` fails because the user did not approve, tell the user. Do not try another way to get the password.
