# Daily Tasks (`d4c.daily-tasks`)

An [Omarchy](https://omarchy.org) shell bar-widget plugin for daily to-do lists:
- Displays completion progress directly on the top bar (`0/3`, `1/3`, etc.).
- Opens a keyboard-ready popup (`KeyboardPanel`) to add, complete, or delete tasks.
- Automatically resets each day at midnight, saving each day's checklist as `YYYY-MM-DD.md` in your configured folder (default: `~/Documents/djawad-s-vault/01 Daily Notes`).
- Watches the `.md` file for external edits (e.g., from Obsidian).

## Install (Single Command)

Using Omarchy's built-in git plugin installer (prompts you for bar placement):

```bash
omarchy plugin add https://github.com/djawadv/omarchy-daily-tasks.git --enable
```

Then click the gear icon (`󰒓`) in the Daily Tasks popup to set your save folder (or run `~/.config/omarchy/plugins/d4c.daily-tasks/setup.sh` to configure both the save folder and bar section interactively in the terminal).
