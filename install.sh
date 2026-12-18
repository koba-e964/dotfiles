#!/bin/sh
set -eu

DIR=`realpath $(dirname $0)`

# 必要なツールをインストール
if [ "$(uname)" == "Darwin" ]; then
    # macOS
    if ! command -v brew >/dev/null; then
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
    brew install --yes --quiet \
        git openssl@3 git-lfs yq jq go git-crypt binutils binwalk openssh ghc graphviz llvm python@3 nodebrew sqlite rbenv ruby-build xz \
        uv ruby gnupg
    brew install --yes --cask font-hackgen
else
    # Linux
    true
fi
if ! command -v rustup >/dev/null; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
fi

if [ "$(uname)" == "Darwin" ]; then
    ./install-local-python.sh
fi

./git/install.sh

# https://nix.dev/manual/nix/2.33/installation/installing-binary
if ! command -v nix >/dev/null; then
    NIX_VERSION=2.33.0
    curl -L https://releases.nixos.org/nix/nix-${NIX_VERSION}/install | sh
    source /etc/zshrc
fi

nix run .#home-manager --extra-experimental-features "nix-command flakes" -- switch --flake .#default --impure --extra-experimental-features "nix-command flakes"

# シンボリックリンクを作成
stow --target="${HOME}" --verbose vscode cargo nix
stow --target="${HOME}" --verbose zed
stow --target="${HOME}" --verbose --no-folding llm-configs
if [ ! -L "${HOME}/.codex/AGENTS.md" ]; then
    echo "Expected ${HOME}/.codex/AGENTS.md to be a stow-managed symlink" >&2
    exit 1
fi

# VSCode extensions
# https://note.com/teitei_tk/n/n7204cb8d97c5
if command -v code >/dev/null; then
    for line in $(cat ./vscode-scripts/extensions);
    do
        code --install-extension $line
    done
    code --list-extensions >vscode-scripts/extensions
fi

# lean
if ! command -v elan >/dev/null; then
  (
    tmp=$(mktemp) || exit 1
    trap 'rm -f "${tmp}"' EXIT

    # 2026-12-18
    expected=fe4835498a003b59977ca91e4c2a359ae6636047d8e101e53913b7bcd4a70446c0e3610d38685c1c8abc164fbc906514

    curl -fsSL https://elan.lean-lang.org/elan-init.sh -o "${tmp}" &&
      printf '%s  %s\n' "${expected}" "${tmp}" | sha384sum -c - &&
      sh "${tmp}"
  )
fi

echo "Dotfiles setup complete!"
