{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  imports = [
    inputs.nix-index-database.darwinModules.nix-index
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nix.channel.enable = false;

  security.pam.services.sudo_local = {
    enable = true;
    touchIdAuth = true;
  };

  home-manager = {
    backupFileExtension = "hm-backup";
    useGlobalPkgs = true;
    useUserPackages = true;
  };

  homebrew = {
    enable = true;
    enableZshIntegration = true;
    onActivation.cleanup = "zap";

    masApps.Amphetamine = 937984704;

    casks = [
      "betterdisplay"
      "scroll-reverser"
    ];
  };

  programs.zsh.enable = true;

  programs.zsh.interactiveShellInit = lib.mkAfter ''
    typeset -g -A key
    [[ -n "$terminfo[kdch1]" ]] && key[Delete]=$terminfo[kdch1]
    [[ -n "$terminfo[khome]" ]] && key[Home]=$terminfo[khome]
    [[ -n "$terminfo[kend]" ]] && key[End]=$terminfo[kend]
    [[ -n "$terminfo[kcuu1]" ]] && key[Up]=$terminfo[kcuu1]
    [[ -n "$terminfo[kcud1]" ]] && key[Down]=$terminfo[kcud1]

    # Default key bindings
    [[ -n ''${key[Delete]} ]] && bindkey "''${key[Delete]}" delete-char
    [[ -n ''${key[Home]} ]] && bindkey "''${key[Home]}" beginning-of-line
    [[ -n ''${key[End]} ]] && bindkey "''${key[End]}" end-of-line
    [[ -n ''${key[Up]} ]] && bindkey "''${key[Up]}" up-line-or-search
    [[ -n ''${key[Down]} ]] && bindkey "''${key[Down]}" down-line-or-search
  '';

  programs.nix-index = {
    enable = true;
    package = inputs.nix-index-database.packages.${system}.nix-index-with-small-db;
  };
}
