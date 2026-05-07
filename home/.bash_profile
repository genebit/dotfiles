#
# ~/.bash_profile
#

[[ -f ~/.bashrc ]] && . ~/.bashrc
eval $(gnome-keyring-daemon --start --components=secrets)
export SSH_AUTH_SOCK
