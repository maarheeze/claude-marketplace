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

| Plugin           | What it does                                                         |
|------------------|----------------------------------------------------------------------|
| `context-loader` | Loads the context repository that a project names into every session |

## context-loader

Every person installs it once:

```
/plugin install context-loader@maarheeze
```

### Use it in a project

Name the context repository in the project's committed `.claude/settings.json`. If
the file already exists, add the `env` key to it.

```json
{
    "env": {
        "CONTEXT_REPOSITORY": "acme/guidelines"
    }
}
```

The value is a GitHub repository (`owner/repository`) or any git URL. Use an SSH URL,
such as `git@github.com:acme/guidelines.git`, for a private repository: it is then
downloaded with each person's own key.

At every session start, including after `/compact`, the plugin downloads that
repository, or updates its copy in `~/.cache/context-loader/`, and puts its context
in the session. A change pushed to the repository arrives at the next session start.
Without a connection, the last downloaded copy is used. A project without the setting
gets nothing.

### Remind people who have not installed it

Without the plugin, the setting does nothing. To have Claude tell those people how to
install it, add this hook to the same `.claude/settings.json`:

```json
{
    "hooks": {
        "SessionStart": [
            {
                "hooks": [
                    {
                        "type": "command",
                        "command": "grep -qs '\"context-loader@maarheeze\"' \"$HOME/.claude/plugins/installed_plugins.json\" || echo 'The context-loader plugin is not installed, so the project context is not loaded. In your first response, tell the user to run: /plugin marketplace add maarheeze/claude-marketplace and /plugin install context-loader@maarheeze'"
                    }
                ]
            }
        ]
    }
}
```

### Writing a context repository

The repository needs one file: `hooks/session-start.sh`. The plugin runs it with
bash, and everything it prints goes into the session's context. What it prints is up
to the repository: guidelines, documentation, or another repository's context with
its own on top. [maarheeze/guidelines](https://github.com/maarheeze/guidelines) is an
example.

The script runs in the project's directory, with the project's path in
`CLAUDE_PROJECT_DIR`.
