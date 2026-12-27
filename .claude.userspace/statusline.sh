#!/usr/bin/env bash
# Git and usage: folder, git info, model, context bar, plan limits, duration and changed lines.
# Main repo:  dotfiles on main* · Opus 5.5 │ ctx ████░░░░░░ 42% │ 5h 23% ↻15:30 7d 41% │ 12m │ +120 -34
# Worktree:   dotfiles ⑂ my-feature on my-feature* · Opus 5.5 │ ...
input=$(cat)
model=$(jq -r '.model.display_name' <<<"$input")
dir=$(jq -r '.workspace.current_dir' <<<"$input")
pct=$(jq -r '.context_window.used_percentage // 0 | floor' <<<"$input")
# cost=$(jq -r '.cost.total_cost_usd // 0' <<<"$input")
ms=$(jq -r '.cost.total_duration_ms // 0' <<<"$input")
added=$(jq -r '.cost.total_lines_added // 0' <<<"$input")
removed=$(jq -r '.cost.total_lines_removed // 0' <<<"$input")
# Plan limits: only on claude.ai plans, and only after the first API response.
five_pct=$(jq -r '.rate_limits.five_hour.used_percentage // empty | floor' <<<"$input")
five_reset=$(jq -r '.rate_limits.five_hour.resets_at // empty' <<<"$input")
week_pct=$(jq -r '.rate_limits.seven_day.used_percentage // empty | floor' <<<"$input")

reset='\033[0m'; dim='\033[2m'; blue='\033[34m'; magenta='\033[35m'
cyan='\033[36m'; green='\033[32m'; yellow='\033[33m'; red='\033[31m'
g() { git -C "$dir" --no-optional-locks "$@" 2>/dev/null; }

# Color for a percentage: green < 50%, yellow < 80%, red otherwise.
level() {
  if   [ "$1" -lt 50 ]; then printf '%s' "$green"
  elif [ "$1" -lt 80 ]; then printf '%s' "$yellow"
  else                       printf '%s' "$red"; fi
}

# Location: folder name, or repo name and worktree name in a linked worktree.
location="${blue}${dir##*/}${reset}"
if git_dir=$(g rev-parse --absolute-git-dir); then
  common_dir=$(cd "$dir" && cd "$(g rev-parse --git-common-dir)" && pwd -P)
  if [ "$git_dir" != "$common_dir" ]; then
    # Linked worktree: the common dir is <main repo>/.git (or <name>.git when bare).
    repo=${common_dir%/.git}; repo=${repo##*/}; repo=${repo%.git}
    wt=$(g rev-parse --show-toplevel); wt=${wt##*/}
    location="${blue}${repo}${reset} ${cyan}⑂ ${wt}${reset}"
  fi

  # Branch, or short commit hash when HEAD is detached.
  branch=$(g branch --show-current)
  [ -z "$branch" ] && branch="@$(g rev-parse --short HEAD)"
  dirty=""
  [ -n "$(g status --porcelain)" ] && dirty="*"
  location+=" on ${magenta}${branch}${dirty}${reset}"
fi

# Context bar: one block for each 10%.
filled=$((pct / 10)); bar=""
for i in $(seq 1 10); do
  if [ "$i" -le "$filled" ]; then bar+="█"; else bar+="░"; fi
done

# Plan limits: each window can be absent, so add only the windows that are present.
limits=""
if [ -n "$five_pct" ]; then
  limits+="5h $(level "$five_pct")${five_pct}%${reset}"
  [ -n "$five_reset" ] && limits+=" ${dim}↻$(date -r "$five_reset" +%H:%M)${reset}"
fi
if [ -n "$week_pct" ]; then
  [ -n "$limits" ] && limits+=" "
  limits+="7d $(level "$week_pct")${week_pct}%${reset}"
fi

sep=" ${dim}│${reset} "
out="${location} ${dim}·${reset} ${model}"
out+="${sep}ctx $(level "$pct")${bar} ${pct}%${reset}"
[ -n "$limits" ] && out+="${sep}${limits}"
# out+="${sep}$(printf '$%.2f' "$cost")"
out+="${sep}$((ms / 60000))m"
out+="${sep}${green}+${added}${reset} ${red}-${removed}${reset}"
printf '%b' "$out"
