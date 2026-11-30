# ╭──────────────────────────────────────────────────────────╮
# │  Kode With Kevin — zsh  (Catppuccin Mocha)               │
# ╰──────────────────────────────────────────────────────────╯

# ── History ──────────────────────────────────────────────────
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS
setopt AUTO_CD INTERACTIVE_COMMENTS

# ── Completion (menu select, case-insensitive) ───────────────
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
bindkey '^[[A' history-search-backward     # ↑ searches history by prefix
bindkey '^[[B' history-search-forward      # ↓
bindkey '^[[1;5C' forward-word             # Ctrl+→
bindkey '^[[1;5D' backward-word            # Ctrl+←

# ── .NET ─────────────────────────────────────────────────────
# .NET: SDKs 10 + 11 from dotnet-install.sh live in ~/.dotnet (Arch only packages 10)
export DOTNET_ROOT="$HOME/.dotnet"
export PATH="$DOTNET_ROOT:$DOTNET_ROOT/tools:$PATH"
export DOTNET_CLI_TELEMETRY_OPTOUT=1
_dotnet_zsh_complete() {
  local completions=("$(dotnet complete "$words")")
  if [ -z "$completions" ]; then _arguments '*::arguments: _normal'; return; fi
  _values = "${(ps:\n:)completions}"
}
compdef _dotnet_zsh_complete dotnet

# ── Prompt ───────────────────────────────────────────────────
eval "$(starship init zsh)"

# ── Tools ────────────────────────────────────────────────────
eval "$(zoxide init zsh)"                  # z <dir> jumps to frequent folders
source <(fzf --zsh)                        # Ctrl+R history, Ctrl+T files, Alt+C cd
export FZF_DEFAULT_OPTS=" \
--color=bg+:#313244,bg:-1,spinner:#f5e0dc,hl:#89b4fa \
--color=fg:#cdd6f4,header:#89b4fa,info:#cba6f7,pointer:#f5e0dc \
--color=marker:#b4befe,fg+:#cdd6f4,prompt:#89b4fa,hl+:#89b4fa \
--color=selected-bg:#45475a,border:#45475a,label:#cdd6f4 \
--border=rounded --layout=reverse --height=50%"
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT="-c"

# ── Aliases ──────────────────────────────────────────────────
alias ls='lsd'
alias ll='lsd -l'
alias la='lsd -la'
alias lt='lsd --tree'
alias cat='bat --paging=never'
alias top='btop'
alias claude='headroom wrap claude'

# ── Plugins (syntax highlighting must load last) ─────────────
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6c7086'
source ~/.config/zsh/catppuccin-mocha-syntax.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# ── Greeting: KWK fastfetch + verse ──────────────────────────
if [[ -o interactive ]]; then
  if [[ "$TERM" == "xterm-kitty" ]]; then
    fastfetch
  else
    fastfetch --logo-type auto --logo endeavouros
  fi
  bible-verse
fi
