# Zed for git commit messages, crontab -e and the like. --wait returns when the
# tab closes. Over SSH there is no Zed window, so use vim.
if [[ -n $SSH_CONNECTION ]] || ! (( $+commands[zed] ))
then
  export EDITOR=vim
else
  export EDITOR='zed --wait'
fi
export VISUAL=$EDITOR
