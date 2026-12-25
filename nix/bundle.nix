{ pkgs, parts, profile }:
let
  inherit (pkgs) lib;
  defaults = lib.optionalString (profile != null) ''
    if [ "$(${pkgs.coreutils}/bin/id -un)" = ${lib.escapeShellArg profile.user} ]; then
      if [ -z "$SOLUS_VAULT" ]; then export SOLUS_VAULT=${lib.escapeShellArg profile.vault}; fi
      if [ -z "$SOLUS_STATE_FOLDER" ]; then export SOLUS_STATE_FOLDER=${lib.escapeShellArg profile.stateFolder}; fi
    fi
  '';
in
pkgs.runCommand "solus-ctx" {
  nativeBuildInputs = [ pkgs.makeWrapper ];
  meta.mainProgram = "solus";
} ''
  mkdir -p "$out/bin" "$out/share"
  for part in ${lib.escapeShellArgs (map toString parts)}; do
    for exe in "$part"/bin/*; do
      name=$(basename "$exe")
      if test -e "$out/bin/$name"; then
        echo "Duplicate executable: $name" >&2
        exit 1
      fi
      args=()
      case "$name" in
        solus|solus-gui|ctx-ext-solus) args+=(--run ${lib.escapeShellArg defaults}) ;;
      esac
      makeWrapper "$exe" "$out/bin/$name" --prefix PATH : "$out/bin" "''${args[@]}"
    done
  done
  ln -s ${builtins.head parts}/share/bash-completion "$out/share/bash-completion"
''
