#!/usr/bin/env bash
#
# Puts the context from the repositories that a project names in the session. The
# project names them, separated by commas, in its committed .claude/settings.json:
#
#   { "env": { "CONTEXT_REPOSITORIES": "owner/repository, owner/other" } }
#
# Each value is a GitHub repository or any git URL. Every repository is downloaded,
# or its copy updated, and whatever its hooks/session-start.sh prints goes into the
# session's context, in the order listed. A project without the setting gets nothing.

set -u

[ -n "${CONTEXT_REPOSITORIES:-}" ] || exit 0

source "$(dirname "${BASH_SOURCE[0]}")/context.sh"

session="$(session_id_from_input)"
context="$(load_context)"

printf '%s\n' "${context}"

remember_session "${session}" "${context}"
