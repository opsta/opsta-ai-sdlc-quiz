---
slug: opsta-quiz-inception
number: 2.95
name: "opsta-quiz: Inception check"
plugin: opsta-quiz
phase: inception
execution: ALWAYS
condition: Always executes once at the end of Inception, after Units Generation and before Construction, wherever Units Generation runs.
lead_agent: aidlc-delivery-agent
support_agents:
  - aidlc-architect-agent
mode: inline
produces:
  - opsta-quiz-inception-round
consumes:
  - artifact: unit-of-work
    required: false
  - artifact: requirements
    required: false
  - artifact: components
    required: false
requires_stage:
  - units-generation
scopes:
  - enterprise
  - feature
  - mvp
  - classic
  - workshop
ars:
  targets: [iae, ua]
  cost: 1
  role: core
inputs: Inception artifacts (requirements, stories, domain design, units of work, delivery plan), quiz/QUIZ-LOG.md
outputs: opsta-quiz-inception-round.md (under this stage's record dir, engine-resolved), plus the quiz files of the opsta-ai-sdlc-quiz skill under quiz/
---

# opsta-quiz: Inception check (point 2 of 4)

MANDATORY: Follow stage-protocol.md for approval gates, question format, and completion messages.

The Inception turned the approved intent into requirements, a design and Units of work. Before any Unit is
built, check with 3 questions that the human reads that design the same way you do. This stage runs the
`opsta-ai-sdlc-quiz` skill; it does not copy the skill's rules.

## Steps

### Step 1: Load the skill and the Inception

Open the `opsta-ai-sdlc-quiz` skill: the folder whose `SKILL.md` has `name: opsta-ai-sdlc-quiz`
(`.claude/skills/`, `.kiro/skills/`, `.agents/skills/`, or the harness's plugin folder). Read its `SKILL.md`
and `references/before.md`. If it is not installed, stop and tell the human: the `opsta-quiz` plugin needs it.

Read the Inception artifacts of this record: requirements, stories (if any), domain design and components,
contracts (if any), units of work and their dependencies, the delivery plan (if any). Read
`quiz/QUIZ-LOG.md` (or the folder the project names with `opsta-ai-sdlc-quiz folder: <path>`) to see what
the Ideation round already asked.

### Step 2: Run the before quiz with 3 questions

Follow `references/before.md` steps 2-6 with **3 questions** instead of 5. The agreed plan is the approved
Inception artifacts; link each question to the artifact and section it rests on. Prefer what the Ideation
round did not cover: how the work is split into Units, data shape and contracts between Units, failure
handling, and anything the Inception decided on its own. Seal before you ask, STOP for the answers, grade,
and turn every gap into a decision in the Inception artifact it belongs to.

### Step 3: Log and record

Add the round to `quiz/QUIZ-LOG.md` (before.md step 7). Keep the one `quiz/PENDING` line of this workflow;
write it if it does not exist yet. Then write `opsta-quiz-inception-round.md` in this stage's record dir:

```markdown
# opsta-quiz: Inception check

## Round
date, the 16-hex seal and sealed file name, result counts (match, partial, mismatch, not evaluated, disagree)

## Decisions
one line per gap: what differed and the decision taken (and where it is recorded)
```

If the human skipped the quiz, the record says `skipped: human` and the one-sentence risk you gave.

### Step 4: Open the Approval Gate

Run `{{INVOKE}} engine orchestrate report --stage opsta-quiz-inception --result awaiting-approval`.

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
