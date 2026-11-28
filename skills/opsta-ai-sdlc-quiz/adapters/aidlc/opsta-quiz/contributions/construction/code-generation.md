---
target: code-generation
plugin: opsta-quiz
fragments:
  - anchor: after-step:1
    order: 100
  - anchor: before-step:4
    order: 100
---

## fragment: after-step:1

### Step 1b (opsta-quiz, point 3 of 4): Quiz on new decisions of this Unit, 0-3 questions

The Unit's functional, NFR and infrastructure designs are done; no code for this Unit exists yet. Earlier
quiz rounds of this workflow already covered the Ideation and the Inception, so ask only about what is new.

1. Read `quiz/QUIZ-LOG.md` and the sealed answers files of this workflow, then list the decisions in the
   design artifacts you read in Step 1 that **no earlier round asked about** and that hit the
   **stop-and-ask list** of the `opsta-ai-sdlc-quiz` skill's `SKILL.md` (changes a contract, schema, API,
   CLI flag or output file; adds a dependency; widens scope; leaves a test failing; touches files owned by
   another line of work).
2. **Nothing on that list:** add a row to `quiz/QUIZ-LOG.md` with mode `before`, topic
   `<unit name>: per-Unit check`, result `skipped: nothing new`, and go on to Step 2. This is not a skip of
   the quiz: the after quiz asks about these Units.
3. **Something on that list:** run the skill's `references/before.md` with 1-3 questions, one per new
   decision, most risky first (decisions you made alone, then decisions approved in a batch). Seal before
   you ask, STOP for the answers, turn every gap into a decision in this Unit's design artifacts, log the
   round. Do not write the plan in Step 2 before every gap is decided.

## fragment: before-step:4

### Step 3b (opsta-quiz): Stop during generation on a new stop-and-ask decision

While you run Step 4, if you reach a decision that no quiz round of this workflow covered and that hits the
stop-and-ask list (above), stop writing code for it. Ask about it as in Step 1b item 3 (1-3 questions,
sealed first), wait for the answers, record the decision, then continue. Do not choose for the human and
carry on, even when one option looks obviously right.
