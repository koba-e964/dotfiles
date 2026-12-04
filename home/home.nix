{ config, pkgs, ... }:

{
    imports = [
        ./ripgrep
    ];

    home.username = builtins.getEnv "USER";
    home.homeDirectory = builtins.getEnv "HOME";

    home.stateVersion = "24.05";
    home.sessionPath = [
        "$HOME/.cargo/bin"
        "$HOME/.local/bin"
    ];

    programs = {
        zsh = import ./zsh;
        git = import ../common/git;
        zoxide = {
            enable = true;
        };
    };

    home.packages = with pkgs; [
        delta
        fd
        stow
        pre-commit
        podman
        opam
        codeberg-cli
        ruff
        pypy3
        curl
    ];
}
