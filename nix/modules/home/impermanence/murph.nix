{ config, lib, ... }:

let
  toHomeRelativePath = import ../../../lib/to-home-relative-path.nix { inherit config lib; };
in
{
  imports = [
    ./direnv.nix
    ./fish.nix
    ./ssh.nix
    ./tmux.nix
    ./emacs.nix
    ./gpg.nix
    ./firefox.nix
    ./gh.nix
    ./hcloud.nix
    ./gnome-desktop.nix
    ./claude-code.nix
    ./codex.nix
    ./antigravity-cli.nix
    ./pi-coding-agent.nix
    ./chromium.nix
  ];

  home.persistence.main = {
    persistentStoragePath = "/persist";
    hideMounts = true;
    directories = [
      (toHomeRelativePath config.defaultDirectories.repositoriesDirectory)
      (toHomeRelativePath config.defaultDirectories.scratchDirectory)
      (toHomeRelativePath config.defaultDirectories.shareDirectory)
    ];
  };
}
