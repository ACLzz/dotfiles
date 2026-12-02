# path
export GOPATH="$HOME/go/bin"
export RUSTPATH="/$HOME/.cargo/bin"
export DART_PATH="$HOME/dart/flutter/bin:$HOME/.pub-cache/bin"
export LOCAL_PATH="$HOME/.local/bin"
export PATH="$PATH:$GOPATH:$LOCAL_PATH:$DART_PATH:$RUSTPATH"

# oh my zsh
ZSH_THEME="crunch"
HYPHEN_INSENSITIVE="true"
COMPLETION_WAITING_DOTS="true"
HIST_STAMPS="dd.mm.yyyy"

zstyle ':omz:update' mode reminder
plugins=(git zsh-autosuggestions docker docker-compose colored-man-pages virtualenv)

source $HOME/.oh-my-zsh/oh-my-zsh.sh

# global env variables
export LANG="en_US.UTF-8"
export EDITOR="vim"

# auto scripts on shell startup
# zoxide
eval "$(zoxide init zsh)"

## update system reminder
if [[ `date | awk '{print $1}'` == 'Sat' ]]; then
	cowsay -f satanic 'You need to update your system today'
fi

# unnecessary aliases :)
alias shutdown="sudo shutdown"
alias reboot="sudo reboot"
alias oculante="setsid oculante $@"
alias mount="sudo mount -o uid=1000,gid=1000"
alias umount="sudo umount"
alias rpi="~/.local/bin/rpi_manager.sh"

# unnecessary helpers :)
_REMINDER_FILEPATH="~/Music/reminder.ogg"
timer() {
 (sleep $1; play -q $_REMINDER_FILEPATH) &
}

alarm() {
 SECS=$(expr `date -d "today $1" +%s` - `date -d "now" +%s`)
 if [[ $SECS < 0 ]]; then
  SECS=$(expr `date -d "tomorrow $1" +%s` - `date -d "now" +%s`)
 fi
 (sleep $SECS; play -q $_REMINDER_FILEPATH) &
}


# keybindings cause I hate default ones
bindkey '^H' backward-kill-word

