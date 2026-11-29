# Kiro adapter for opsta-ai-sdlc-quiz

Puts the skill, one always-on steering file and a Stop hook into a project's `.kiro/` folder, for Kiro CLI V3
and Kiro IDE 1.x. There is no installer: you (the agent) run the steps below, or a human copies the files by
hand. Updating is the same steps again.

What ends up in the project:

| Path | What it does |
|---|---|
| `.kiro/skills/opsta-ai-sdlc-quiz/` | The skill itself, this adapter included. Kiro loads it by its description. |
| `.kiro/steering/opsta-ai-sdlc-quiz.md` | `inclusion: always`: tells the agent to start the quiz itself and never skip it. |
| `.kiro/hooks/opsta-ai-sdlc-quiz-stop.json` | Kiro CLI V3: while `quiz/PENDING` exists, blocks the first stop of a session once, so the agent proposes the after quiz. |
| `.kiro/hooks/opsta-ai-sdlc-quiz-stop-ide.json` | Kiro IDE: while `quiz/PENDING` exists, asks the human once per session whether the after quiz is due. |
| `.kiro/skills/opsta-ai-sdlc-quiz/INSTALLED` | Which version of the skill is installed (written by step 4). |

Both hook files call `bash .kiro/skills/opsta-ai-sdlc-quiz/adapters/kiro/hooks/quiz-stop.sh`, so the hook
script updates with the skill. Kiro runs hook commands in the project root.

## Install or update (agent steps)

Source: `https://github.com/opsta/opsta-ai-sdlc-quiz`, folder `skills/opsta-ai-sdlc-quiz`. The repository is
public: no sign-in is needed.

Pick a version first. Pinning to a release tag is recommended: everyone on the project gets the same quiz
rules until someone moves the pin on purpose. Release tags are listed with
`git ls-remote --tags https://github.com/opsta/opsta-ai-sdlc-quiz.git` (or on the repository's Releases page).
Leaving `ref` empty installs the newest commit of the default branch ("latest"), which can change under you.

Run from the project root, in a shell (bash, zsh, or Git Bash on Windows):

```bash
# 1. Fetch only the skill folder of the chosen release into a temporary directory.
ref=v1.0.0   # release tag to install; empty = latest commit of the default branch
tmp=$(mktemp -d)
git clone --depth 1 --filter=blob:none --sparse ${ref:+--branch "$ref"} \
  https://github.com/opsta/opsta-ai-sdlc-quiz.git "$tmp/src"
git -C "$tmp/src" sparse-checkout set skills/opsta-ai-sdlc-quiz
src="$tmp/src/skills/opsta-ai-sdlc-quiz"
test -f "$src/SKILL.md" || { echo "skill folder not found at ${ref:-the default branch}; stopping, nothing was changed"; false; }
# If the line above failed, stop here: the next step deletes the installed copy.

# 2. Replace the installed skill folder (removes files the new version dropped).
mkdir -p .kiro/skills .kiro/steering .kiro/hooks
rm -rf .kiro/skills/opsta-ai-sdlc-quiz
cp -R "$src" .kiro/skills/opsta-ai-sdlc-quiz

# 3. Copy the steering file and the hook files.
a=.kiro/skills/opsta-ai-sdlc-quiz/adapters/kiro
cp "$a/steering/opsta-ai-sdlc-quiz.md" .kiro/steering/
cp "$a/hooks/opsta-ai-sdlc-quiz-stop.json" .kiro/hooks/       # Kiro CLI V3
cp "$a/hooks/opsta-ai-sdlc-quiz-stop-ide.json" .kiro/hooks/   # Kiro IDE (skip if nobody uses the IDE here)

# 4. Record the installed version: the git tree id of the skill folder changes only when the skill changes.
{ echo "source: https://github.com/opsta/opsta-ai-sdlc-quiz skills/opsta-ai-sdlc-quiz"
  echo "ref: ${ref:-latest}"
  echo "tree: $(git -C "$tmp/src" rev-parse HEAD:skills/opsta-ai-sdlc-quiz)"
  echo "commit: $(git -C "$tmp/src" rev-parse --short HEAD) $(git -C "$tmp/src" log -1 --format=%cs)"
} > .kiro/skills/opsta-ai-sdlc-quiz/INSTALLED
cat .kiro/skills/opsta-ai-sdlc-quiz/INSTALLED

# 5. Clean up.
rm -rf "$tmp"
```

Then tell the user what was installed and the `tree:` line, and ask whether to commit it so everyone on the
project gets the same quiz rules. Only after a yes: `git add -- .kiro && git commit -m "..." -- .kiro` (this path
only; never other staged work, never push).

To move to a newer release, set `ref` in step 1 to the new tag and run steps 1 to 5 again; read the
release notes first and commit the change so the whole project moves together. To try an unreleased version,
set `ref` to a branch name, or leave it empty for the latest commit.

Do not add the quiz files to `.gitignore`: `quiz/` and `quiz/PENDING` must be committed (reviewers see the
owed quiz in the diff).

## Check the installed version

```bash
cat .kiro/skills/opsta-ai-sdlc-quiz/INSTALLED
```

Is there a newer release? List the tags (command above) and compare with the `ref:` line. Has the pinned
release or the default branch changed since the install? Run step 1 above and compare:

```bash
git -C "$tmp/src" rev-parse HEAD:skills/opsta-ai-sdlc-quiz   # same as the "tree:" line = up to date
```

A different tree id means the skill changed: run steps 2 to 5. No `INSTALLED` file means a hand copy or an
install older than this README: run the full install.

## Manual copy

No access to the repository (for example a team without network access to it)? Download `opsta-ai-sdlc-quiz.zip` from the repository's Releases page (or get it from whoever shares the
skill with you): it holds the
skill folder at its root. Unzip it into `.kiro/skills/` (giving `.kiro/skills/opsta-ai-sdlc-quiz/`), then do
steps 2 and 3 of the manual copy list below. To update, replace the folder with a newer zip.

