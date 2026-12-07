# Dotfiles

A collection of my dotfiles, mainly for using Neovim.

## Machine setup

### Neovim

#### Configs

The main config being developed name is `nvim/.config/nvim-fresh` and uses Neovim 0.12+.

#### Release version

On ARM64 Linux, install Neovim 0.12+ in `/opt` and link it into `/usr/local/bin`:

```bash
curl -Lo /tmp/nvim-linux-arm64.tar.gz https://github.com/neovim/neovim/releases/latest/download/nvim-linux-arm64.tar.gz
sudo tar -C /opt -xzf /tmp/nvim-linux-arm64.tar.gz
sudo ln -sfn /opt/nvim-linux-arm64/bin/nvim /usr/local/bin/nvim
hash -r
nvim --version
```

`hash -r` clears Bash's cached executable locations so it discovers the new `/usr/local/bin/nvim` symlink.

#### Development version (alongside the release)

Build upstream development sources in a separate checkout and install them under `~/.local/opt/nvim-dev`. This keeps `/usr/local/bin/nvim` untouched and gives the development build its own matching runtime files. See [Neovim's build instructions](https://github.com/neovim/neovim/blob/master/BUILD.md).

Install the build prerequisites on Debian/Ubuntu if needed:

```bash
sudo apt install ninja-build gettext cmake curl build-essential git
```

Clone, build, and install without `sudo`:

```bash
mkdir -p "$HOME/gh"
git clone https://github.com/neovim/neovim.git "$HOME/gh/neovim"
cd "$HOME/gh/neovim"

make CMAKE_BUILD_TYPE=RelWithDebInfo \
     CMAKE_INSTALL_PREFIX="$HOME/.local/opt/nvim-dev"
cmake --install build

mkdir -p "$HOME/.local/bin"
ln -s "$HOME/.local/opt/nvim-dev/bin/nvim" "$HOME/.local/bin/nvim-dev"
```

`RelWithDebInfo` enables optimizations and debug symbols. If `~/.local/bin` is not already on your `PATH`, add this to `~/.bashrc` and run it in the current shell:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Run the versions independently:

```bash
/usr/local/bin/nvim --version  # Release
nvim-dev --version             # Development build
nvim-dev --clean               # Try it without user config or plugins
```

The separate installation prefix isolates runtime files, not user configuration or plugin/data directories. Use `NVIM_APPNAME=nvim-dev nvim-dev` for an isolated profile using `~/.config/nvim-dev` and separate data, cache, and state directories. It does not automatically load this repo's config; see below to use that config with the development build. Do not globally set `VIMRUNTIME` or use `sudo make install` for this build.

To update the development build:

```bash
cd "$HOME/gh/neovim"
git pull --ff-only
make CMAKE_BUILD_TYPE=RelWithDebInfo \
     CMAKE_INSTALL_PREFIX="$HOME/.local/opt/nvim-dev"
cmake --install build
```

`--ff-only` advances the checkout only when no merge is needed; it stops if local and upstream commits have diverged.

### Other dependencies

- Install `fd` for Snacks Explorer filtering: `sudo apt install fd-find`
  - Debian/Ubuntu installs the executable as `fdfind`; add a `fd` symlink if your setup does not already provide it:
    `sudo ln -sfn "$(command -v fdfind)" /usr/local/bin/fd`
  - Tree browsing works without `fd`, but typing a filename filter requires `fd` or `fdfind`. `fd` is for finding filenames and directories; ripgrep is for searching text inside files.

- Install build tools, unzip, and ripgrep (used by Snacks live grep): `sudo apt install build-essential clang unzip ripgrep`

- Install Rust/Cargo, then install the Tree-sitter CLI:
  `cargo install cargo-binstall --locked`
  `cargo binstall tree-sitter-cli`

## Use this config

Ensure `~/.config/nvim-fresh` is symlinked to this repo's `nvim/.config/nvim-fresh` directory. Neovim finds it through `NVIM_APPNAME`.

Add this function to `~/.bashrc`:

```bash
nvim() {
  NVIM_APPNAME=nvim-fresh command nvim "$@"
}
```

To launch the development build with the same config:

```bash
nvim-dev() {
    NVIM_APPNAME=nvim-fresh command nvim-dev "$@"
}
```

This intentionally shares the release profile's plugins and data; use the isolated `nvim-dev` profile described above to keep them separate.

The first launch downloads the plugins, Lua and Rust parsers, and language servers. Mason needs `unzip` to install StyLua.

# tmux

## Machine setup

Install tmux, GNU Stow, Git, and Bash using your system's package manager. From the repository root, preview and then create the `~/.tmux.conf` symlink:

```bash
stow --simulate --verbose --target="$HOME" tmux
stow --target="$HOME" tmux
```

If Stow reports an existing `~/.tmux.conf` conflict, back up or move that file before retrying.

The config initializes [TPM Redux](https://github.com/RyanMacG/tpm-redux). Install it at the expected path:

```bash
git clone https://github.com/RyanMacG/tpm-redux.git ~/.tmux/plugins/tpm-redux
```

Start a new session with `tmux`. If tmux is already running, reload the config:

```bash
tmux source-file ~/.tmux.conf
```

Inside tmux, you can also reload with `Ctrl+s`, then `r`.

