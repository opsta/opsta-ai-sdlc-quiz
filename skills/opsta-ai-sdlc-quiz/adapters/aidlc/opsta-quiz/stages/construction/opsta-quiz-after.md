---
slug: opsta-quiz-after
number: 3.65
name: "opsta-quiz: After quiz"
plugin: opsta-quiz
phase: construction
execution: ALWAYS
condition: Always executes once after Build and Test, before the Operation phase.
lead_agent: aidlc-delivery-agent
support_agents:
  - aidlc-quality-agent
mode: inline
produces:
  - opsta-quiz-after-round
consumes:
  - artifact: build-and-test-summary
    required: false
  - artifact: code-summary
    required: false
requires_stage:
  - build-and-test
scopes:
  - enterprise
  - feature
  - mvp
  - poc
  - bugfix
  - refactor
  - security-patch
  - infra
  - classic
  - workshop
  - express
ars:
  targets: [ua, r]
  cost: 2
  role: core
inputs: Code summaries of every Unit, the build-and-test summary, quiz/QUIZ-LOG.md, the sealed answers files of this workflow
outputs: opsta-quiz-after-round.md (under this stage's record dir, engine-resolved), plus the quiz files of the opsta-ai-sdlc-quiz skill under quiz/
---

# opsta-quiz: After quiz (point 4 of 4)

MANDATORY: Follow stage-protocol.md for approval gates, question format, and completion messages.

All Units are built and tested. Before the work moves to Operation, explain what was built and check with 3
scenario cards that the human understands it the way it really works. This stage runs the
`opsta-ai-sdlc-quiz` skill; it does not copy the skill's rules.

## Steps

### Step 1: Load the skill and the Construction record

Open the `opsta-ai-sdlc-quiz` skill: the folder whose `SKILL.md` has `name: opsta-ai-sdlc-quiz`
(`.claude/skills/`, `.kiro/skills/`, `.agents/skills/`, or the harness's plugin folder). Read its `SKILL.md`
and `references/after.md`. If it is not installed, stop and tell the human: the `opsta-quiz` plugin needs it.

Read every Unit's code summary and code-generation plan, the build-and-test summary, `quiz/QUIZ-LOG.md` and
the sealed answers files of this workflow.

### Step 2: Run the after quiz

Follow `references/after.md` steps 0-5: a 5-minute explanation with one picture of the real flow, then 3
scenario cards, sealed before they are sent. Pick the topics in this order:

1. decisions you made on your own during Construction (code-generation plans, deviations from the design);
2. Units whose per-Unit check was `skipped: nothing new`: the human has not been asked about them yet;
3. decisions approved in a batch.

STOP for the answers. Grade, re-explain and ask again until every card has a grade the human accepted.

The small-work skip of SKILL.md applies to the whole workflow's diff, not one Unit. Only the human may skip
otherwise (risk in one sentence, `skipped: human`, `quiz/PENDING` stays).

### Step 3: Log, clear PENDING, record

Do after.md step 6: log the round with the worth-the-time answer and remove `quiz/PENDING` in one commit.
Then write `opsta-quiz-after-round.md` in this stage's record dir:

```markdown
# opsta-quiz: After quiz

## Round
date, the 16-hex seal and sealed file name, result per card, the worth-the-time answer

## Decisions
one line per mismatch or disagree: the decision or revert it led to
```

### Step 4: Open the Approval Gate

Run `{{INVOKE}} engine orchestrate report --stage opsta-quiz-after --result awaiting-approval`.

### Step 5: Present Completion & Request Approval

Completion emoji: :handshake:
Review path: this stage's engine-resolved record dir.
Standard 2-option approval (Approve / Request Changes).
STOP for the human response. Report Approve with
`--result approved --user-input '<exact choice>'`; report
Request Changes with `--result rejected --user-input '<feedback>'`, revise the
artifacts, then report `--result revised` before re-presenting.

## Learn

While running this stage, record observations in the engine-created
`<record>/<phase>/<stage>/memory.md`. Treat it as an output-only target:
never read, probe, create, or initialize it. Follow the active harness's
diary-write discipline when inserting entries under Interpretations,
Deviations, Tradeoffs, and Open questions, each with an ISO 8601 timestamp.
