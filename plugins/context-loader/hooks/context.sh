#!/usr/bin/env bash
#
# What the session-start and user-prompt-submit hooks share: loading the context from
# the repositories that a project names, and remembering per session what was loaded,
# so a session that runs for days can be told once a day what changed.

git_offline_safe=(-c http.lowSpeedLimit=1000 -c http.lowSpeedTime=10)
sessions_directory="${HOME}/.cache/context-loader/sessions"

load_repository() {
    local repository="$1"
    local url
    local directory

    case "${repository}" in
        *:*) url="${repository}" ;;
        *) url="https://github.com/${repository}.git" ;;
    esac

    directory="${HOME}/.cache/context-loader/$(printf '%s' "${repository}" | tr -c 'A-Za-z0-9._-' '-')"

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
}

load_context() {
    local repositories
    local repository

    IFS=',' read -r -a repositories <<< "${CONTEXT_REPOSITORIES}"

    for repository in "${repositories[@]}"; do
        repository="${repository#"${repository%%[![:space:]]*}"}"
        repository="${repository%"${repository##*[![:space:]]}"}"

        [ -n "${repository}" ] || continue

        load_repository "${repository}"
    done
}

session_id_from_input() {
    sed -n 's/.*"session_id"[[:space:]]*:[[:space:]]*"\([A-Za-z0-9_-]*\)".*/\1/p' | head -n 1
}

rule_checksums() {
    [ -d .claude/rules ] || return 0
    find .claude/rules -type f -name '*.md' -exec cksum {} + | sort -k 3
}

remember_session() {
    local session="$1"
    local context="$2"

    [ -n "${session}" ] || return 0

    mkdir -p "${sessions_directory}"
    {
        date +%Y-%m-%d
        printf '%s' "${context}" | cksum
        rule_checksums
    } > "${sessions_directory}/${session}"
}
