# Build a Pi package from its source tree, taking the dependency hashes from
# upstream's own package-lock.json.
{ pkgs, src }:

let
  manifest = builtins.fromJSON (builtins.readFile "${src}/package.json");
in
pkgs.buildNpmPackage {
  pname = manifest.name;
  inherit (manifest) version;
  inherit src;

  npmDeps = pkgs.importNpmLock { npmRoot = src; };
  inherit (pkgs.importNpmLock) npmConfigHook;
  # Pi provides the peer dependencies itself.
  npmFlags = [
    "--omit=dev"
    "--omit=peer"
    "--legacy-peer-deps"
  ];

  # Pi loads the TypeScript sources directly.
  dontNpmBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r . $out
    runHook postInstall
  '';
}
