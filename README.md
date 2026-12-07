# Daymark

A lightweight daily to-do list widget for the [Omarchy](https://omarchy.org) top bar. Add tasks, check them off, and keep every day's checklist saved as a clean Markdown file (`YYYY-MM-DD.md`) in your notes or Obsidian vault.

## Screenshots

| Top Bar (Idle) | Top Bar (Active) |
| --- | --- |
| ![Daymark bar widget idle](assets/bar-idle.png) | ![Daymark bar widget active](assets/bar-active.png) |

![Daymark popup](assets/popup.png)

## Features

- **Progress on the bar**: Displays `done/total` (e.g., `0/3`, `1/3`) right on the top bar.
- **Keyboard-ready popup**: Click the widget to open a theme-aware `KeyboardPanel` with instant focus on the task input.
- **Daily automatic reset**: Rolls over at midnight to a fresh `YYYY-MM-DD.md` file while keeping previous days saved in your vault.
- **Markdown & Obsidian friendly**: Saves standard `- [ ]` / `- [x]` checklists and watches the file for external edits.
- **Built-in first-run setup**: Greets you on first open to pick where your `.md` files are saved (and lets you update the folder anytime via the `󰒓` settings button).

## Install

Install with a single Omarchy command (automatically asks where on the bar you want the widget):

```bash
omarchy plugin add https://github.com/djawadv/omarchy-daily-tasks.git --enable
```

## First-Time Setup

1. Click the **Daymark** icon on your top bar.
2. You'll be greeted with a prompt to choose your daily tasks folder (default: `~/Documents/djawad-s-vault/01 Daily Notes`).
3. Click **Save & Start** and begin adding tasks.

Each day's tasks are stored as `<your-folder>/YYYY-MM-DD.md`:

```markdown
# Daymark — 2026-12-07

- [ ] Review pull requests
- [x] Ship Daily Tasks widget
```
