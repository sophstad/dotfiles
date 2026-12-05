# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/).

## New machine

```sh
brew install chezmoi
chezmoi init --apply sophstad/dotfiles
```

## Local config

Create `~/.config/chezmoi/chezmoi.toml` (or let `chezmoi init` prompt if a config template is added):

```toml
sourceDir = "~/.dotfiles" # optional, if you keep the repo here

[data]
  profile = "personal" # or "work"
  name = ""
  email = "you@example.com"
```
