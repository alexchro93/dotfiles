# Neovim

This config lives in `nvim/.config/nvim-fresh` and uses Neovim 0.12+.

## Machine setup

- On ARM64 Linux, install Neovim 0.12+ in `/opt` and link it into `/usr/local/bin`:

  ```bash
  curl -Lo /tmp/nvim-linux-arm64.tar.gz https://github.com/neovim/neovim/releases/latest/download/nvim-linux-arm64.tar.gz
  sudo tar -C /opt -xzf /tmp/nvim-linux-arm64.tar.gz
  sudo ln -sfn /opt/nvim-linux-arm64/bin/nvim /usr/local/bin/nvim
  hash -r
  nvim --version
  ```

  `hash -r` clears Bash's cached executable locations so it discovers the new `/usr/local/bin/nvim` symlink.

- Install `fd` for Snacks Explorer filtering: `sudo apt install fd-find`
  - Debian/Ubuntu installs the executable as `fdfind`; add a `fd` symlink if your setup does not already provide it:
    `sudo ln -sfn "$(command -v fdfind)" /usr/local/bin/fd`
  - Tree browsing works without `fd`, but typing a filename filter requires `fd` or `fdfind`. `fd` is for finding filenames and directories; ripgrep is for searching text inside files.

- Install build tools, unzip, and ripgrep (used by Snacks live grep): `sudo apt install build-essential clang unzip ripgrep`

- Install Rust/Cargo, then install the Tree-sitter CLI:
  `cargo install cargo-binstall --locked`
  `cargo binstall tree-sitter-cli`

## Use this config

Add this function to `~/.bashrc` (adjust the repo path if needed):

```bash
nvim() {
  PATH="$HOME/.cargo/bin:$PATH" \
  NVIM_APPNAME=nvim-fresh \
  XDG_CONFIG_HOME="$HOME/dotfiles/nvim/.config" \
  command nvim "$@"
}
```

The first launch downloads the plugins, Lua parser, and language server. Mason needs `unzip` to install StyLua.
