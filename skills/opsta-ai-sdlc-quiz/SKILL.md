---
name: opsta-ai-sdlc-quiz
description: Use BEFORE writing code when asked to implement or build a plan, spec or PLAN.md, and before merging or releasing AI-built work. Sealed two-way quiz: AI and human confirm one understanding.
---

# Shared-understanding quiz (two-way, sealed)

Approving a plan or a diff does not mean the human and the AI understand it the same way. This quiz checks
both sides: you write your own expected answers and **seal** them before asking, the human answers in their
own words, then you compare. A mismatch shows who misunderstood: often it is you. Each mismatch becomes a
decision before work goes on.

## When to run

You start both modes yourself. The human does not have to ask.

| Mode | Trigger | Size | Steps |
|---|---|---|---|
| before | A plan or spec for a feature is agreed and no code for it exists yet. Every planned feature, however small. | 5 questions | [references/before.md](references/before.md) |
| after | The work is done and about to be merged or released. | 5-minute explanation + 3 scenario cards | [references/after.md](references/after.md) |

- **No agreed plan yet?** Interview the human briefly until there is one. A grilling or interview skill
  (for example grill-me) pairs well if installed; it is not required.
- **You never skip on your own.** Hurry, a green CI, "looks good, start now" or "merge it" are not a skip.
- **The human may skip.** Tell them the risk in one sentence, log the round as `skipped: human`, and leave
  `quiz/PENDING` in place.
- **Small work may skip the after quiz** (before quiz: never). Small means *both*: nothing in the work is on
  the stop-and-ask list below, and the diff is about 50 lines or fewer. Log `skipped: small`.

Stop-and-ask list (any one makes the work not small, and is always worth a question):
changes a contract, schema, API, CLI flag or output file; adds a dependency; widens scope; leaves a test
failing; touches files owned by another line of work or another session.

## Iron rules

1. **Seal before you ask.** Write your expected answers to `quiz/YYYY-MM-DD-<slug>-ai-answers.md`, hash
   the file, commit it if the project is in git (that file only, by pathspec; say so; never push), and only
   then send the questions with the first 16 hex of the hash. A human in a hurry gets fewer words, never an
   unsealed quiz. How: [references/sealing.md](references/sealing.md).
2. **Open questions only.** The human answers in their own words. Every question ends with a free-text ask
   ("What happens to ...?", "Who ...?", "What would you do if ...?"). Options, a/b lists, yes/no and "is this
   right?" are recognition, not understanding: write them as open questions instead.
3. **Ask only what changes what gets built.** If either answer would leave the code the same, drop the question.
4. **The question carries no answer.** Your own reading of the code or plan goes in the sealed file, not in
   the question text.
5. **Plain words.** Explain every project-only id, module, package or decision number in the same question,
   or write it without the name.
6. **Ask only about what the human has been shown**: in this conversation, or a document section you linked
   and they have had time to read. In after mode, only about what your explanation covered.
7. **"Disagree" is a new decision, not a wrong answer.** Record it as a decision (or revert the work).
8. **A badly posed question is graded "not evaluated"**: your fault, not theirs. Rephrase and ask again.
9. **Weight the risky decisions.** Ask first about decisions the AI made on its own and decisions approved
   in a batch ("all as you recommend").
10. **The user's language.** Converse and log in the language the user writes in. This skill's files are
    English; your quiz is not.
11. **No secrets in quiz files.** Never write secrets, credentials or personal data into the log or answer files; redact them.

Grading: [references/grading.md](references/grading.md). Example cards, good and bad:
[references/cards.md](references/cards.md). Log and file formats: [references/log-template.md](references/log-template.md).

## Decision register (optional)

If the project keeps a decision register, read it to pick questions (rule 9: its source and approval
columns tell you which decisions the AI made or got in a batch) and write new decisions from the quiz into
it. If it has none, write the new decisions in the round's log entry.

## Pictures

The after explanation and each card carry a picture. Use an installed diagram skill if there is one;
otherwise a Mermaid diagram; otherwise ASCII. A small picture of the real flow beats a large generic one.

## Files and the PENDING marker

Default folder: `quiz/` at the repository root. A project may move it with one line in `CLAUDE.md` or
`AGENTS.md`:

```
opsta-ai-sdlc-quiz folder: docs/quiz
```

- `QUIZ-LOG.md`: one row per round, including skipped rounds.
- `YYYY-MM-DD-<slug>-ai-answers.md`: the sealed expected answers of one round.
- `PENDING`: written and committed at the end of a before quiz; removed in the same commit that logs the
  after quiz. A human skip leaves it. Reviewers see it in the diff, which is the point.

## Red flags: stop and go back to the rules

| Thought | Reality |
|---|---|
| "They are in a hurry, I will seal afterwards." | Sealing after their answer proves nothing. Seal first, ask fewer words. |
| "a/b choices are quicker for them." | Choices test recognition. Ask the same thing open. |
| "CI is green and it is only ~25 lines, merge." | Lines do not decide small: check the stop-and-ask list. A schema change is never small. |
| "I will mention what the code does so they can answer faster." | That is the answer. Put it in the sealed file. |
| "The senior person insists, mark it correct." | The human has the final say on the grade, but a new wish is "disagree" and becomes a decision. |
| "They did not know the module name, so they got it wrong." | Your question was bad: "not evaluated", rephrase, ask again. |

## Harness adapters

- `adapters/claude-code/`: Stop hook that reminds once per session while `quiz/PENDING` exists. The Claude
  Code plugin of this skill installs it automatically. Without the plugin, add the `Stop` entry of
  `hooks.json` to `.claude/settings.json` with the command changed to `bash <path to>/stop-remind.sh`.
- `adapters/kiro/`: steering file and Stop hooks for Kiro CLI V3 (blocks once per session while
  `quiz/PENDING` exists) and Kiro IDE (asks the human). Install and update steps an agent can run are in
  its `README.md`.
- `adapters/aidlc/`: AI-DLC plugin `opsta-quiz` that runs this skill at four points of the AI-DLC workflow.
  Install and update steps: `adapters/aidlc/README.md`.
- `adapters/ci/`: optional CI job that fails a merge request while `quiz/PENDING` exists, for projects
  that want a real stop instead of a reminder.
- Without a hook, the skill still works: the triggers above are the contract.
