# Dotfiles

Personal dotfiles managed with GNU Stow.

## Fresh setup

Install Homebrew manually first:

Then,

Clone this repo:

```bash
git clone --recurse-submodules git@github.com:vahor/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

If the repo was cloned without submodules:

```bash
git submodule update --init
```

Install Homebrew packages from the Brewfile:

```bash
cd brew
./install
cd ..
```

The `codex` package links [hooks.json](codex/.codex/hooks.json) into `~/.codex/`. If you already have a hooks file, move it aside and merge any custom hooks into the tracked file before stowing.

Then stow the configured packages:

```bash
./install
```

Codex instructions and skills are maintained separately in [vahor/agents](https://github.com/vahor/agents), checked out at `agents/` as a Git submodule. The `agents` package remains in `STOW_FOLDERS`, so `./install` stows it alongside the other packages.

```sh
git submodule update --init --recursive agents
```

See `agents/README.md` for the instruction and skill layout and Codex links. Update agent content inside the submodule, then record its new commit in dotfiles.

## Codex CLI status line

The [status line](bin/.local/bin/codex-statusline) shows the linked Git worktree name next to the model. The directory after the model stays at the session root. It uses Bun and Git from `PATH`.

After stowing `bin` and `codex`, merge these settings into the corresponding sections of `~/.codex/config.toml` and restart Codex. The experimental provider replaces the built-in footer.

```toml
[features]
tui_extensions_statusline = true

[mcp_servers.worktree_status]
command = "codex-statusline"

[tui]
status_line_provider = { server = "worktree_status", tool = "footer" }
```

Review the hooks in `/hooks`. The `SessionStart` hook loads Rex terminal context when available. The `PreToolUse` hook runs `codex-statusline --track` to follow work outside the session root.

The hook caches one directory per thread under `$XDG_CACHE_HOME/codex-statusline` (default `~/.cache/codex-statusline`). It uses the latest command's working directory, a leading literal `cd` or `git -C`, or the first file in a patch. It cannot follow directory changes inside scripts.

## Shell startup benchmark

Preferred:

```bash
hyperfine 'zsh -i -c exit'
```

To debug zsh performance, use:

```sh
# in zshrc
zmodload zsh/zprof

...

zprof
```

then run zsh

Perfs as of 2026-12-07:

```
Benchmark 1: zsh -i -c exit (32 runs)
                mean     ±       σ          min     …     max
  Wall Time     91.0 ms  ±     3.7 ms      85.8 ms  …   100.6 ms

```

## Nvim startup benchmark

Preferred:

```bash
hyperfine 'nvim -c quitall'
```

then run nvim

Perfs as of 2026-12-07:

```
Benchmark 1: nvim -c quitall (32 runs)
                mean     ±       σ          min     …     max
  Wall Time     92.2 ms  ±     3.5 ms      88.4 ms  …   107.6 ms
```


## Adding a new Stow package

1. Create a new package directory in this repo:

   ```bash
   mkdir newapp
   ```

2. Add files using the home-relative layout. For hidden targets, use the target path inside the package:

   ```text
   newapp/.config/newapp/config.toml -> ~/.config/newapp/config.toml
   newapp/.newapp/config             -> ~/.newapp/config
   ```

3. Add the package name to `STOW_FOLDERS` in `init`.

4. Simulate or run stow carefully:

   ```bash
   stow --simulate --dotfiles newapp
   ./install
   ```

## Maintenance checklist

- Before committing, inspect:

  ```bash
  git status --short --ignored
  ```

- Make sure runtime files are ignored rather than tracked.
- For shell changes:

  ```bash
  zsh -n zsh/.zprofile zsh/.zshrc
  zsh -df -i -c 'source "$HOME/.dotfiles/zsh/.zshrc"; echo shell-ok'
  ```

- For tmux changes:

  ```bash
  tmux source-file ~/.tmux.conf
  ```

- For Neovim changes:

  ```bash
  nvim --headless +qa
  ```
