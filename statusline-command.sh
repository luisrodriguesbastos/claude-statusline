#!/bin/bash
input=$(cat)

model=$(echo "$input" | jq -r '.model.display_name')
effort=$(echo "$input" | jq -r '.effort.level // empty')
ctx_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty | if . != null then round else empty end')
cost=$(echo "$input" | jq -r '(.cost.total_cost_usd // .total_cost_usd // empty)')
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
rl_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty | if . != null then round else empty end')
rl_reset=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')

# color for a 0-100 percentage: green <50, yellow <80, red >=80
bar_color() {
  local p=$1
  if [ "$p" -ge 80 ]; then echo "31"
  elif [ "$p" -ge 50 ]; then echo "33"
  else echo "32"
  fi
}

# build a compact [####----] NN% bar (10 chars), colored
make_bar() {
  local p=$1
  local width=10
  local filled=$((p * width / 100))
  [ "$filled" -gt "$width" ] && filled=$width
  local empty=$((width - filled))
  local bar=
  for _ in $(seq 1 $filled 2>/dev/null); do bar="${bar}█"; done
  for _ in $(seq 1 $empty 2>/dev/null); do bar="${bar}░"; done
  bar="${bar} ${p}%"
  local color
  color=$(bar_color "$p")
  printf "\033[%sm%s\033[0m" "$color" "$bar"
}

# plain colored percentage number, no bar
make_pct() {
  local p=$1
  local color
  color=$(bar_color "$p")
  printf "\033[%sm%s%%\033[0m" "$color" "$p"
}

# --- line 1: model + effort | context usage | cost ---
label="🤖 $model"
[ -n "$effort" ] && label="$label [$effort]"

line1="$label"
if [ -n "$ctx_pct" ]; then
  line1="$line1 | 🧠 $(make_pct "$ctx_pct")"
fi
if [ -n "$cost" ]; then
  # awk em vez do printf embutido: no bash 3.2 (padrão do macOS) o prefixo
  # LC_NUMERIC=C não afeta o builtin, e em locale de vírgula decimal o
  # valor sai como 0,00
  cost_fmt=$(LC_ALL=C awk -v c="$cost" 'BEGIN{printf "%.2f", c}' 2>/dev/null)
  line1="$line1 | 💰 \$${cost_fmt}"
fi

# --- line 2: cwd | git branch | rate limit bar | 5h reset in UTC-3 ---
branch=""
if [ -n "$cwd" ]; then
  branch=$(git -C "$cwd" --no-optional-locks rev-parse --abbrev-ref HEAD 2>/dev/null)
  [ "$branch" = "HEAD" ] && branch=""
fi

line2="📁 ${cwd:+$(basename "$cwd")}"
[ -z "$cwd" ] && line2="📁 ?"
[ -n "$branch" ] && line2="$line2 | 🌿 $branch"
if [ -n "$rl_pct" ]; then
  line2="$line2 | 📊 $(make_bar "$rl_pct")"
fi
if [ -n "$rl_reset" ] && [ -z "${rl_reset//[0-9]/}" ]; then
  reset_epoch=$((rl_reset - 10800))
  # BSD date (macOS) usa -r <epoch>; GNU date (Linux) usa -d @<epoch>
  reset_utc3=$(date -u -r "$reset_epoch" +%H:%M 2>/dev/null || date -u -d "@$reset_epoch" +%H:%M 2>/dev/null)
  [ -n "$reset_utc3" ] && line2="$line2 | ⏰ ${reset_utc3} (UTC-3)"
fi

printf "%s\n%s" "$line1" "$line2"
