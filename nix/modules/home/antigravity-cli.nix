{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.antigravityCli) geminiDirectory;
in
{
  imports = [
    ./agent-instructions.nix
  ];

  # Not home-manager's programs.antigravity-cli, which hardcodes ~/.gemini.
  options.antigravityCli.geminiDirectory = lib.mkOption {
    type = lib.types.str;
    default = "${config.defaultDirectories.homeDirectory}/.gemini";
    defaultText = lib.literalExpression ''"''${config.defaultDirectories.homeDirectory}/.gemini"'';
    description = ''
      Directory Antigravity CLI keeps settings, conversations and user skills
      in, passed as `--gemini_dir` by the wrapper.
    '';
  };

  config = {
    home.packages = [
      (pkgs.callPackage ../../packages/antigravity-cli.nix { inherit geminiDirectory; })
    ];

    home.activation.antigravityCliDirectories = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
      run install -d -m 0700 ${lib.escapeShellArg geminiDirectory}
    '';

    home.file = lib.mkMerge (
      [ { "${geminiDirectory}/AGENTS.md".text = config.agentInstructions.text; } ]
      ++ lib.mapAttrsToList (name: source: {
        "${geminiDirectory}/config/skills/${name}" = {
          inherit source;
          recursive = true;
        };
      }) config.programs.handoff.skills
    );
  };
}
