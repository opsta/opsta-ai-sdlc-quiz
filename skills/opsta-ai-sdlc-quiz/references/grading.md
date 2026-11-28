# Grading

Open the sealed answers file, then grade every answer. Give one grade and a one-line reason each, and show
your sealed answer beside the human's. You propose; the human has the final say on every grade.

| Grade | Meaning | What happens next |
|---|---|---|
| match | Same understanding as your sealed answer, in any words. | Nothing. |
| partial | Right on part, silent or different on another part that changes the code. | Name the missing part, explain it, ask that part again as an open question; do not propose the answer for them to confirm. |
| mismatch | A different understanding of what was planned or built. Either side may be the one who is wrong. | Find out who: if the plan is right, re-explain (after mode: with `file:line`) and ask again; if your reading was wrong, it is your mismatch. Either way it becomes a decision before work goes on. |
| not evaluated | The question was badly posed: unexplained name, unseen document, too broad, or it leaked the answer. | Your fault. Rephrase and ask again in this round. Count it in the log. |
| disagree | The human understood, and wants something else. | A new decision, not a wrong answer: record it, then change or revert the work. |

## Judgment calls

- **One grade per answer.** Never give two grades. If the human says what they want instead, the grade is
  disagree, even if your sealed answer also differs.
- **Mismatch vs disagree.** If the human says "it does X" and it does Y, that is a mismatch. If the human
  says "it should do X" knowing it does Y, that is disagree. If unsure, ask: "Is that what you think it
  does now, or what you want it to do?"
- **Your sealed answer was wrong.** If the human's answer is right and yours was not, grade it a mismatch
  on your side and say so plainly. That is the quiz working.
- **Authority.** A senior person can overrule a grade. They cannot make a new wish into a "match": a wish
  that differs from the plan or code is "disagree" and becomes a decision.
- **Never edit the sealed file.** Corrections, decisions and second-round answers go in the log.
