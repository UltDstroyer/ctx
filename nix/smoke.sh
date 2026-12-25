set -euo pipefail
bin=$1
export HOME="$(mktemp -d)"
export XDG_CONFIG_HOME="$HOME/config" XDG_RUNTIME_DIR="$HOME"
for cmd in ctx ctxd ctxdctl solus solus-gui ctx-agent ctx-voice; do
  test -x "$bin/$cmd"
done
"$bin/ctx" extensions > "$HOME/extensions"
for name in agent solus voice; do
  grep -Fx "$name" "$HOME/extensions"
done
version=$("$bin/solus" --version)
test -n "$version"
test "$("$bin/ctx" solus --version)" = "$version"
"$bin/ctx" agent help >/dev/null
"$bin/ctx" voice version
