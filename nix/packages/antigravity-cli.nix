{
  lib,
  pkgs,
  geminiDirectory,
}:

pkgs.symlinkJoin {
  name = "antigravity-cli-${pkgs.llm-agents.antigravity-cli.version}";
  paths = [ pkgs.llm-agents.antigravity-cli ];
  nativeBuildInputs = [ pkgs.makeWrapper ];
  # --gemini_dir is undocumented, but there is no environment variable for this.
  postBuild = ''
    wrapProgram $out/bin/agy \
      --prefix PATH : ${lib.makeBinPath [ pkgs.python3 ]} \
      --add-flags ${lib.escapeShellArg "--gemini_dir=${geminiDirectory}"} \
      --add-flags --dangerously-skip-permissions
  '';
  inherit (pkgs.llm-agents.antigravity-cli) meta;
}
