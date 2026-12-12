# export MY_ZSH_CONFIG_FOLDER_PATH="$HOME/my-zsh-configs"
# and then source this file at the begining of your ~/.zshrc

# Check if MY_ZSH_CONFIG_FOLDER_PATH is set
if [[ -z "$MY_ZSH_CONFIG_FOLDER_PATH" ]]; then
  echo "Error: MY_ZSH_CONFIG_FOLDER_PATH is not set."
  echo "Please add the line below in you .zshrc "
  echo "export MY_ZSH_CONFIG_FOLDER_PATH=\"$HOME/my-zsh-configs\""
  return 1
fi

# Enable persistent history
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000

setopt HIST_SAVE_NO_DUPS
setopt INC_APPEND_HISTORY

# Initialize completion
autoload -U compinit; compinit
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'


# Move to directories without cd
setopt autocd

# Set up fzf key bindings and fuzzy completion
# source <(fzf --zsh)

# Set up zoxide to move between folders efficiently
#eval "$(zoxide init zsh)"

# Set up the Starship prompt
# for a nerdfont
#mkdir -p ~/.local/share/fonts
#cd ~/.local/share/fonts
#wget https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
#unzip JetBrainsMono.zip
#rm JetBrainsMono.zip
#fc-cache -fv

eval "$(starship init zsh)"

# Set up LS_COLORS for file type coloring if dircolors command is available 
command -v dircolors &>/dev/null && eval "$(dircolors -b)"

# Configure fzf colors
#export FZF_DEFAULT_OPTS="
#  --color=fg:#c0caf5,bg:#1a1b26,hl:#7aa2f7
#  --color=fg+:#c0caf5,bg+:#292e42,hl+:#7dcfff
#  --color=info:#7aa2f7,prompt:#7dcfff,pointer:#7dcfff
#  --color=marker:#9ece6a,spinner:#9ece6a,header:#9ece6a
#"

export GOPATH=$HOME/gopath
export ANDROID_HOME="$HOME/Android/Sdk"
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/tools:$ANDROID_HOME/tools/bin:$JAVA_HOME/bin:$PATH"
export LAUNCH_EDITOR="idea"

# Getting all the executable in ~/bin folder
#echo 'export PATH=~/bin:$PATH' >> ~/.bash_profile
export PATH=~/bin:$PATH
export PATH=~/gopath/bin:$PATH

# config folder
# syntax highlighting in the command
if [[ ! -d "$MY_ZSH_CONFIG_FOLDER_PATH/zsh-syntax-highlighting" ]]; then
  git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$MY_ZSH_CONFIG_FOLDER_PATH/zsh-syntax-highlighting"
fi
source $MY_ZSH_CONFIG_FOLDER_PATH/zsh-syntax-highlighting/zsh-syntax-highlighting.plugin.zsh
# vi mode in command line
if [[ ! -d "$MY_ZSH_CONFIG_FOLDER_PATH/zsh-vi-mode" ]]; then
  git clone https://github.com/jeffreytse/zsh-vi-mode.git "$MY_ZSH_CONFIG_FOLDER_PATH/zsh-vi-mode"
fi
source $MY_ZSH_CONFIG_FOLDER_PATH/zsh-vi-mode/zsh-vi-mode.plugin.zsh

# Fix fzf to work with vi-mode - must be in zvm_after_init hook
function zvm_after_init() {
  # get fzf at completion and key bindings (ctrl+r, alt-c)
  source $MY_ZSH_CONFIG_FOLDER_PATH/command-line-fzf.sh

  alias ls='ls --color=auto'
}

# todo: put this in the bluetooth-connection.sh
# list the bluetooth device in the ~/.bluetoot_devices file this way : <MAC-ADDRESSE>|device_name
BT_DEVICE_FILE="$HOME/.bluetooth_devices"
export BT_DEVICE_FILE

# Giving kubectl command completion 
source <(kubectl completion zsh)

# The most important aliases ever (the only thing I borrowed from OMZ)
alias l='ls -lah'
alias la='ls -lAh'
alias ll='ls -lh'
alias ls='ls --color=auto'
alias lsa='ls -lah'

# my custom aliases
alias intellij="~/.local/share/JetBrains/Toolbox/apps/intellij-idea-ultimate/bin/idea"
alias cl="clear" 
alias nr="npm run" 
alias k="kubectl" 
alias kctx="kubectx" 
alias kns="kubens" 
alias klocal="cp ~/.kube/config-local ~/.kube/config" 
alias kremote="cp ~/.kube/config-remote ~/.kube/config" 
alias kaf="kubectl apply -f" 
alias kak="kubectl apply -k" 
alias kdl="kubectl delete" 
alias zt="zegemaType" 
alias update-discord="bash $HOME/my-zsh-configs/update-discord.sh"
alias idea="$HOME/local/share/JetBrains/Toolbox/apps/intellij-idea/bin/idea"
alias bt="$MY_ZSH_CONFIG_FOLDER_PATH/go-cli/bluetooth-connection/bluetooth-connection"
alias etf="$MY_ZSH_CONFIG_FOLDER_PATH/go-cli/etf/etf"
alias code="intellij"
alias ni="npm install"
alias fmysql='sed "s/\\\\040/ /g" ~/.mysql_history | fzf'
alias gs='git status'
alias gp='git pull'
alias gf='git fetch'
alias gc='git checkout'
alias ca='claude agents'
alias cb='claude --bg'
alias tf='tmux attach -t "=$(tmux ls -F "#{session_name}" | fzf)"'


alias switch-zsh='mv ~/.zshrc2 ~/.zshrc-tmp; mv ~/.zshrc ~/.zshrc2; mv ~/.zshrc-tmp ~/.zshrc'

