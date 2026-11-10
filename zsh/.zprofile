if [[ "$OSTYPE" == darwin* ]]; then
	if [[ -x /opt/homebrew/bin/brew ]]; then
		# Static copy of `brew shellenv` (saves ~50ms of running brew on every shell).
		export HOMEBREW_PREFIX=/opt/homebrew HOMEBREW_CELLAR=/opt/homebrew/Cellar HOMEBREW_REPOSITORY=/opt/homebrew
		path=(/opt/homebrew/bin /opt/homebrew/sbin $path)
		fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
		[[ -z "${MANPATH-}" ]] || export MANPATH=":${MANPATH#:}"
		export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"
	elif [[ -x /usr/local/bin/brew ]]; then
		eval "$(/usr/local/bin/brew shellenv)"
	fi
fi

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init.zsh 2>/dev/null || :
