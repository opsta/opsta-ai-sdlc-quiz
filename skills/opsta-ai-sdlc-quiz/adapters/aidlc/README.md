# AI-DLC adapter: the `opsta-quiz` plugin

An AWS AI-DLC (`awslabs/aidlc-workflows`) plugin that runs the `opsta-ai-sdlc-quiz` skill at four points of
the AI-DLC workflow. The plugin only says **where** the quiz runs and **how big** it is; every rule of the
quiz (sealing, open questions, grading, log files, `quiz/PENDING`) stays in the core skill
(`../../SKILL.md` and `../../references/`). Install both: the plugin without the skill stops and asks for it.

Built and tested against AI-DLC **2.11.5** (the newest stable release on 2026-11-28).

## Where the quiz runs

| Point | Where | Size | How it is wired |
|---|---|---|---|
| 1 (main) | Ideation, inside Approval & Handoff after Step 1, before the brief and the approval request | before quiz, 5 questions | contribution `contributions/ideation/approval-handoff.md` (`after-step:1`) |
| 1 fallback | Scope Definition, before its approval, only when Approval & Handoff is SKIP (the `mvp` scope) | before quiz, 5 questions | contribution `contributions/ideation/scope-definition.md` (`before-step:6`) |
| 2 | End of Inception: after Units Generation and Delivery Planning, before Construction | before quiz, 3 questions | stage `opsta-quiz-inception` (shown as 2.10) |
| 3 (per Unit) | Code Generation after Step 1 (designs read), before the plan; also during Step 4 | 1-3 questions on new stop-and-ask decisions, else `skipped: nothing new` | contribution `contributions/construction/code-generation.md` (`after-step:1`, `before-step:4`) |
| 4 | After Build and Test (and CI Pipeline), before Operation | after quiz: 5-minute explanation + 3 cards | stage `opsta-quiz-after` (shown as 3.8) |

Stage numbers: the `number:` in each stage file (2.95 and 3.65) is only an ordering hint. AI-DLC 2.11.5
numbers a new plugin stage itself, on its first compile, past its phase's highest core number: after Delivery
Planning (2.9) the inception stage becomes 2.10, and after CI Pipeline (3.7) the after stage becomes 3.8
(upstream `docs/reference/18-plugin-mechanism.md`, "Number seeding for NEW slugs"). Among new stages of
one phase the order comes from `requires_stage`; the hint only breaks ties.

