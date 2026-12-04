# context-loader

Loads the context repositories that a project names into every session.

## Install

Every person does this once. The terminal and the desktop app share these settings,
so doing it in one of them is enough.

1. Add the marketplace and turn on its auto-update.

   - In the terminal: run `/plugin marketplace add maarheeze/claude-marketplace`, then
     `/plugin`, open **Marketplaces**, select `maarheeze` and turn on auto-update.
   - In the desktop app: use the auto-update switch under **Plugins** if the app shows
     one. Otherwise ask your agent: "Add the maarheeze marketplace with auto-update on
     to my user settings, as described in the context-loader README." It adds this to
     your user settings:

     ```json
     {
         "extraKnownMarketplaces": {
             "maarheeze": {
                 "source": {
                     "source": "github",
                     "repo": "maarheeze/claude-marketplace"
                 },
                 "autoUpdate": true
             }
         }
     }
     ```

2. Start a new session and install the plugin at user scope. In the desktop app: click
   **+** next to the prompt box, choose **Add plugins** (or **Plugins**, then **Browse
   plugins**), and install `context-loader`. In the terminal:

   ```
   /plugin install context-loader@maarheeze
   ```

From then on, new versions arrive by themselves: Claude Code checks for one in every
new session, within ten minutes of the first message, and the session after that runs
it.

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
in the session, in the order listed. Without a connection, the last downloaded copy is
used. A project without the setting gets nothing.

A session that stays open for days is kept up to date once a day. On the first message
after the day changed, the plugin downloads the repositories again. When their context
changed, the new version goes into the session. When a file in the project's
`.claude/rules/` changed, such as after a pull, the session is told to read it again.
Every other message only reads the date the session was last checked.

## Writing a context repository

A context repository needs one file: `hooks/session-start.sh`. The plugin runs it with
bash, and everything it prints goes into the session's context. What it prints is up
to the repository: guidelines, documentation, or another repository's context with
its own on top. [maarheeze/guidelines](https://github.com/maarheeze/guidelines) is an
example.

The script runs in the project's directory, with the project's path in
`CLAUDE_PROJECT_DIR`.
