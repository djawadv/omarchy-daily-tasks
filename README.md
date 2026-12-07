# Daily Tasks (`d4c.daily-tasks`)

An [Omarchy](https://omarchy.org) shell bar-widget plugin for daily to-do lists:
- Displays completion progress directly on the top bar (`0/3`, `1/3`, etc.).
- Opens a keyboard-ready popup (`KeyboardPanel`) to add, complete, or delete tasks.
- Automatically resets each day at midnight, saving each day's checklist as `YYYY-MM-DD.md` in your configured folder (default: `~/Documents/djawad-s-vault/01 Daily Notes`).
- Watches the `.md` file for external edits (e.g., from Obsidian).

## Install (Single Command)

Prompts you for **both** where on the bar to place the widget and where to save your daily `.md` task files:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/djawadv/omarchy-daily-tasks/main/install.sh)
```

Or install directly via Omarchy's git plugin manager (prompts for bar placement during install, and prompts for your save folder the first time you open the widget):

```bash
omarchy plugin add https://github.com/djawadv/omarchy-daily-tasks.git --enable
```
