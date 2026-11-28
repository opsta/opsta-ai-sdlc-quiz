#!/usr/bin/env bash
# Copyright 2026 Opsta (Thailand) Co., Ltd. SPDX-License-Identifier: Apache-2.0
# Claude Code Stop hook for opsta-ai-sdlc-quiz.
# If <project>/quiz/PENDING exists (folder overridable by a line "opsta-ai-sdlc-quiz folder: <path>" in
# CLAUDE.md or AGENTS.md; a path inside the project only), add one reminder as additionalContext, at most
# once per session.
# Silent when nothing is owed, when this stop already follows a hook continuation (stop_hook_active true),
# or when anything goes wrong (fail open: a reminder is never worth a broken session).
# No jq: the payload fields read here are plain JSON scalars, matched with grep/sed.

input=$(cat 2>/dev/null | tr '\n\r' '  ') || exit 0
case "$input" in *'"hook_event_name"'*) ;; *) exit 0 ;; esac

# A quoted key matches only at the top level: inside a JSON string its quotes would be escaped (\").
if printf '%s' "$input" | grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then exit 0; fi

field() {  # field <name>: value of a top-level string field, unescaped for \" \\ \/
  printf '%s' "$input" | grep -Eo "\"$1\"[[:space:]]*:[[:space:]]*\"([^\"\\\\]|\\\\.)*\"" | head -n 1 |
    sed -E "s/^\"$1\"[[:space:]]*:[[:space:]]*\"//; s/\"\$//; s/\\\\\"/\"/g; s#\\\\/#/#g; s/\\\\\\\\/\\\\/g"
}

dir=$(field cwd)
[ -n "$dir" ] || dir=${CLAUDE_PROJECT_DIR:-$PWD}
[ -d "$dir" ] || exit 0
root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || root=$dir
[ -n "$root" ] || root=$dir

folder=quiz
for f in "$root/CLAUDE.md" "$root/AGENTS.md"; do
  [ -f "$f" ] || continue
  line=$(grep -Eio 'opsta-ai-sdlc-quiz folder:[[:space:]]*[^[:space:]`]+' "$f" 2>/dev/null | head -n 1)
  if [ -n "$line" ]; then folder=$(printf '%s' "$line" | sed -E 's/^[^:]*:[[:space:]]*//; s#/+$##'); break; fi
done
# The override must stay inside the project: no absolute path, no drive letter, no backslash, no ".." segment.
case "$folder" in ''|/*|'~'*|*\\*|[A-Za-z]:*) folder=quiz ;; esac
case "/$folder/" in */../*) folder=quiz ;; esac
# Only plain relative paths reach the message: letters, digits, dot, underscore, dash, slash.
printf '%s' "$folder" | grep -Eq '^[A-Za-z0-9._/-]{1,100}$' || folder=quiz
pending="$root/$folder/PENDING"
[ -f "$pending" ] || exit 0

# Once per session: a marker per session id in a private per-user dir (mode 700, owned by us, not a symlink).
# No usable dir or no session id: stay silent rather than remind on every stop.
sid=$(field session_id | tr -cd 'A-Za-z0-9._-')
[ -n "$sid" ] || exit 0
uid=$(id -u 2>/dev/null) || exit 0
mdir="${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/opsta-ai-sdlc-quiz-$uid"
[ -L "$mdir" ] && exit 0
[ -d "$mdir" ] || mkdir -m 700 "$mdir" 2>/dev/null || exit 0
{ [ -d "$mdir" ] && [ ! -L "$mdir" ] && [ -O "$mdir" ]; } || exit 0
chmod 700 "$mdir" 2>/dev/null || exit 0
( set -C; : > "$mdir/reminded-$sid" ) 2>/dev/null || exit 0   # noclobber: an existing marker means already reminded

esc() { printf '%s' "$1" | tr -d '\000-\010\013-\037' | tr '\t\n' '  ' | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }
rel=$(esc "$folder/PENDING")
# The PENDING file's content is never echoed: only its path.
msg="opsta-ai-sdlc-quiz: $rel exists, so an after-work quiz is still owed. If the work is finished or about to be merged or released, run the opsta-ai-sdlc-quiz skill in after mode now. If work is still in progress, carry on and run it before merge. If the human said to skip, tell them the risk in one sentence and log \\\"skipped: human\\\"; $rel stays. Only a logged after-quiz removes $rel."
printf '{"hookSpecificOutput":{"hookEventName":"Stop","additionalContext":"%s"}}\n' "$msg"
exit 0
