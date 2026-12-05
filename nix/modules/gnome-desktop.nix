{ lib, pkgs, ... }:

{
  imports = [ ./dconf.nix ];

  # TODO: Remove once our nixpkgs includes NixOS/nixpkgs#596428. Discord
  # 1.0.171 dropped the legacy module updater that nixpkgs relied on to put
  # the store's modules on the require path, so it fails with "Cannot find
  # module 'discord_desktop_core'". Pointing build_info.json at those modules
  # restores them, as the upstream fix does.
  nixpkgs.overlays = [
    (_final: prev: {
      discord = prev.discord.override {
        unwrappedDiscord = prev.discord.unwrappedDiscord.overrideAttrs (old: {
          postInstall = (old.postInstall or "") + ''
            for app in $out/opt/*/; do
              ${lib.getExe prev.jq} --arg root "''${app}modules" \
                '. + { disableUpdater: true, localModulesRoot: $root }' \
                "$app/resources/build_info.json" > build_info.json
              install -m444 build_info.json "$app/resources/build_info.json"
            done
          '';
        });
      };
    })
  ];

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  services.gnome.core-apps.enable = false;
  services.gnome.core-developer-tools.enable = false;
  services.gnome.games.enable = false;
  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    gnome-user-docs
  ];

  xdg.portal = {
    enable = true;
    # Prefer GNOME, but list the fallback implementations explicitly for
    # interfaces that xdg-desktop-portal-gnome does not provide (e.g. Secret
    # from gnome-keyring, and any GTK-only portal interfaces). This avoids
    # relying on deprecated UseIn fallback selection.
    config.common.default = [
      "gnome"
      "gtk"
      "gnome-keyring"
    ];
  };
}