Copy these by hand from the skill folder (`skills/opsta-ai-sdlc-quiz/` in the repository, or a local copy):

1. The whole `opsta-ai-sdlc-quiz/` folder to `.kiro/skills/opsta-ai-sdlc-quiz/` (the folder name must stay
   `opsta-ai-sdlc-quiz`: Kiro requires it to match the skill's `name`).
2. `adapters/kiro/steering/opsta-ai-sdlc-quiz.md` to `.kiro/steering/`.
3. `adapters/kiro/hooks/opsta-ai-sdlc-quiz-stop.json` and, for Kiro IDE, `opsta-ai-sdlc-quiz-stop-ide.json`
   to `.kiro/hooks/`. Do not copy `quiz-stop.sh` there: the hooks call it inside the skill folder.
4. Optionally write `.kiro/skills/opsta-ai-sdlc-quiz/INSTALLED` with where and when you copied it from.

For all projects of one user, the same layout under `~/.kiro/` works for skills and steering. Global hooks
(`~/.kiro/hooks/`) are Kiro CLI V3 only, and the hook commands use a project-relative path, so keep hooks
per project.

## Kiro CLI vs Kiro IDE

- **Kiro CLI V3 only.** Workspace `.kiro/hooks/*.json` files run on the V3 engine. Start chat with
  `kiro-cli chat --v3` (or set `chat.agentEngine` to `v3`). On the V2 engine, which is the default for
  `--no-interactive` and piped runs, the hook files do not run at all; the skill and steering still work.
- **The CLI Stop block is not in Kiro's docs.** Kiro documents `{"decision":"block"}` only for SubagentStop.
  On Kiro CLI V3 a Stop command that prints it makes the agent take one more turn and follow the reason
  (tested). Kiro sends no `stop_hook_active`, so the script blocks at most once per session (marker file
  `kiro-block-<session>` in a private per-user folder,
  `opsta-ai-sdlc-quiz-<uid>` under `$XDG_RUNTIME_DIR` or the temp folder). Later stops in that session stay silent.
- **Kiro IDE Stop can only ask the human.** The IDE does not let a Stop hook make the agent continue, so the
  IDE hook uses `confirm`: `confirmCommand` hides the question unless `quiz/PENDING` exists and the human was
  not asked yet in this session. "Yes" runs the script with `--note`, which prints the reminder; if the IDE
  does not pass that text to the agent, the human says "run the after quiz". This is weaker than the CLI
  block, and accepted.
- **Both hook files in one project.** The CLI also reads the IDE file and the IDE the CLI file. Install only
  the files for the surface the project uses. If both are used, install both; the IDE ignores the CLI block
  output.
- **No hook at all** (V2 engine, other tools): the skill still works. The steering file and the skill's own
  triggers are the contract.

## Hook script

`hooks/quiz-stop.sh` is portable bash with no `jq`. It reads `cwd` and `session_id` from the hook's JSON
on stdin, finds `quiz/PENDING` (or the folder set by a line `opsta-ai-sdlc-quiz folder: <path>` in
`AGENTS.md` or `CLAUDE.md`; the path must stay inside the project, so an absolute path or a `..` segment falls
back to `quiz`), never repeats the content of `PENDING` (only its path), and fails open: on any problem it prints nothing and exits 0.
