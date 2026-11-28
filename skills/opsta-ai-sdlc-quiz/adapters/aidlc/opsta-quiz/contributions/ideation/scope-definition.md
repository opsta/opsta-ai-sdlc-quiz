---
target: scope-definition
plugin: opsta-quiz
fragments:
  - anchor: before-step:6
    order: 100
---

## fragment: before-step:6

### Step 5b (opsta-quiz, point 1 fallback): Before quiz when this workflow has no Approval & Handoff

Read the Stage Progress of this workflow. If Approval & Handoff (`approval-handoff`) will run, do nothing
here: the point 1 quiz runs there. If it is SKIP (the `mvp` scope skips it), run the point 1 quiz now,
before you present this stage for approval: open the `opsta-ai-sdlc-quiz` skill (the folder whose `SKILL.md`
has `name: opsta-ai-sdlc-quiz`), follow its `references/before.md` with 5 questions about the intent
statement, the scope document and the intent backlog, seal before you ask, STOP for the answers, write the
gaps as decisions into the scope document's open decisions, then log the round and write `quiz/PENDING`.
Use the intent slug of this workflow in the file names.
