# Claude Marketplace

Claude Code plugins by maarheeze.

## Install

Add the marketplace once:

```
/plugin marketplace add maarheeze/claude-marketplace
```

Then install the plugins you want from it, at user scope so they work in every
project.

## Plugins

| Plugin                                             | What it does                                                           |
|----------------------------------------------------|------------------------------------------------------------------------|
| [context-loader](plugins/context-loader/README.md) | Loads the context repositories that a project names into every session |

## Releasing a new version

Raise the `version` in the plugin's `.claude-plugin/plugin.json` with every change.
Claude Code compares that version, not the commits or tags: without a new version,
nobody receives the change.
