# context-loader

Loads the context repositories that a project names into every session.

## Install

Every person installs it once, at user scope:

```
/plugin marketplace add maarheeze/claude-marketplace
/plugin install context-loader@maarheeze
```

## Use it in a project

Name the context repositories in the project's committed `.claude/settings.json`. If
the file already exists, add the `env` key to it.

```json
{
    "env": {
        "CONTEXT_REPOSITORIES": "acme/guidelines, acme/docs"
    }
}
```

The repositories are separated by commas. Each one is a GitHub repository
(`owner/repository`) or any git URL. Use an SSH URL, such as
`git@github.com:acme/guidelines.git`, for a private repository: it is then downloaded
with each person's own key.

At every session start, including after `/compact`, the plugin downloads each
repository, or updates its copy in `~/.cache/context-loader/`, and puts its context
in the session, in the order listed. A change pushed to a repository arrives at the
next session start. Without a connection, the last downloaded copy is used. A project
without the setting gets nothing.

## Writing a context repository

A context repository needs one file: `hooks/session-start.sh`. The plugin runs it with
bash, and everything it prints goes into the session's context. What it prints is up
to the repository: guidelines, documentation, or another repository's context with
its own on top. [maarheeze/guidelines](https://github.com/maarheeze/guidelines) is an
example.

The script runs in the project's directory, with the project's path in
`CLAUDE_PROJECT_DIR`.
