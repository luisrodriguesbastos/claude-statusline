Configure my Claude Code status line to show two lines:

Line 1: model name + effort level | context usage as a plain colored percentage number (no bar) | session cost
Line 2: current directory name only (not full path) | git branch | rate limit usage as a compact progress bar (10 chars wide, using █ for filled and ░ for empty) with percentage | 5-hour rate limit reset time converted to UTC-3 (Brazil time), formatted HH:MM

Add an emoji before each section (e.g. 🤖 model, 🧠 context, 💰 cost, 📁 directory, 🌿 branch, 📊 rate limit, ⏰ reset time).

Both the context percentage and the rate limit bar must have dynamic ANSI colors based on the percentage: green for 0-49%, yellow for 50-79%, red for 80%+.

Save the script to ~/.claude/statusline-command.sh (executable) and point statusLine.command at it from ~/.claude/settings.json, preserving any existing settings in that file.