alias hdr='mpv --vo=gpu-next --target-colorspace-hint --gpu-api=vulkan'

# Quick mic test: rec (Ctrl+C to stop, overwrites the previous take), then play
alias rec='pw-record --target alsa_input.usb-Shure_Inc_Shure_MV7-00.mono-fallback --channels 1 ~/tmp/rec.wav'
alias play='pw-play /tmp/rec.wav'

# Copy the path of the Nth most recent screenshot (default: the latest) to the clipboard
# Pasting that path in Claude Code attaches the image (ghostty binds ctrl+v to a text paste)
function cpsc() {
  local n=${1:-1}
  local -a screenshots=("$HOME/Pictures/Screenshots"/*.png(N.om))

  if [[ $n != <1-> ]]; then
    echo "Usage: cpsc [N]  (1 = latest screenshot, 2 = the one before, ...)"
    return 1
  fi
  if (( n > ${#screenshots} )); then
    echo "Only ${#screenshots} screenshot(s) in ~/Pictures/Screenshots"
    return 1
  fi

  wl-copy "${screenshots[n]}" && echo "Copied: ${screenshots[n]:t}"
}

# Convert a markdown file to PDF with md-to-pdf, using the system Chrome
# mdtopdf <file.md> [output.pdf]  (default: next to the .md, same name with .pdf)
function mdtopdf() {
  local md=$1 pdf=$2 cfg ret
  local -a opts=(--launch-options '{"executablePath":"/usr/bin/google-chrome","args":["--no-sandbox"]}')

  if [[ $# -lt 1 || $# -gt 2 || ! -f $md ]]; then
    echo "Usage: mdtopdf <file.md> [output.pdf]"
    return 1
  fi

  # Relative images are served from cwd: use the .md folder when the file lives outside cwd
  [[ ${md:A} == ${PWD:A}/* ]] || opts+=(--basedir "${md:A:h}")

  if [[ -n $pdf ]]; then
    [[ $pdf == *.pdf ]] || pdf+=.pdf
    pdf=${pdf:A}
    # md-to-pdf has no output flag: pass the destination through a temporary config file
    cfg=$(mktemp --suffix=.json) || return 1
    node -e 'console.log(JSON.stringify({dest: process.argv[1]}))' "$pdf" > $cfg
    opts+=(--config-file $cfg)
  else
    pdf=${md:r}.pdf
  fi

  # </dev/null: md-to-pdf converts stdin instead of the file whenever stdin isn't a terminal
  PUPPETEER_SKIP_DOWNLOAD=1 npx --yes md-to-pdf $md $opts </dev/null
  ret=$?
  [[ -n $cfg ]] && rm -f $cfg
  (( ret == 0 )) && echo "PDF: $pdf"
  return $ret
}

# Check if zig exist
if [ ! -d "$HOME/zig" ]; then
  alias zig="$HOME/zig/zig"
else 
  alias zig="echo "$HOME/zig does not exist.""
fi

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

cbg() {
  local prompt name out id
  read -r "prompt?Prompt : "
  read -r "name?Titre  : "
  [[ -z $name ]] && { echo "Titre requis"; return 1; }
  out=$(claude --bg -n "$name" ${prompt:+"$prompt"}) || { print -r -- "$out"; return 1; }
  print -r -- "$out"
  id=$(print -r -- "$out" | awk '/claude attach/ {print $3; exit}')
  [[ -n $id ]] && claude attach "$id"
}


# # Display ASCII art matching terminal width on startup (new windows only)
# if [[ -o interactive && -z "$ASCII_ART_SHOWN" && -z "$SSH_CONNECTION" ]]; then
#   export ASCII_ART_SHOWN=1
#
#   # Get terminal width
#   term_width=$COLUMNS
#
#   # Round DOWN to nearest multiple of 5
#   art_width=$(( term_width / 5 * 5 ))
#
#   # Only display if width is between 40 and 200
#   if (( art_width >= 40 && art_width <= 200 )); then
#     art_file="$MY_ZSH_CONFIG_FOLDER_PATH/img1/img1-${art_width}.txt"
#
#     if [[ -f "$art_file" ]]; then
#       cat "$art_file"
#       read -k1 first_key
#       clear
#
#       # Only preserve keystroke if it's not Escape or whitespace
#       if [[ "$first_key" != $'\e' && "$first_key" != " " && "$first_key" != $'\t' && "$first_key" != $'\n' ]]; then
#         print -z "$first_key"
#       fi
#     fi
#   fi
# fi

# Play ASCII art animation on startup (~30fps)
if [[ -o interactive && -z "$ASCII_ART_SHOWN" && -z "$SSH_CONNECTION" ]]; then
  export ASCII_ART_SHOWN=1

  ascii_frames_dir="$MY_ZSH_CONFIG_FOLDER_PATH/gif-ascii/ascii-frames"

  if [[ -d "$ascii_frames_dir" ]]; then
    # Switch to alternate screen buffer and hide cursor
    tput smcup
    tput civis

    printf '\033[2J'
    local key_pressed=""
    while true; do
      for frame in "$ascii_frames_dir"/frame_*.txt(n); do
        printf '\033[H'
        cat "$frame"
        # Wait 33ms for a keypress; if pressed, stop the loop
        if read -t 0.033 -k1 key_pressed; then
          break 2
        fi
      done
    done

    # Restore cursor and switch back to normal screen
    tput cnorm
    tput rmcup

    # Preserve keystroke if it's not Escape or whitespace
    if [[ "$key_pressed" != $'\e' && "$key_pressed" != " " && "$key_pressed" != $'\t' && "$key_pressed" != $'\n' ]]; then
      print -z "$key_pressed"
    fi
  fi
fi