Why points 1 and 3 are contributions and not stages of their own: in AI-DLC 2.11.5 a plugin stage always
compiles after every core stage of its phase (ordering a plugin stage before a core stage is upstream RFC
#1100), and a per-Unit plugin stage runs after that Unit's Code Generation. A stage could not sit before
Approval & Handoff or before Code Generation, so those points are spliced into the core stage, under a
heading that starts with `(opsta-quiz, point N of 4)` so the human still sees it. Points 2 and 4 are real
stages with their own approval gate and a record (`opsta-quiz-inception-round`, `opsta-quiz-after-round`).

## Files

```text
adapters/aidlc/
  README.md                                   this file
  opsta-quiz/                                 the plugin root (folder name = plugin name)
    .aidlc-plugin/plugin.json                 manifest: stages + contributions
    stages/inception/opsta-quiz-inception.md  point 2
    stages/construction/opsta-quiz-after.md   point 4
    contributions/ideation/approval-handoff.md    point 1
    contributions/ideation/scope-definition.md    point 1 fallback
    contributions/construction/code-generation.md point 3
```

## Install (steps an agent can follow)

Placeholders: `<skill>` is the `opsta-ai-sdlc-quiz` folder of the skills repository (this README is at
`<skill>/adapters/aidlc/README.md`); `<project>` is the AI-DLC project; `<out>` is any empty build folder
outside the project. AI-DLC must already be set up in the project (`aidlc config`), and `aidlc` must be on
`PATH` (on a copy install use `bun <harness-dir>/tools/aidlc.ts` wherever `aidlc` is written below).

1. **Install the core skill** into the project's skills folder, if the harness does not already have it
   from a plugin:

   ```bash
   cp -r <skill> <project>/.claude/skills/opsta-ai-sdlc-quiz     # Claude Code
   cp -r <skill> <project>/.kiro/skills/opsta-ai-sdlc-quiz       # Kiro IDE / Kiro CLI
   ```

   On Claude Code the `opsta-ai-sdlc-quiz` plugin of the skills marketplace also works, and adds the Stop
   hook of `adapters/claude-code/`.
2. **Validate and build** the plugin for the harness (`claude`, `kiro` for Kiro IDE and Kiro CLI v3,
   `kiro-v2`, `codex`, ...):

   ```bash
   aidlc plugin validate <skill>/adapters/aidlc/opsta-quiz
   aidlc plugin build claude <out>/opsta-quiz --plugin-root <skill>/adapters/aidlc/opsta-quiz
   ```

   Both must exit 0. The warning `compose-hook-absent` is expected: build injects the current hook.
3. **Compose it into the project.** Pick one:
   - Any harness, no host store (tested on Claude Code):

     ```bash
     cd <project>
     AIDLC_PLUGIN_ROOT=<out>/opsta-quiz AIDLC_PROJECT_DIR=<project> AIDLC_HARNESS_DIR=.claude \
       aidlc engine plugin sync
     ```

     Use `AIDLC_HARNESS_DIR=.kiro` for Kiro. Expect `plugin sync complete`.
   - Claude Code host store (not tested here): `<out>/opsta-quiz` carries `.claude-plugin/marketplace.json`
     (catalogue `opsta-quiz-plugins`). In Claude Code run `/plugin marketplace add <out>/opsta-quiz`, then
     `/plugin install opsta-quiz@opsta-quiz-plugins`; its SessionStart hook composes on the next session.
   - Kiro folder drop: build with `kiro` instead, copy `<out>/opsta-quiz/.kiro` into `<project>/`, then run
     the sync above with `AIDLC_PLUGIN_ROOT=<project>/.kiro/aidlc-plugins/opsta-quiz` and
     `AIDLC_HARNESS_DIR=.kiro`.
4. **Check** that it composed:

   ```bash
   grep -c 'plugin:opsta-quiz' <project>/.claude/aidlc-common/stages/ideation/approval-handoff.md   # 2 or more
   grep -o '"opsta-quiz-[a-z]*"' <project>/.claude/tools/data/stage-graph.json | sort -u          # inception + after
   ```

   Before composing into a real project you can dry-run it on a temporary copy:
   `aidlc plugin test <skill>/adapters/aidlc/opsta-quiz --install <project> --harness claude` (must print
   `Plugin test: CLEAN`).
5. **Ask the user** whether to commit the changed `.claude/` (or `.kiro/`) files so teammates get the same workflow;
   only after a yes, commit that path alone (`git commit -m "..." -- .claude`), never other staged work, never push.

## Update

- **New version of the skill or the plugin:** update the skills repository, copy the skill folder again
  (step 1), then build and sync again (steps 2-3). Compose is idempotent and replaces the old fragments.
- **After an AI-DLC upgrade or reinstall** (`aidlc config` again, a new runtime): the stock stage files come
  back without the fragments. Run the sync of step 3 again (or `/aidlc plugin sync`), then check (step 4).
  `/aidlc --doctor` shows a broken state as "Composed plugin surface".
- **Turn it off for one project:** `aidlc engine plugin select` with the plugin list minus `opsta-quiz`.

## How it composes with the core skill

- The stage and fragment text names the skill's files (`SKILL.md`, `references/before.md`,
  `references/after.md`) and only overrides the size (5, 3, 1-3 questions, or the after quiz) and the
  source of "the agreed plan" (the Ideation or Inception artifacts of the AI-DLC record).
- Gaps found by a quiz become decisions in the AI-DLC artifact they belong to (Ideation: the
  `decision-log` of Approval & Handoff; Inception: the artifact the question rests on; per Unit: that
  Unit's design).
- All quiz rounds of one AI-DLC workflow share one slug and one `quiz/PENDING` line, written by the first
  before quiz and removed by the after quiz at point 4.
- The skill's own triggers still hold outside AI-DLC; inside it, the plugin's points are where they fire.
