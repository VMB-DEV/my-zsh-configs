#!/usr/bin/env bash
# =============================================================================
#  1. link ~/.claude (symlink) :
#       ln -sf ~/my-zsh-configs/statusline-command.sh ~/.claude/statusline-command.sh
#  2. chmod +x ~/my-zsh-configs/statusline-command.sh
#  3. in ~/.claude/settings.json :
#       "statusLine": {
#         "type": "command",
#         "command": "bash ~/.claude/statusline-command.sh"
#       }
# =============================================================================

input=$(cat)

# Log input once for inspection
[ ! -f /tmp/.claude_sl_input.json ] && echo "$input" > /tmp/.claude_sl_input.json

cwd=$(echo "$input" | jq -r '.cwd')
model_id=$(echo "$input" | jq -r '.model.id // empty')
model_name=$(echo "$input" | jq -r '.model.display_name // empty')
effort=$(echo "$input" | jq -r '.effort.level // empty')
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')

# Shorten home directory to ~
home_dir="$HOME"
display_dir="${cwd/#$home_dir/\~}"

# Git branch and status (skip optional locks to avoid hangs)
git_branch=""
git_status_flags=""
if git_out=$(git -C "$cwd" --no-optional-locks branch --show-current 2>/dev/null); then
  git_branch="$git_out"
  # Collect status indicators
  git_flags=$(git -C "$cwd" --no-optional-locks status --porcelain 2>/dev/null)
  if [ -n "$git_flags" ]; then
    git_status_flags="*"
  fi
  ahead=$(git -C "$cwd" --no-optional-locks rev-list @{u}..HEAD --count 2>/dev/null)
  behind=$(git -C "$cwd" --no-optional-locks rev-list HEAD..@{u} --count 2>/dev/null)
  [ "${ahead:-0}" -gt 0 ] 2>/dev/null && git_status_flags="${git_status_flags}⇡${ahead}"
  [ "${behind:-0}" -gt 0 ] 2>/dev/null && git_status_flags="${git_status_flags}⇣${behind}"
fi

# Return ANSI color prefix based on percentage thresholds
pct_color() {
  local pct
  pct=$(printf "%.0f" "$1")
  if [ "$pct" -ge 90 ]; then
    printf '\033[31m'   # red
  elif [ "$pct" -ge 80 ]; then
    printf '\033[38;5;208m'   # orange
  elif [ "$pct" -ge 70 ]; then
    printf '\033[33m'   # yellow
  else
    printf '\033[90m'   # gray
  fi
}
RESET=$'\033[0m'
DIM=$'\033[2m'
BOLD_YELLOW=$'\033[1;33m'
GREEN=$'\033[32m'
BLUE=$'\033[34m'
MAGENTA=$'\033[35m'
GRAY=$'\033[90m'
DARK_GRAY=$'\033[38;5;240m'
ORANGE=$'\033[38;5;208m'
MODEL_HL=$'\033[1;31m'    # bold red
EFFORT_HL=$'\033[1;95m'   # bold pink

# Print items separated by " / ": the selected one highlighted, the rest dark gray
# Usage: pick_list <selected> <highlight color> <item>...
pick_list() {
  local selected="$1" hl="$2" out="" item color
  shift 2
  for item in "$@"; do
    color="$DARK_GRAY"
    [ "${item,,}" = "$selected" ] && color="$hl"
    out="${out:+${out}${DARK_GRAY} / ${RESET}}${color}${item}${RESET}"
  done
  printf "%s" "$out"
}

# 20-cell bar, one cell per 5%: light gray fill on a dark gray track
BAR=$'\033[38;5;250;48;5;237m'
progress_bar() {
  local pct filled i bar
  pct=$(printf "%.0f" "$1")
  [ "$pct" -gt 100 ] && pct=100
  [ "$pct" -lt 0 ] && pct=0
  filled=$(( pct / 5 ))
  bar="$BAR"
  for ((i = 0; i < filled; i++)); do bar+="█"; done
  for ((i = filled; i < 20; i++)); do bar+=" "; done
  printf "%s%s" "$bar" "$RESET"
}

# "label:NN% ██████░░░░..." colored by threshold
pct_part() {
  local label="$1" pct="$2" suffix="$3"
  printf "%s%s:%.0f%%%s%s %s" "$(pct_color "$pct")" "$label" "$pct" "$suffix" "$RESET" "$(progress_bar "$pct")"
}

line1=()
line2=()
line3=()

# Line 1: user@host | dir | branch
line1+=("${BOLD_YELLOW}${USER:-$(id -un)}@$(hostname -s)${RESET}")
line1+=("${BLUE}${display_dir}${RESET}")

if [ -n "$git_branch" ]; then
  git_part="⎇  ${git_branch}"
  git_color="$GREEN"
  if [ -n "$git_status_flags" ]; then
    git_part="${git_part} [${git_status_flags}]"
    git_color="$MAGENTA"
  fi
  line1+=("${git_color}${git_part}${RESET}")
fi

# Line 2: model family | effort level, selected ones highlighted
family=""
case "${model_id,,} ${model_name,,}" in
  *fable*)  family="fable" ;;
  *opus*)   family="opus" ;;
  *sonnet*) family="sonnet" ;;
  *haiku*)  family="haiku" ;;
esac
line2+=("$(pick_list "$family" "$MODEL_HL" Fable Opus Sonnet Haiku)")
line2+=("$(pick_list "${effort,,}" "$EFFORT_HL" low medium high xhigh max)")

# Line 3: mode | hour | ctx | quota 5h | quota 7d
# Vim mode (built-in indicator hidden via hideVimModeIndicator)
vim_mode=$(echo "$input" | jq -r '.vim.mode // empty')
if [ -n "$vim_mode" ]; then
  case "$vim_mode" in
    INSERT) vim_color="$ORANGE" ;;
    VISUAL*) vim_color="$MAGENTA" ;;
    *) vim_color="$BLUE" ;;
  esac
  line3+=("${GRAY}--${RESET} ${vim_color}${vim_mode}${RESET} ${GRAY}--${RESET}")
fi

line3+=("${DIM}$(date +%H:%M)${RESET}")

[ -n "$used_pct" ] && line3+=("$(pct_color "$used_pct")$(printf "ctx:%.0f%%" "$used_pct")${RESET}")

five_hour_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
five_hour_reset=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
seven_day_pct=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')

if [ -n "$five_hour_pct" ]; then
  reset_str=""
  [ -n "$five_hour_reset" ] && reset_str=" ($(date -d "@${five_hour_reset}" +%H:%M))"
  line3+=("$(pct_part 5h "$five_hour_pct" "$reset_str")")
fi
[ -n "$seven_day_pct" ] && line3+=("$(pct_part 7d "$seven_day_pct")")

sep="${DIM} | ${RESET}"
join_parts() {
  local out=""
  for part in "$@"; do
    out="${out:+${out}${sep}}${part}"
  done
  printf "%s" "$out"
}

printf "%s\n%s\n%s" "$(join_parts "${line1[@]}")" "$(join_parts "${line2[@]}")" "$(join_parts "${line3[@]}")"
