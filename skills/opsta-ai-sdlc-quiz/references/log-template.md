# Log and file formats

All files live in `quiz/` at the repository root unless `CLAUDE.md` or `AGENTS.md` has a line
`opsta-ai-sdlc-quiz folder: <path>`. Track all of them in git. Write their content in the user's language;
keep file names and column order as below.

Never write secrets, credentials or personal data into the log or the answer files: these files are committed
and read by reviewers. If an answer or a card needs one (a token, a password, a person's name, an e-mail
address, a phone number), write `[redacted]` in its place, and say so in the log row.

## quiz/QUIZ-LOG.md

```markdown
# Quiz log

| date | mode | topic | result | gaps and decisions | worth the time? | sha256 (first 16) |
|---|---|---|---|---|---|---|
| 2026-11-20 | before | overflow return: fee, free-space count, return window, dock alerts, refunds | match 3, partial 1 (Q2), mismatch 1 (Q4) | Q4: AI thought alerts go to riders, owner said operators only -> decision R-7. Q2 partial: fee amount not mentioned | - | 3f9c0a1b2d4e5f60 (`2026-11-20-overflow-return-ai-answers.md`, commit a1b2c3d) |
| 2026-11-27 | after | overflow return as built | match 2, disagree 1 (card 1) | card 1: owner wants no fee in the first week -> decision R-8, change planned | yes, card 3 was the useful one | 7e1d2c3b4a596877 (`2026-11-27-overflow-return-ai-answers.md`, commit d4e5f6a) |
| 2026-11-28 | after | typo fix in rider email | skipped: small | - | - | - |

## Human answers

2026-11-20 before: 1) ... 2) ... (as written, not paraphrased)
2026-11-27 after: card 1) ... card 2) ... card 3) ... worth the time: ...
```

Columns:
- **mode**: `before` or `after`.
- **result**: counts of match, partial, mismatch, not evaluated, disagree, with question numbers for anything
  but match. A skipped round says `skipped: human` or `skipped: small`.
- **gaps and decisions**: what differed and the decision it produced (register id, or the decision itself
  when there is no register).
- **worth the time?**: the human's answer to the last after-quiz question; `-` in before rounds.
- **sha256**: first 16 hex, file name and commit; `not sealed` when hashing was impossible.

## quiz/YYYY-MM-DD-\<slug\>-ai-answers.md (one per round, sealed)

```markdown
# After quiz: overflow return (2026-11-27). AI expected answers, sealed before the human answered

1. (card 1, AI-made decision R-4) Mai pays the normal fare plus the 2-unit overflow fee. Riverside shows 0 free.
   Rests on: return handler fee branch; R-2 (batch) for the count.
2. ...
```

One numbered answer per question, each with what it rests on (plan section, decision, or `file:line`).

## quiz/PENDING

One line, written and committed at the end of a before quiz:

```
overflow-return: after quiz owed (before quiz 2026-11-20)
```

Removed in the same commit that logs the after quiz (or a `skipped: small` row). A `skipped: human` row
leaves it in place. The Claude Code adapter reminds once per session while it exists.
