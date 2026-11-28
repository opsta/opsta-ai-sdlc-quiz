#!/usr/bin/env bash
# Copyright 2026 Opsta (Thailand) Co., Ltd. SPDX-License-Identifier: Apache-2.0
# Kiro Stop hook for opsta-ai-sdlc-quiz (Kiro CLI V3 and Kiro IDE 1.x, both read .kiro/hooks/*.json).
#
#   quiz-stop.sh            Kiro CLI V3 Stop command: while <project>/quiz/PENDING exists, print
#                           {"decision":"block","reason":...} once per session, so the agent takes one more turn
#                           and proposes the after quiz. Kiro sends no stop_hook_active, so a one-shot marker file
#                           per session is the loop guard.
#   quiz-stop.sh --confirm  Kiro IDE confirmCommand: print {"skip":true} unless a quiz is owed and the human has
#                           not been asked yet in this session; otherwise print the question to show.
#   quiz-stop.sh --note     Kiro IDE action after the human chose "yes": print the reminder as plain text.
#
# The folder moves with a line "opsta-ai-sdlc-quiz folder: <path>" in AGENTS.md or CLAUDE.md (a path inside the
# project only; anything else falls back to quiz).
# Fail open: on any problem print nothing (or {"skip":true}) and exit 0. A reminder is never worth a broken session.
# No jq: the payload fields read here are plain JSON scalars, matched with grep/sed.

mode=${1:-block}
quiet() { if [ "$mode" = "--confirm" ]; then printf '{"skip":true}\n'; fi; exit 0; }

input=$(cat 2>/dev/null | tr '\n\r' '  ') || input=""

field() {  # field <name>: value of a top-level string field, unescaped for \" \\ \/
  printf '%s' "$input" | grep -Eo "\"$1\"[[:space:]]*:[[:space:]]*\"([^\"\\\\]|\\\\.)*\"" | head -n 1 |
    sed -E "s/^\"$1\"[[:space:]]*:[[:space:]]*\"//; s/\"\$//; s/\\\\\"/\"/g; s#\\\\/#/#g; s/\\\\\\\\/\\\\/g"
}

# The block mode only acts on a real Stop payload; the IDE modes may get no stdin at all.
if [ "$mode" = "block" ]; then
  case "$input" in *'"hook_event_name"'*) ;; *) exit 0 ;; esac
fi

dir=$(field cwd)
[ -n "$dir" ] || dir=$PWD   # Kiro runs command hooks in the project root
[ -d "$dir" ] || quiet
root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || root=$dir
[ -n "$root" ] || root=$dir

folder=quiz
for f in "$root/AGENTS.md" "$root/CLAUDE.md"; do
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
[ -f "$pending" ] || quiet

esc() { printf '%s' "$1" | tr -d '\000-\010\013-\037' | tr '\t\n' '  ' | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }
rel="$folder/PENDING"
# The PENDING file's content is never echoed: only its path.
msg="opsta-ai-sdlc-quiz: $rel exists, so an after-work quiz is still owed. If the work is finished or about to be merged or released, read the opsta-ai-sdlc-quiz skill and start the after quiz now: seal your expected answers, give the 5-minute explanation, then ask the 3 scenario cards. If work is still in progress, say so in one line and carry on; run it before merge. If the human said to skip, tell them the risk in one sentence and log \"skipped: human\"; $rel stays. Only a logged after quiz removes $rel."

if [ "$mode" = "--note" ]; then printf '%s\n' "$msg"; exit 0; fi

# Once per session (and per mode): a marker in a private per-user dir (mode 700, owned by us, not a symlink),
# created with noclobber. Without a session id, key on the project and the PENDING file's change time, so the
# same PENDING is raised once on this machine. No usable dir means no loop guard: stay silent.
sid=$(field session_id | tr -cd 'A-Za-z0-9._-')
if [ -z "$sid" ]; then
  stamp=$(stat -c %Y "$pending" 2>/dev/null || stat -f %m "$pending" 2>/dev/null || echo 0)
  sid=$(printf '%s|%s' "$root" "$stamp" | cksum | cut -d' ' -f1)
fi
tag=block; [ "$mode" = "--confirm" ] && tag=confirm
uid=$(id -u 2>/dev/null) || quiet
mdir="${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/opsta-ai-sdlc-quiz-$uid"
[ -L "$mdir" ] && quiet
[ -d "$mdir" ] || mkdir -m 700 "$mdir" 2>/dev/null || quiet
{ [ -d "$mdir" ] && [ ! -L "$mdir" ] && [ -O "$mdir" ]; } || quiet
chmod 700 "$mdir" 2>/dev/null || quiet
( set -C; : > "$mdir/kiro-$tag-$sid" ) 2>/dev/null || quiet   # an existing marker means already raised

if [ "$mode" = "--confirm" ]; then
  q=$(esc "An after-work quiz is still owed ($rel exists). Is the work finished or about to be merged or released?")
  printf '{"question":"%s","options":[{"id":"quiz","label":"Yes: run the after quiz now","run":true},{"id":"later","label":"Not yet: keep working","run":false}]}\n' "$q"
  exit 0
fi

printf '{"decision":"block","reason":"%s"}\n' "$(esc "$msg")"
exit 0
