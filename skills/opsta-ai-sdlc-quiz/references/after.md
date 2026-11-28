# After quiz: explain, then 3 scenario cards, before merge or release

Each step ends on its done-when line. Do not start the next step before it holds.

## 0. Start it yourself

When the work is done and about to be merged or released, start this quiz without being asked. Check the
skip rules in SKILL.md: you never skip on your own; the human may skip (risk in one sentence, log
`skipped: human`, `PENDING` stays); small work may skip (nothing on the stop-and-ask list *and* diff about
50 lines or fewer: log `skipped: small`, remove `PENDING`).
If no before quiz ran for this work, there is no `PENDING` to clear; run the after quiz anyway and do not
create one.
Done when: the quiz is running, or a skip row is logged.

## 1. Explain what was built (a 5-minute read)

Write a short explanation the human can read in about five minutes, with one picture (diagram skill, else
Mermaid, else ASCII) of the real flow. Cover:

- what changed, in plain words, with the real names (files, endpoints, tables, functions) explained once;
- where the code differs from the plan, and every decision you made on your own while building;
- what is not done or not wired yet.

Simple things are explained right here in the message, not only by a link to a document.
Done when: everything the cards will ask about is in this explanation.

## 2. Pick 3 topics and seal your answers

Pick 3 topics from the diff and the decisions made during the work. Weight decisions the AI made alone and
decisions approved in a batch, and any deviation from the plan. Each topic must pass "would a different
answer change the code?". Write your expected answers to `quiz/YYYY-MM-DD-<slug>-ai-answers.md` and seal
them ([sealing.md](sealing.md)).
Done when: the file is hashed and, in git, committed. No card has been sent yet.

## 3. Send 3 scenario cards

One message, in the user's language: the explanation, the first 16 hex of the hash with the file name, and
the 3 cards. Each card has these five parts, in this order (examples: [cards.md](cards.md)):

1. **Story**: one concrete situation with real names from this work ("Order 1042 is cancelled at 10:05 ...").
2. **Picture**: drawn in the card itself: the few lines of the flow the story touches (copy them out of
   the explanation's picture; "see above" is not a picture).
3. **Why it matters**: one or two lines on what goes wrong if we read it differently, without saying what
   the code does.
4. **Question**: exactly one open question about the story's situation, answered in their own words, with
   no answer inside it. Exactly one ask per card, in any language (Thai has no question mark): no "and",
   no second clause asking something else. If you want two things, the second one is another card or
   nothing. No yes/no questions: ask what happens, why, or what they would do.
5. **Glossary**: every name in the card that is not plain language, in one line each.

The worth-the-time question belongs to step 5, after grading; this message ends with the third card.
Done when: 3 cards sent, each with all five parts.

## 4. Grade, re-explain, ask again

Grade each answer ([grading.md](grading.md)) with a one-line reason; show your sealed answer beside theirs.
Show the grades and wait for the human to accept them before changing any code. A disagree changes only
what the human asked for, nothing wider.

- **mismatch or partial**: explain the point again, pointing at the code (`file:line`), then ask the same
  point a different way. Repeat until it is a match, or the human decides to change the work.
- **disagree**: the human wants something else. Revert the work, or record a new decision and plan the change.
- **not evaluated**: rephrase and ask again.

Done when: every card has a final grade the human accepted and every disagree has a decision or a revert.

## 5. Ask whether it was worth the time

Last question, open: "Was this quiz worth the time? What would you cut or add?" Log the answer as it is.
Done when: the answer is in hand (or the human declined to answer: log `no answer`).

## 6. Log and clear PENDING

Add the row to `quiz/QUIZ-LOG.md` (with the worth-the-time answer) and the human's answers under it, remove
`quiz/PENDING`, and commit both in one commit that holds only the quiz files, using a pathspec:
`git add -A -- quiz/QUIZ-LOG.md quiz/PENDING && git commit -m "quiz: after round <slug>" -- quiz/QUIZ-LOG.md quiz/PENDING`.
Tell the human you made the commit (short hash) and never push it.
Done when: that commit exists. Only now merge or release.

If the project moved the quiz folder (`opsta-ai-sdlc-quiz folder: <path>`), use that folder instead of `quiz/`
in every path and commit command above.
