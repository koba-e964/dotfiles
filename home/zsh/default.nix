{
    enable = true;
    localVariables = {
        ABBR_SET_EXPANSION_CURSOR = 1;
    };
    zsh-abbr = {
        enable = true;
        abbreviations = {
            # convenience
            ez = "exec zsh";
            ro = "chmod a-w";
            ll = "ls -l";
            lla = "ls -al";
            dush = "du -sh *";
            dt = "TZ=Asia/Tokyo date";
            genpass = "</dev/urandom LC_ALL=C tr -dc '[:alnum:]' | fold -w 20 | head -n 1";

            # docker / podman
            d = "podman";

            # git
            g = "git";
            gco = "git commit";
            gnew = "git fetch --prune && git switch --detach origin/HEAD";
            gupd = "git fetch --prune && git rebase --onto origin/HEAD --autostash origin/HEAD";
            ga = "git add";
            gaa = "git add --all";
            gd = "git diff";
            gl = "git log";
            gush = "git push && git push --tags";
            gushf = "git push --force-with-lease --force-if-includes";
            gull = "git pull";
            gt = "git tag";
            gta = "git tag --annotate --sign";
            gdesc = "git describe --tags";
            gca = "git commit --amend";
            gfix = "git commit --fixup %";
            gsw = "git switch";
            gst = "git status";
            gbr = "git branch";
            gcsh = "git clone --depth=1";
            gprev = "git switch --detach HEAD~; %; git switch main";

            # GitHub
            ghpr = "gh pr create";

            # go

            # rust
            rc = "rustc";

            # nix
            nixapply = ''nix run .#home-manager --extra-experimental-features "nix-command flakes" -- switch --flake .#default --impure --extra-experimental-features "nix-command flakes"'';

            # Python
            py = "python3";
        };
    };

    history = {
        ignorePatterns = [
            "ls -l"
            "ls -la"
            "git log"
            "git status"
        ];
    };

    envExtra = ''
# Ensure nix is available across common install layouts.
if ! command -v nix >/dev/null 2>&1; then
  for nix_profile_script in \
    /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh \
    /nix/var/nix/profiles/default/etc/profile.d/nix.sh \
    "$HOME/.nix-profile/etc/profile.d/nix.sh" \
    /etc/profile.d/nix.sh
  do
    if [ -r "$nix_profile_script" ]; then
      source "$nix_profile_script"
      command -v nix >/dev/null 2>&1 && break
    fi
  done
  unset nix_profile_script
fi
    '';

    initContent = ''
zshaddhistory() {
  emulate -L zsh
  setopt extendedglob
  local line=''${1%%$'\n'}
  if [[ -n ''${HISTORY_IGNORE:-} ]]; then
    [[ $line != ''${~HISTORY_IGNORE} ]]
  else
    return 0
  fi
}

if type brew &>/dev/null; then
  FPATH=$(brew --prefix)/share/zsh-completions:$FPATH

  autoload -Uz compinit
  compinit
fi

# https://qiita.com/mikan3rd/items/d41a8ca26523f950ea9d

# git-promptの読み込み
source ~/.zsh/git-prompt.sh

# git-completionの読み込み
fpath=(~/.zsh $fpath)
zstyle ':completion:*:*:git:*' script ~/.zsh/git-completion.bash
autoload -Uz compinit && compinit

gwork() {
  local worktree_path="''${1}"
  local branch="''${worktree_path:t}"
  cd "$(git rev-parse --show-toplevel)" &&
    git worktree add --no-track -b "''${branch}" "''${worktree_path}" origin/HEAD
}

# プロンプトのオプション表示設定
GIT_PS1_SHOWDIRTYSTATE=true
GIT_PS1_SHOWUNTRACKEDFILES=true
GIT_PS1_SHOWSTASHSTATE=true
GIT_PS1_SHOWUPSTREAM=auto

# プロンプトの表示設定(好きなようにカスタマイズ可)
setopt PROMPT_SUBST ; PS1='%F{green}%n@%m%f: %F{cyan}%~%f %F{red}$(__git_ps1 "(%s)")%f
\$ '

export GPG_TTY=$(tty)
export PATH="/opt/homebrew/bin:$PATH"
export PATH="/opt/homebrew/opt/ruby/bin:$PATH"
export PATH="/opt/homebrew/opt/openssl@3/bin:$PATH"

# Go configuration
export GOPATH=$HOME/go
export GOBIN=$GOPATH/bin
export PATH=$PATH:$GOBIN

# dotnet
export PATH=$PATH:/usr/local/share/dotnet

# nodebrew
export PATH=$HOME/.nodebrew/current/bin:$PATH

# Activate the personal environment only outside an existing Python or Nix environment.
if [ -z "$VIRTUAL_ENV" ] && [ -z "$IN_NIX_SHELL" ] && [ -f "$HOME/local_python/bin/activate" ]; then
  source $HOME/local_python/bin/activate
fi
export PATH="/opt/homebrew/opt/postgresql@16/bin:$PATH"

# binaryen
export PATH="/Users/kobas-mac/Downloads/binaryen-version_120_b/bin:''${PATH}"

# gem
export PATH="/opt/homebrew/lib/ruby/gems/3.4.0/bin:''${PATH}"

# https://qiita.com/nishina555/items/63ebd4a508a09c481150
[[ -d ~/.rbenv  ]] && \
  export PATH=''${HOME}/.rbenv/bin:''${PATH} && \
  eval "$(rbenv init -)"

# bun completions
[ -s "/Users/kobas-mac/.bun/_bun" ] && source "/Users/kobas-mac/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# lean
source $HOME/.elan/env

if [ -f ~/.zshrc.local ]; then
  source ~/.zshrc.local
fi
    '';
}
