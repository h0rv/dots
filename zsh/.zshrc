# Prompt: blue dir, magenta git branch, green ❯ (red after a failed command).
# The branch is read from .git/HEAD in pure zsh: no git process per prompt.
autoload -Uz add-zsh-hook
_git_branch_prompt() {
  _git_branch=
  local d=$PWD head
  while [[ -n $d ]]; do
    if [[ -f $d/.git ]]; then          # worktree or submodule: ".git" is a pointer file
      head=$(<$d/.git); head=${head#gitdir: }
      [[ $head = /* ]] || head=$d/$head
      head=$head/HEAD; break
    elif [[ -d $d/.git ]]; then
      head=$d/.git/HEAD; break
    fi
    d=${d%/*}
  done
  [[ -r $head ]] || return
  head=$(<$head)
  head=${head//\%/%%}                  # a % in a branch name must not act as a prompt escape
  if [[ $head = ref:* ]]; then
    _git_branch=" %F{magenta}${head#ref: refs/heads/}%f"
  else
    _git_branch=" %F{magenta}${head[1,7]}%f"   # detached: short sha
  fi
}
add-zsh-hook precmd _git_branch_prompt
setopt PROMPT_SUBST
PROMPT='%F{blue}%1~%f${_git_branch} %(?.%F{green}.%F{red})❯%f '

# Source a command's generated init script from a cache, regenerating it only
# when the binary changes. Saves a fork+exec per tool on every shell start.
_cached_source() {
  local name=$1 bin=$commands[$2]; shift 2
  [[ -n $bin ]] || return
  local f="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/$name.zsh"
  if [[ ! -s $f || $bin -nt $f ]]; then
    mkdir -p "${f:h}" && "$@" >| "$f" 2>/dev/null
  fi
  source "$f"
}

export KEYTIMEOUT=1
setopt NO_NOTIFY

HISTFILE="$HOME/.zsh_history"
HISTSIZE=200000
SAVEHIST=200000
setopt HIST_IGNORE_ALL_DUPS HIST_REDUCE_BLANKS HIST_IGNORE_SPACE INC_APPEND_HISTORY EXTENDED_HISTORY

export EDITOR='nvim'
export GOPATH="$HOME/.go"
# One shared Rust build folder for all projects and worktrees, so each worktree doesn't grow its own huge target/
export CARGO_TARGET_DIR="$HOME/.cargo-target"
export CLAUDE_CODE_MAX_OUTPUT_TOKENS=16284

is_macos=0
if [[ "$OSTYPE" == darwin* ]]; then
  is_macos=1
fi

# secrets
[[ -r ~/.secrets ]] && source ~/.secrets

# uv / python
export UV_KEYRING_PROVIDER=subprocess
export UV_INDEX_ANATOMY_PYTHON_USERNAME=oauth2accesstoken

export FZF_DEFAULT_OPTS='
  --style=minimal
  --height=40%
  --reverse
  --border=none
  --pointer="▶"
  --marker="✓"
  --prompt="❯ "
  --no-separator
'
export FZF_CTRL_R_OPTS='--border-label=" history " --border=rounded --preview-window=hidden'

typeset -U path PATH fpath

if [[ "$OSTYPE" == darwin* ]] && [[ -d /opt/homebrew/share/zsh/site-functions ]]; then
  fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
fi

add_path() {
  [[ -d "$1" ]] && path=("$1" $path)
}

add_path "$HOME/.bun/bin"
add_path "$GOPATH/bin"
add_path "/usr/local/bin"
add_path "$HOME/.local/bin"
add_path "$HOME/bin"

if (( is_macos )); then
  add_path "/opt/homebrew/opt/postgresql@17/bin"
fi

if [[ -o interactive ]] && [[ -z "$TMUX" ]] && [[ -z "$HERDR_ENV" ]] && [[ -z "$REX_SESSION" ]] && [[ -z "$REX_BLOCK" ]] && [[ -z ${ZSH_EXECUTION_STRING-} ]] && command -v tmux >/dev/null 2>&1; then
  tmux_start_dir="$PWD"
  if [[ -z "$tmux_start_dir" || "$tmux_start_dir" == / ]]; then
    tmux_start_dir="$HOME"
  fi
  if tmux has-session -t base 2>/dev/null; then
    tmux attach-session -t base
  else
    tmux new-session -s base -c "$tmux_start_dir"
  fi
fi

if command -v just >/dev/null 2>&1; then
  just_bin="$(command -v just)"
  just_completion="$HOME/.zfunc/_just"
  mkdir -p "$HOME/.zfunc"
  if [[ ! -s "$just_completion" || "$just_bin" -nt "$just_completion" ]]; then
    just --completions zsh >| "$just_completion" 2>/dev/null
  fi
  fpath=("$HOME/.zfunc" $fpath)
fi

zstyle ':completion:*' menu select
autoload -Uz compinit
# Full check at most once a day; otherwise trust the cached dump.
_fresh_dump=(~/.zcompdump(N.mh-24))
if (( $#_fresh_dump )); then
  compinit -C
else
  compinit && touch ~/.zcompdump
fi
unset _fresh_dump

_cached_source zoxide zoxide zoxide init zsh

if command -v trash >/dev/null 2>&1; then
  alias rm='trash'
fi
alias g='git'
alias lg='lazygit'
alias vi='nvim'
alias theme='~/.dots/themes/switch'
alias tf='terraform'
alias k='kubectl'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias python='python3'
alias svenv='source .venv/bin/activate'
alias c='claude'
alias cr='claude --resume'
alias j='just'
alias jc='just --choose'

# My open (not Done/Aborted) Jira issues as a tree, with clickable links (OSC 8).
# Usage: jmine [extra `jira issue list` flags, e.g. -p IN]
jmine() {
  local data
  data=$(jira issue list -a"$(jira me)" -s~Done -s~Aborted --raw "$@") || return
  JMINE_DATA="$data" python3 <<'JMINE_PY'
import os, json
BASE = "https://anatomy.atlassian.net/browse"
R = "\033[0m"
def link(k):  # OSC 8 hyperlink on a bold-blue key
    return f"\033]8;;{BASE}/{k}\033\\\033[1;34m{k}\033[0m\033]8;;\033\\"
def col(s):
    s = s.lower()
    if any(x in s for x in ("progress", "build", "review")): return "\033[33m"
    if "backlog" in s: return "\033[90m"
    if "done" in s:    return "\033[32m"
    return "\033[36m"
nodes = {}
for i in json.loads(os.environ["JMINE_DATA"]):
    f = i["fields"]
    nodes[i["key"]] = {"key": i["key"], "summary": f["summary"],
                       "status": f["status"]["name"],
                       "parent": (f.get("parent") or {}).get("key"), "kids": []}
roots = []
for n in nodes.values():
    p = n["parent"]
    (nodes[p]["kids"] if p in nodes else roots).append(n)
def num(n):
    try: return int(n["key"].split("-")[1])
    except Exception: return 0
def render(n, prefix="", last=True, top=False):
    conn = "" if top else ("└─ " if last else "├─ ")
    st = n["status"]
    print(f"{prefix}{conn}{link(n['key'])}  {col(st)}{st:<12}{R} {n['summary']}")
    kids = sorted(n["kids"], key=num)
    cp = prefix + ("" if top else ("   " if last else "│  "))
    for j, k in enumerate(kids):
        render(k, cp, j == len(kids) - 1)
roots.sort(key=num)
for j, r in enumerate(roots):
    render(r, "", j == len(roots) - 1, top=True)
JMINE_PY
}

if (( is_macos )); then
  export CLICOLOR=1
  alias ll='ls -lhG'
  alias la='ls -lhAG'
else
  alias ll='ls -lh --color=auto'
  alias la='ls -lhA --color=auto'
fi

function y() {
  local tmp cwd

  tmp="$(mktemp -t yazi-cwd.XXXXXX)" || return 1
  yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd < "$tmp"
  if [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

if [[ -o interactive && -z ${ZSH_EXECUTION_STRING-} ]]; then
  bindkey -v

  if (( is_macos )) && [[ -r /opt/homebrew/opt/fzf/shell/completion.zsh ]]; then
    source /opt/homebrew/opt/fzf/shell/completion.zsh
  fi

  if (( is_macos )) && [[ -r /opt/homebrew/opt/fzf/shell/key-bindings.zsh ]]; then
    source /opt/homebrew/opt/fzf/shell/key-bindings.zsh
  fi

  autoload -U history-search-end
  zle -N history-beginning-search-backward-end history-search-end
  zle -N history-beginning-search-forward-end history-search-end
  bindkey '^[[A' history-beginning-search-backward-end
  bindkey '^[[B' history-beginning-search-forward-end
  bindkey '^P' history-beginning-search-backward-end
  bindkey '^N' history-beginning-search-forward-end

  bindkey '^L' clear-screen
fi

_cached_source mani mani mani completion zsh

mdfmt() { uvx --with mdformat-gfm --with mdformat-frontmatter mdformat --wrap no --number "$@"; }

# gke-gcloud-auth-plugin (installed via brew, not on PATH by default)
export PATH="/opt/homebrew/share/google-cloud-sdk/bin:$PATH"

# Colors while typing (brew install zsh-autosuggestions zsh-syntax-highlighting).
# Syntax highlighting must be sourced last.
if [[ -o interactive && -z ${ZSH_EXECUTION_STRING-} ]]; then
  # Homebrew on macOS, /usr/share/zsh/plugins on Arch (pacman), /usr/share on Debian.
  for _p in zsh-autosuggestions zsh-syntax-highlighting; do
    for _d in /opt/homebrew/share /usr/share/zsh/plugins /usr/share; do
      [[ -r $_d/$_p/$_p.zsh ]] && { source $_d/$_p/$_p.zsh; break; }
    done
  done
  unset _p _d
fi
