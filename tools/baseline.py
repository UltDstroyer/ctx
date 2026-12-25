"""Run from a recursive CTX checkout. Optionally pass a Solus checkout path."""
from pathlib import Path
import os
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parent.parent


def run(root, *args, env=None, capture=False):
    return subprocess.run(args, cwd=root, env=env, check=True, text=True,
                          stdout=subprocess.PIPE if capture else None, timeout=180).stdout


def suite(root):
    print(f"Testing {root.name}", flush=True)
    if not list((root / "tests").glob("test_*.py")):
        raise RuntimeError(f"Missing tests in {root}")
    run(root, sys.executable, "-B", "-m", "unittest", "discover", "-s", "tests", "-v")


def bridge(ctx, solus):
    with tempfile.TemporaryDirectory() as folder:
        tmp = Path(folder)
        env = dict(PATH=f"{solus}/bin:{os.environ['PATH']}", HOME=folder,
                   XDG_CONFIG_HOME=str(tmp / "cfg"), XDG_RUNTIME_DIR=folder)
        command = ctx / "src" / "ctx"
        actual = run(tmp, command, "solus", "--version", env=env, capture=True)
        expected = run(tmp, solus / "bin/solus", "--version", env=env, capture=True)
        if not actual.strip() or actual != expected:
            raise RuntimeError("Solus version dispatch differs")
        # A separate extension probes the real Solus reader without opening a vault.
        probe = tmp / "ctx-ext-probe"
        probe.write_text('#!/usr/bin/env python3\nfrom solus.cli import workspace_hint\n'
                         'print(workspace_hint() or "none")\n')
        probe.chmod(0o700)
        env.update(PATH=folder + ":" + env["PATH"], PYTHONPATH=str(solus),
                   PYTHONDONTWRITEBYTECODE="1")
        marker = tmp / "cfg/ctx/state/current"
        marker.parent.mkdir(parents=True, exist_ok=True)
        for slug in ("research", "rust-lab", None):
            if slug:
                projects = tmp / "cfg/ctx/projects"
                projects.mkdir(exist_ok=True)
                (projects / f"{slug}.conf").write_text(f"name={slug}\n")
                marker.write_text(slug + "\n")
            else:
                marker.unlink(missing_ok=True)
            value = run(tmp, command, "probe", env=env, capture=True).strip()
            if value != (slug or "none"):
                raise RuntimeError(f"Unexpected context for {slug!r}: {value!r}")
        print("Solus dispatch and context hints passed")


def main():
    switcher = ROOT / "ctx-switcher"
    for name in ("ctx-switcher", "ctx-agent", "ctx-voice"):
        path = ROOT / name
        pin = run(ROOT, "git", "rev-parse", "HEAD:" + name, capture=True).strip()
        head = run(path, "git", "rev-parse", "HEAD", capture=True).strip()
        if head != pin:
            raise RuntimeError(f"{name} checkout does not match {pin}")
        if path == switcher:
            for script in ("src/ctx", "src/ctxd", "src/ctxdctl", "src/ctx-completion.bash",
                           "adapters/workspace-kde", "adapters/workspace-tmux"):
                run(path, "bash", "-n", script)
        suite(path)
    if len(sys.argv) == 2:
        solus = Path(sys.argv[1]).resolve(strict=True)
        suite(solus)
        run(solus, "node", "integrations/vscode/test.js")
        bridge(switcher, solus)


if __name__ == "__main__":
    main()
