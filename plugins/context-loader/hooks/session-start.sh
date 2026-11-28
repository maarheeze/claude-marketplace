#!/usr/bin/env bash
#
# Puts the context from the repository that a project names in the session. The
# project names it in its committed .claude/settings.json:
#
#   { "env": { "CONTEXT_REPOSITORY": "owner/repository" } }
#
# The value is a GitHub repository or any git URL. The repository is downloaded,
# or its copy updated, and whatever its hooks/session-start.sh prints goes into the
# session's context. A project without the setting gets nothing.

set -u

repository="${CONTEXT_REPOSITORY:-}"

[ -n "${repository}" ] || exit 0

case "${repository}" in
    *:*) url="${repository}" ;;
    *) url="https://github.com/${repository}.git" ;;
esac

directory="${HOME}/.cache/context-loader/$(printf '%s' "${repository}" | tr -c 'A-Za-z0-9._-' '-')"

# Give up on a stalled connection after 10 seconds and use the cached copy.
git_offline_safe=(-c http.lowSpeedLimit=1000 -c http.lowSpeedTime=10)

if [ -d "${directory}/.git" ]; then
    git "${git_offline_safe[@]}" -C "${directory}" pull --quiet --ff-only >/dev/null 2>&1
else
    mkdir -p "$(dirname "${directory}")"
    git "${git_offline_safe[@]}" clone --quiet --depth 1 -- "${url}" "${directory}" >/dev/null 2>&1
fi

if [ -f "${directory}/hooks/session-start.sh" ]; then
    bash "${directory}/hooks/session-start.sh"
else
    printf 'The context repository %s could not be downloaded. Tell the user before\n' "${repository}"
    printf 'starting the task: none of its context is loaded.\n'
fi
