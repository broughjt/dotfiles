{ pi-subagents, pi-web-access }:

{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.programs.pi-coding-agent) configDir;

  # A wrapper rather than the module's session variable, so Pi finds its
  # persisted directory however it is started.
  package = pkgs.symlinkJoin {
    name = "pi-${pkgs.llm-agents.pi.version}";
    paths = [ pkgs.llm-agents.pi ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/pi \
        --set PI_CODING_AGENT_DIR ${lib.escapeShellArg configDir} \
        --suffix PATH : ${lib.makeBinPath [ pkgs.python3 ]}
    '';
    inherit (pkgs.llm-agents.pi) meta;
  };

  extensions =
    lib.mapAttrs (_name: src: import ../../packages/pi-extension.nix { inherit pkgs src; })
      {
        inherit pi-subagents pi-web-access;
      };

  # Subagents running in the foreground do not load the parent's extensions, and
  # these two need the web tools. Paths here are not resolved against configDir.
  webAgent.extensions = [ "${configDir}/packages/pi-web-access" ];
in
{
  imports = [
    ./agent-instructions.nix
  ];

  programs.pi-coding-agent = {
    enable = true;
    inherit package;
    context = config.agentInstructions.text;
    # Pi writes settings.json itself, for example when /model changes the default.
    mutableSettings = true;
    settings = {
      defaultProvider = "openai-codex";
      enableInstallTelemetry = false;
      # Fixed paths rather than store paths: the settings merge matches local
      # packages by path, so every update would leave the old store path behind.
      # It also never removes entries, so dropping an extension takes a
      # `pi remove` on each host.
      packages = map (name: "packages/${name}") (lib.attrNames extensions);
      subagents.agentOverrides = {
        researcher = webAgent;
        evidence-auditor = webAgent;
      };
    };
  };

  home.file = lib.mapAttrs' (
    name: extension: lib.nameValuePair "${configDir}/packages/${name}" { source = extension; }
  ) extensions;
}
