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

Then stow the configured packages:

```bash
./install
```

Agent instructions, skills, and Pi configuration are maintained separately in [vahor/agents](https://github.com/vahor/agents), checked out at `agents/` as a Git submodule. The `agents` package remains in `STOW_FOLDERS`, so `./install` stows it alongside the other packages.

```sh
git submodule update --init --recursive agents
```

See `agents/README.md` for the instruction and skill layout plus the Codex and Pi links. Pi keeps sessions, credentials, and other runtime state directly in `~/.pi`, while its settings come from the submodule. Update agent content inside the submodule, then record its new commit in dotfiles.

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
  zsh -n zsh/.zprofile zsh/.zshrc zsh/base.zsh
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
