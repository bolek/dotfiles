# pg <Tab>: database names, most used first. pg saves them on each run, so Tab
# never waits for 1Password. The first Tab, before any pg run, fills the list.
_pg() {
  local cache=${XDG_STATE_HOME:-$HOME/.local/state}/pg/names
  if (( CURRENT == 2 )) || [[ $CURRENT == 3 && $words[2] == --env ]]; then
    [[ -s $cache ]] || pg --names >/dev/null 2>&1
    local -a dbs
    dbs=(${(f)"$(<$cache)"})
    compadd -V databases -a dbs
    [[ $PREFIX == -* ]] && compadd -- --all --env --names --help
  else
    _files
  fi
}
compdef _pg pg
