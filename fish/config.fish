# ──────────────────────────────────────────
#  Rust
# ──────────────────────────────────────────
if test -f "$HOME/.cargo/env.fish"
    source "$HOME/.cargo/env.fish"
end

# ──────────────────────────────────────────
#  PATH
# ──────────────────────────────────────────
fish_add_path $HOME/.npm-global/bin
fish_add_path $HOME/.local/bin
fish_add_path $HOME/.tmuxifier/bin

# ──────────────────────────────────────────
#  Go
# ──────────────────────────────────────────
set -gx GOPATH $HOME/.go
fish_add_path $GOPATH/bin

# MongoDB
set -x MONGO_URI "mongodb://localhost:27017"
set -x MONGO_DATABASE bookmyshow

# Redis
set -x REDIS_ADDR "localhost:6379"

# Elasticsearch
set -x ELASTICSEARCH_URL "http://localhost:9200"

# Server
set -x SERVER_PORT 8080

# JWT
set -x JWT_SECRET your-secret-key

# ──────────────────────────────────────────
#  Default tools
# ──────────────────────────────────────────
set -gx EDITOR hx
set -gx VISUAL hx
set -gx PAGER less
set -gx LSCOLORS gxfxcxdxbxegedabagacad
set -gx LESS '-R --use-color'

# ──────────────────────────────────────────
#  Aliases — navigation
# ──────────────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# ──────────────────────────────────────────
#  Aliases — listing
# ──────────────────────────────────────────
if command -q eza
    alias ls='eza --icons --group-directories-first'
    alias ll='eza -lah --icons --group-directories-first --git'
    alias la='eza -a --icons'
    alias l='eza -1 --icons'
    alias tree='eza --tree --icons'
else
    alias ll='ls -lah'
    alias la='ls -A'
    alias l='ls -CF'
end

# ──────────────────────────────────────────
#  Aliases — editor
# ──────────────────────────────────────────
alias e='hx'
alias h='hx'

# ──────────────────────────────────────────
#  Aliases — git
# ──────────────────────────────────────────
alias g='git'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git pull'
alias gd='git diff'
alias gco='git checkout'
alias gb='git branch'
alias glog='git log --oneline --graph --decorate'

# ──────────────────────────────────────────
#  Aliases — misc
# ──────────────────────────────────────────
alias cls='clear'
alias reload='source ~/.config/fish/config.fish'
alias zj='zellij'
alias zjl='zellij list-sessions'
alias zja='zellij attach'

# ──────────────────────────────────────────
#  Function: mkcd — make dir and enter it
# ──────────────────────────────────────────
function mkcd --description "Create a directory and cd into it"
    if test (count $argv) -eq 0
        echo "Usage: mkcd <dir>"
        return 1
    end
    mkdir -p $argv[1]; and cd $argv[1]
end

# ──────────────────────────────────────────
#  Function: gfile — create files + parents
# ──────────────────────────────────────────
function gfile --description "Create one or more files along with parent directories"
    if test (count $argv) -eq 0
        echo "Usage: gfile ./path/to/file1.ext ./another/file2.ts ..."
        return 1
    end
    for filepath in $argv
        set dir (dirname $filepath)
        mkdir -p $dir
        if not test -e $filepath
            touch $filepath
            echo "Created: $filepath"
        else
            echo "Already exists: $filepath"
        end
    end
end

# ──────────────────────────────────────────
#  Function: y — yazi with cd-on-exit
# ──────────────────────────────────────────
function y --description "Open yazi and cd into last directory on exit"
    set tmp (mktemp -t "yazi-cwd.XXXXX")
    yazi $argv --cwd-file="$tmp"
    if set cwd (command cat -- "$tmp")
        and test -n "$cwd"
        and test "$cwd" != "$PWD"
        builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end

# ──────────────────────────────────────────
#  Function: dev — open zellij dev layout
# ──────────────────────────────────────────
function dev --description "Launch Zellij with dev layout in current dir"
    zellij --layout ~/.config/zellij/layouts/dev.kdl
end

# ──────────────────────────────────────────
#  Zoxide (smart cd) — init if installed
# ──────────────────────────────────────────
if command -q zoxide
    zoxide init fish | source
    alias cd='z'
end

# ──────────────────────────────────────────
#  fzf — init if installed
# ──────────────────────────────────────────
if command -q fzf
    fzf --fish | source
end

# ──────────────────────────────────────────
#  Greeting
# ──────────────────────────────────────────
function fish_greeting
    echo "  Welcome back, Anshik!"
end

# ──────────────────────────────────────────
#  Prompt
# ──────────────────────────────────────────
function fish_prompt
    set -l last_status $status

    # Directory
    set_color cyan
    echo -n (prompt_pwd)
    set_color normal

    # Git branch
    if command -q git
        set branch (git branch --show-current 2>/dev/null)
        if test -n "$branch"
            # Dirty indicator
            set dirty ""
            if not git diff --quiet 2>/dev/null
                set dirty "*"
            end
            set_color magenta
            echo -n " ($branch$dirty)"
            set_color normal
        end
    end

    # Zellij session indicator (subtle)
    if set -q ZELLIJ
        set_color brblack
        echo -n " [zj]"
        set_color normal
    end

    echo -n " "

    # Arrow — green on success, red on failure
    if test $last_status -eq 0
        set_color green
        echo -n "❯ "
    else
        set_color red
        echo -n "❯ "
    end
    set_color normal
end

# ──────────────────────────────────────────
#  Right prompt — show last exit code if nonzero
# ──────────────────────────────────────────
function fish_right_prompt
    set -l last_status $status
    if test $last_status -ne 0
        set_color red
        echo -n "✘ $last_status"
        set_color normal
    end
end

# ──────────────────────────────────────────
#  Local overrides (gitignored, machine-specific)
# ──────────────────────────────────────────
if test -f ~/.config/fish/local.fish
    source ~/.config/fish/local.fish
end
