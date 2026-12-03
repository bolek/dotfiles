# Global instructions

Linked to `~/.claude/CLAUDE.md` by `claude/install.sh` in `~/.dotfiles`.

## Databases

Do not connect to a database that is not local unless the user asks for it in this conversation.
This applies to `pg`, `psql`, `pg_dump`, scripts that connect, and `PGPASSWORD`.
If you need data from such a database, give the user the query or command, and let the user run it.

When the user asks you to connect:

- Use `pg <name> -c '<sql>'` or `pg <name> -f <file>`. `pg` gets the login from 1Password.
- Do not read or change `~/.pgpass`. Do not try another way to get a password.
- If 1Password asks for Touch ID and the user does not approve, stop and tell the user.
