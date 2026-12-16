# Dotfiles

A collection of my dotfiles, mainly for using Neovim.

## Machine setup

### Neovim

#### Configs

The main config being developed is `nvim/.config/nvim-fresh` and uses Neovim 0.12+.

### Linux (Ubuntu) Installation

#### Dependencies

- `sudo apt install build-essential clang unzip ninja-build gettext cmake curl git ripgrep fd-find`
    - `sudo ln -sfn "$(command -v fdfind)" /usr/local/bin/fd`
- `cargo install cargo-binstall --locked`
- `cargo binstall tree-sitter-cli`

#### Release Version

On ARM64 Linux, install Neovim 0.12+ in `/opt` and link it into `/usr/local/bin`:

```bash
curl -fLo /tmp/nvim-linux-arm64.tar.gz https://github.com/neovim/neovim/releases/latest/download/nvim-linux-arm64.tar.gz && \
sudo tar -C /opt -xzf /tmp/nvim-linux-arm64.tar.gz && \
sudo ln -sfn /opt/nvim-linux-arm64/bin/nvim /usr/local/bin/nvim && \
hash -r && \
nvim --version
```

`hash -r` clears Bash's cached executable locations so it discovers the new `/usr/local/bin/nvim` symlink.

#### Development Version (alongside the release)

Build upstream development sources in a separate checkout and install them under `~/.local/opt/nvim-dev`. This keeps `/usr/local/bin/nvim` untouched and gives the development build its own matching runtime files. See [Neovim's build instructions](https://github.com/neovim/neovim/blob/master/BUILD.md).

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

In your `.bashrc` create a function to launch these versions of Neovim:

```bash
nvim() {
  NVIM_APPNAME=nvim-fresh command nvim "$@"
}

nvim-dev() {
    NVIM_APPNAME=nvim-fresh command nvim-dev "$@"
}
```

Run the versions independently:

```bash
/usr/local/bin/nvim --version  # Release
nvim-dev --version             # Development build
nvim-dev --clean               # Try it without user config or plugins
```

To update the development build:

```bash
cd "$HOME/gh/neovim"
git pull --ff-only
make CMAKE_BUILD_TYPE=RelWithDebInfo \
     CMAKE_INSTALL_PREFIX="$HOME/.local/opt/nvim-dev"
cmake --install build
```

`--ff-only` advances the checkout only when no merge is needed; it stops if local and upstream commits have diverged.

### Windows Installation

#### Dependencies

- Rust should be installed on the system: https://rust-lang.org/tools/install/
- Zig version matching [Neovim](https://github.com/neovim/neovim/blob/master/BUILD.md#build-prerequisites)

- `winget install --id "BurntSushi.ripgrep.MSVC"`
- `winget install --id "sharkdp.fd"`
- `Set-ExecutionPolicy Unrestricted -Scope Process; iex (iwr -UseBasicParsing "https://raw.githubusercontent.com/cargo-bins/cargo-binstall/main/install-from-binstall-release.ps1").Content`
- `cargo binstall tree-sitter-cli`

#### Development Version

```pwsh
$commit = (git rev-parse --short=12 HEAD).Trim()
$installRoot = Join-Path $env:LOCALAPPDATA "Programs\Neovim\arm64\$commit"
$buildDir = Join-Path (Get-Location).Path "build\arm64-$commit"

# Remove the old generated dependency build/cache, if present
if (Test-Path .\.deps) { Remove-Item -Recurse -Force .\.deps }

# Configure and build ARM64 dependencies
cmake -S cmake.deps -B .deps -A ARM64
cmake --build .deps --config RelWithDebInfo

# Configure and build Neovim for this commit and install location
cmake -S . -B $buildDir -A ARM64 "-DCMAKE_INSTALL_PREFIX=$installRoot"
cmake --build $buildDir --config RelWithDebInfo
cmake --install $buildDir --config RelWithDebInfo
```

Add `%USERPROFILE\Bin` to PATH and create `nvim.cmd` in this directory:

```cmd
@echo off
setlocal
set "NVIM_APPNAME=nvim-fresh"
"C:\Users\achrostowski\AppData\Local\Programs\Neovim\arm64\4fe31d8fbb06\bin\nvim.exe" %*
exit /b %errorlevel%
```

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

