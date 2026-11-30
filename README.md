# Neovim

This config lives in `nvim/.config/nvim-fresh` and uses Neovim 0.12+.

## Machine setup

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
