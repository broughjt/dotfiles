{ config, lib, ... }:

let
  toHomeRelativePath = import ../../../lib/to-home-relative-path.nix { inherit config lib; };
in
{
  home.persistence.main.directories = [
    {
      directory = toHomeRelativePath config.antigravityCli.geminiDirectory;
      mode = "0700";
    }
  ];

  antigravityCli.geminiDirectory = "${config.defaultDirectories.localDirectory}/state/antigravity-cli";
}
