#!/usr/bin/env bash
#
# Keeps a session that runs for days up to date. On the first message after the day
# changed, the context is loaded again. When it changed, the new version goes into the
# session; when a file in the project's .claude/rules/ changed, the session is told to
# read it again. Every other message only reads the date the session was last checked.

set -u

[ -n "${CONTEXT_REPOSITORIES:-}" ] || exit 0

source "$(dirname "${BASH_SOURCE[0]}")/context.sh"

session="$(session_id_from_input)"
[ -n "${session}" ] || exit 0

state="${sessions_directory}/${session}"
today="$(date +%Y-%m-%d)"

if [ -f "${state}" ] && [ "$(head -n 1 "${state}")" = "${today}" ]; then
    exit 0
fi

previous_context_checksum=""
previous_rules=""
if [ -f "${state}" ]; then
    previous_context_checksum="$(sed -n 2p "${state}")"
    previous_rules="$(tail -n +3 "${state}")"
fi

context="$(load_context)"
current_rules="$(rule_checksums)"

remember_session "${session}" "${context}"
find "${sessions_directory}" -type f -mtime +60 -delete 2>/dev/null

[ -f "${state}" ] && [ -n "${previous_context_checksum}" ] || exit 0

if [ "$(printf '%s' "${context}" | cksum)" != "${previous_context_checksum}" ]; then
    printf 'The context from the context repositories changed since this session loaded it.\n'
    printf 'This version replaces the earlier one:\n\n%s\n\n' "${context}"
fi

paths_of() {
    awk '{ $1 = ""; $2 = ""; sub(/^ +/, ""); print }'
}

changed_rules="$(awk 'NR == FNR { seen[$0] = 1; next } !($0 in seen)' \
    <(printf '%s\n' "${previous_rules}") <(printf '%s\n' "${current_rules}") | paths_of | sed '/^$/d')"
removed_rules="$(awk 'NR == FNR { seen[$0] = 1; next } !($0 in seen)' \
    <(printf '%s\n' "${current_rules}" | paths_of) <(printf '%s\n' "${previous_rules}" | paths_of) | sed '/^$/d')"

if [ -n "${changed_rules}" ]; then
    printf 'These rule files changed since this session loaded them. Read each one again with\n'
    printf 'the Read tool before you continue; the new version replaces the one loaded earlier:\n'
    printf '%s\n' "${changed_rules}" | sed 's/^/- /'
fi

if [ -n "${removed_rules}" ]; then
    printf 'These rule files were removed; their rules no longer apply:\n'
    printf '%s\n' "${removed_rules}" | sed 's/^/- /'
fi
