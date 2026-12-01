# ctx

A shared checkout for three local-first Linux tools. Start with ctx-switcher to manage work contexts, then add the agent or voice extension if you need them.

| Component | Purpose |
| --- | --- |
| [ctx-switcher](./ctx-switcher) | Switch work contexts and checkpoint desktop and application state. |
| [ctx-agent](./ctx-agent) | Keep project context across coding sessions and approve the scope of coding jobs. |
| [ctx-voice](./ctx-voice) | Add local speech recognition and spoken responses to Context Switcher. |

## Demo

[Watch the ctx terminal demo (31 seconds)](./docs/ctx-demo.mp4).

The recording shows `ctx-switcher` creating two work contexts, saving a
checkpoint while switching between them, and stopping monitoring on exit.
It uses the real CLI and checkpoint code on headless Linux, with a stdio test
transport because the recording environment blocks Unix sockets.

## Clone

```sh
git clone --recurse-submodules https://github.com/UltDstroyer/ctx.git
cd ctx
```

If you already cloned without submodules, run `git submodule update --init --recursive`. Follow each component’s README for installation and usage.

## Example workflow

Set up [ctx-switcher](./ctx-switcher) first. For the optional steps, follow the installation and configuration instructions for [ctx-agent](./ctx-agent) or [ctx-voice](./ctx-voice).

1. **Start a work context.** Run `ctx new Demo` the first time, then open your editor and terminal for the project. On later visits, run `ctx switch demo` to return to it. Use `ctx current` to check which context is active.
2. **Hand off a small coding task with ctx-agent.** Run `ctx agent import --project demo ~/src/demo` once, substituting your project path. Then run `ctx agent submit --project demo "Fix the failing parser test"`. Use the returned job ID with `ctx agent status JOB_ID` and `ctx agent diff JOB_ID`. If the changes look right, run `ctx agent apply JOB_ID`.
3. **Try a voice session with ctx-voice.** Run `ctx voice doctor` to check the setup, then `ctx voice chat --headphones` to start an opt-in microphone session.
4. **Checkpoint your desktop session.** Run `ctx exit` when you finish. Context Switcher saves the active context and stops monitoring.

Each submodule pins a commit from its own repository. Open component issues and pull requests in [ctx-switcher](https://github.com/UltDstroyer/ctx-switcher), [ctx-agent](https://github.com/UltDstroyer/local-ai-agent), or [ctx-voice](https://github.com/UltDstroyer/voice-ai).
