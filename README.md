# ctx

A shared checkout for three local-first Linux tools. Start with ctx-switcher to manage work contexts, then add the agent or voice extension if you need them.

| Component | Purpose |
| --- | --- |
| [ctx-switcher](./ctx-switcher) | Switch work contexts and checkpoint desktop and application state. |
| [ctx-agent](./ctx-agent) | Keep project context across coding sessions and approve the scope of coding jobs. |
| [ctx-voice](./ctx-voice) | Add local speech recognition and spoken responses to Context Switcher. |

## Clone

```sh
git clone --recurse-submodules https://github.com/UltDstroyer/ctx.git
cd ctx
```

If you already cloned without submodules, run `git submodule update --init --recursive`. Follow each component’s README for installation and usage.

Each submodule pins a commit from its own repository. Open component issues and pull requests in [ctx-switcher](https://github.com/UltDstroyer/ctx-switcher), [ctx-agent](https://github.com/UltDstroyer/local-ai-agent), or [ctx-voice](https://github.com/UltDstroyer/voice-ai).
