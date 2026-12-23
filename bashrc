#!/bin/bash
# .bashrc
for file in ~/.config/bashrc\.*; do
    # Check if the file exists and is a regular file and readable
    if [ -f "$file" ] && [ -r "$file" ]; then
        source "$file"
    fi
done

# Source global definitions
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# User specific environment
if ! [[ $PATH =~ "$HOME/.local/bin:$HOME/bin:" ]]; then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
# Add kitty to PATH
PATH="$HOME/.local/kitty.app/bin:$PATH"
export PATH

# LaTeX: MacTeX exposes binaries through /Library/TeX/texbin (added by
# path_helper only for login shells), and an upstream TeX Live install lands in
# <prefix>/<release>/bin/<arch>. Add whichever exists. Unmatched globs stay
# literal here, which the executable tests below simply reject.
for _texbin in /Library/TeX/texbin /usr/local/texlive/*/bin/* /opt/texlive/*/bin/*; do
    if [ -x "$_texbin/latexmk" ] || [ -x "$_texbin/pdflatex" ]; then
        case ":$PATH:" in
        *":$_texbin:"*) ;;
        *) PATH="$_texbin:$PATH" ;;
        esac
        break
    fi
done
export PATH
unset _texbin

# Uncomment the following line if you don't like systemctl's auto-paging feature:
# export SYSTEMD_PAGER=

# User specific aliases and functions
if [ -d ~/.bashrc.d ]; then
    for rc in ~/.bashrc.d/*; do
        if [ -f "$rc" ]; then
            . "$rc"
        fi
    done
fi
unset rc

###alias###
alias cat='bat'
alias open='gnome-open'
#ls
alias ls='ls --color=auto'
alias fzf='fzf --preview "bat --color=always {}"'

#grep
alias grep='\grep --color=auto'
alias fgrep='\fgrep --color=auto'
alias egrep='\egrep --color=auto'

#network tool
alias ssh='ssh -F ~/.config/ssh/config -R 2222:localhost:22'
alias mosh='mosh --ssh="ssh -F $HOME/.config/ssh/config"'
scp() {
    if [[ -f ~/.config/ssh/config ]]; then
        command scp -F ~/.config/ssh/config "$@"
    else
        command scp "$@"
    fi
}
rsync() {
    if [[ -f ~/.config/ssh/config ]]; then
        command rsync -e "ssh -F ${HOME}/.config/ssh/config" "$@"
    else
        command rsync "$@"
    fi
}

#cd
alias cd..='\cd ..'
alias cd...='\cd ../..'
alias ..='\cd ..'
alias ...='\cd ../..'
alias ....='\cd ../../..'
alias .....='\cd ../../../..'

#other alias
alias sudo='\sudo -E'
alias less='\less -R'
alias df='\df -hT'
alias du='\du -h'
alias free='\free -h'
alias wgetncc='wget --no-check-certificate'
alias wget='wget --config ~/.config/wgetrc'
alias last='\last | less'
alias tree='\tree -C'
alias optipng='\optipng -o7 -zm1-9 -preserve'
alias vim='nvim'
alias python=python3
alias aider='aider --env-file ~/.config/aider.env'
alias resource='source ~/.config/bashrc'
alias re-source='source ~/.config/bashrc'
alias safe-env="awk -F= 'BEGIN { OFS=\"=\" } /^[[:space:]]*#/ || /^[[:space:]]*$/ { print; next } tolower(\$1) ~ /key|secret|pass|token|auth|private/ { print \$1, \"[REDACTED]\"; next } { print }'"
alias qr="npx github:asharahmed/qr-cli"
# ollama alias for asking a question
alias ?=ollama_run
alias aider='aider --model ollama_chat/phi4 --env-file ~/.config/aider.env'
alias opencodeo='ollama launch opencode --model qwen3.6:latest'
alias ssh-tunnel-ollama='ssh -v -N -T -o ServerAliveInterval=60 -o ServerAliveCountMax=3 -o ExitOnForwardFailure=no -L 127.0.0.1:11434:127.0.0.1:11434'
alias backlog="npx backlog.md@1.57.4"

# AI Stuff
OPENCODE_CONFIG="~/.config/opencode/opencode.json"
ollama_run() {
    local base_prompt="you are a smart command prompt that assists a user primarily with bash script on fedora. When appropriate only respond in the command line code corresponding to the users query. respond in plain shell text. Output will be set to a markdown renderer. Avoid explanations unless requested, especially long ones."
    local user_input="$*"
    combined_input="SYSTEM PROMPT: ${base_prompt} USER INPUT: ${user_input}"
    output=$(ollama run phi4:latest "$combined_input")
    # echo "$output"
    echo "$output" | glow
}

# cats the ssh config file where it matches a given host
sshcat() {
    local search_pattern="$1"
    local config_files=()
    local main_configs=(~/.ssh/config ~/.config/ssh/config)
    declare -A seen=()

    # Collect all config files including imported ones
    for config in "${main_configs[@]}"; do
        if [[ -f $config ]]; then
            local canonical
            canonical="$(realpath "$config" 2>/dev/null || echo "$config")"
            [[ -n ${seen[$canonical]:-} ]] && continue
            seen[$canonical]=1
            config_files+=("$config")
            # Find and add any included files
            while IFS= read -r include_line; do
                # Extract the path from Include directive
                local include_path=$(echo "$include_line" | sed -E 's/^[[:space:]]*Include[[:space:]]+//')
                # Expand ~ to home directory
                include_path="${include_path/#\~/$HOME}"
                # Handle wildcards
                for file in $include_path; do
                    if [[ -f $file ]]; then
                        local inc_canonical
                        inc_canonical="$(realpath "$file" 2>/dev/null || echo "$file")"
                        [[ -n ${seen[$inc_canonical]:-} ]] && continue
                        seen[$inc_canonical]=1
                        config_files+=("$file")
                    fi
                done
            done < <(grep -i '^[[:space:]]*Include' "$config" 2>/dev/null)
        fi
    done

    # Search all collected config files
    local found=false
    for config in "${config_files[@]}"; do
        local result=$(grep -iA6 "^[[:space:]]*Host[[:space:]].*$search_pattern" "$config" 2>/dev/null)
        if [[ -n $result ]]; then
            echo "# From: $config"
            echo "$result"
            echo ""
            found=true
        fi
    done

    if [[ $found == false ]]; then
        echo "No host matching '$search_pattern' found in SSH config files"
        return 1
    fi
}

# Function to get the current git branch
parse_git_branch() {
    if git rev-parse --git-dir >/dev/null 2>&1; then
        echo "[$(git branch 2>/dev/null | grep '*' | sed 's/* //')] "
    else
        echo ""
    fi
}

# OSC Debugger
osc-debugger() {
    npx --yes --package=osc-debugger@latest osc-debugger "$@"
}

# Custom prompt
PS1='\[\e[0;37m\]'         # white color
PS1+='\u@\h '              # user@host
PS1+='\[\e[0;36m\]'        # cyan color
PS1+='\w '                 # cwd
PS1+='\[\e[0;37m\]'        # white color
PS1+='\[\e[0;32m\]'        # green color
PS1+='$(parse_git_branch)' # [branch]
PS1+='\[\e[0;37m\]'        # white color
PS1+='\$ '
export PS1

# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "/usr/local/opt/nvm/nvm.sh" ] && \. "/usr/local/opt/nvm/nvm.sh"
[ -s "/usr/local/opt/nvm/etc/bash_completion" ] && \. "/usr/local/opt/nvm/etc/bash_completion"

export CODE_USER_DATA_DIR=~/.config/vscode
export OLLAMA_API_BASE=http://127.0.0.1:11434
export EDITOR=nvim

# bash completions
[ -r /usr/share/bash-completion/bash_completion ] && . /usr/share/bash-completion/bash_completion
