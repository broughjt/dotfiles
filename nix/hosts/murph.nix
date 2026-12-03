{
  nixpkgs,
  home-manager,
  nixosModules,
}:

nixpkgs.lib.nixosSystem {
  modules = with nixosModules; [
    murphHardware
    murphBase
    diskoModule
    impermanenceModule
    murphDisko
    murphImpermanence
    murphSuspendDiagnostics
    murphBackup
    nixSettings
    linux
    localDirectory
    ssh
    zram
    llmAgents
    tailscale
    utahWireless
    docker
    home-manager.nixosModules.home-manager
    personal
    homeDirectories
    gnomeDesktop
    chromium
    emacsPackageSet
    (
      { config, ... }:
      {
        tailscale.ssh = false;

        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          users.${config.personal.userName} = {
            imports = [
              homeLinux
              homeLocalDirectory
              homeEmacs
              homeClaudeCode
              homeChromium
              homeCodex
              homeAntigravityCli
              homePiCodingAgent
              homeHandoff
              homeGh
              homeHcloud
              homeGhostty
              homeGnomeDesktop
              homeGpg
              homePass
              homeVlc
              homeMurphImpermanence
            ];

            # Home Manager evaluates the user in a separate module graph, so
            # copy the shared option values from the NixOS configuration.
            personal = config.personal;
            defaultDirectories = config.defaultDirectories;
            agentInstructions.machineFile = ../../agents/machines/murph.md;
          };
        };
      }
    )
  ];
}
