---
target: approval-handoff
plugin: opsta-quiz
fragments:
  - anchor: after-step:1
    order: 100
---

## fragment: after-step:1

### Step 1b (opsta-quiz, point 1 of 4): Before quiz on the Ideation, 5 questions

This is the main `opsta-quiz` point. The human and you must read the Ideation the same way before the
initiative brief is compiled and approval is asked. Do it now, before Step 2.

1. Open the `opsta-ai-sdlc-quiz` skill: the folder whose `SKILL.md` has `name: opsta-ai-sdlc-quiz`
   (`.claude/skills/`, `.kiro/skills/`, `.agents/skills/`, or the harness's plugin folder). Read its
   `SKILL.md`, then follow its `references/before.md` steps 1-7 with the changes below. If the skill is not
   installed, stop and tell the human: the `opsta-quiz` plugin needs it.
2. **The agreed plan** (before.md step 1) is the Ideation you loaded in Step 1: intent statement, scope
   document, intent backlog, and the constraint register and feasibility notes if they exist. Link each
   question to the artifact and section it rests on.
3. **5 questions.** Weight the answers the human gave in a batch ("all as you recommend") and the scope
   lines you inferred yourself.
4. **Seal before you ask** (sealing.md): write `quiz/YYYY-MM-DD-<intent-slug>-ai-answers.md`, hash it, then
   send the questions with the first 16 hex. Use the intent slug of this workflow for every quiz round of it.
5. **STOP** for the human's answers. Do not compile the brief or ask for approval while the quiz is open.
6. **Gaps become decisions in this stage's `decision-log`** (it is the decision register here); the brief in
   Step 3 uses the decided version.
7. Log the round in `quiz/QUIZ-LOG.md` and write `quiz/PENDING` (before.md step 7). Later quiz rounds of this
   workflow keep this one `PENDING` line; only the after quiz (`opsta-quiz-after`) removes it.

Only the human may skip this quiz (SKILL.md skip rules: risk in one sentence, log `skipped: human`).
