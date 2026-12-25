# CTX and Solus integration baseline

Stage 1 changes the CTX Switcher pin only. The parent checkout still owns three submodules. Solus remains a separate checkout.

| Component | Revision | Python passed | Skipped |
| --- | --- | ---: | ---: |
| CTX Switcher before | db1b0c25 | 26 | 0 |
| CTX Switcher after | bfed97e5 | 30 | 1 |
| CTX Agent | 74619975 | 216 | 0 |
| CTX Voice | 56b12dac | 20 | 0 |
| Solus dual-monitor-assistant | 9f1fda34 | 117 | 3 |

All 26 prior switcher tests remain. Four new simulated workspace cases passed. The real tmux job test requires tmux. Solus skipped three Linux filesystem enforcement checks on the test host. No live KDE, Nix build, microphone or model session was exercised.

From the recursive CTX checkout, run `python3 -B tools/baseline.py` for the pinned components. Supply the path to a separate Solus checkout as the first argument to include its tests, VS Code classifier and extension handoff. Use a clean checkout with Python 3.12, Git, Bash, jq and Node.js. Install tmux to include the real session test. Inspect skips in the suite output.

The handoff checks actual ctx solus --version dispatch and the Solus workspace reader through a temporary extension for two configured contexts and no active context. Each invocation starts a fresh process. Long-running session updates still need a separate event interface.

To roll back, revert the integration commit and resynchronize the submodules in a clean checkout. The previous parent commit was 8abc5b69bc09ecf252c861303af142fd9501d83b.
