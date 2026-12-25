# Stage 2 · Solus and CTX on NixOS

The umbrella flake provides one Linux package for CTX, its agent and voice
extensions, and Solus. The default package includes the original binaries
and Bash completion. The optional solus-reference editor extension is a
separate output. No daemon starts just from building the package.

## Desktop configuration

Declare the umbrella as a host flake input named ctx. During review the
input URL is `github:UltDstroyer/ctx/feature/solus-ctx-packaging`.
Use this module in the host configuration, substituting the login and
an existing initialized vault.

```nix
{
  imports = [ inputs.ctx.nixosModules.default ];
  programs.solusCtx = {
    enable = true;
    profile = {
      user = "student";
      vault = "/home/student/My Notes";
      stateFolder = "Solus";
    };
  };
}
```

Replace any standalone switcher package selection with this module.
Existing programs.contextSwitcher.integrations settings still apply.
Avoid also installing a second copy of the same commands via Home Manager.

- The switcher user service starts with each user manager by default.
  Set programs.contextSwitcher.daemon.enable to false to disable it.
- Omitting profile installs the tools without a watcher. With a profile,
  only that login starts the watcher. If config.json is missing from the
  state folder at startup, indexing waits until a subsequent service start
  or login. No vault is created or approved automatically.
- The profile sets Solus defaults for the CLI, GUI and CTX extension.
  Explicit environment values and CLI options take precedence. The
  watcher uses the declared profile. Source approvals, model and scan
  interval stay in the existing vault configuration. Paths and usernames
  are visible in the Nix store. Keep secrets out of these options.
- No microphone, agent server, KDE workspace changes or model experiments
  are enabled by this module. The existing services.solus-evolution.enable
  option remains available independently.

## Review and rollback

Run `nix flake check` on a supported Linux builder to evaluate the module
and exercise packaged dispatch with a temporary home. Verify the two user
units on a test login before desktop rollout. The checks do not run a live
KDE session or index personal files.

The flake pins each upstream commit directly because GitHub source archives
omit submodule contents. Keep switcher, agent and voice URLs synchronized
with their corresponding gitlinks when updating the umbrella. The host
flake lock records the resolved graph, including nixpkgs. To revert only
one component, point that nested input at its previous revision in the
host flake, for example `inputs.ctx.inputs.solus.url = "github:UltDstroyer/solus/<previous-sha>";`,
refresh the host lock and review its diff before rebuilding. Remove the
override to follow the umbrella again. A previous NixOS generation restores
the full deployment. Neither operation restores vault data.
