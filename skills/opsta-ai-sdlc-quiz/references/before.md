# Before quiz: 5 questions, per planned feature, before any code

Each step ends on its done-when line. Do not start the next step before it holds.

## 1. Check there is an agreed plan

Find the plan or spec the human agreed to for this feature. If there is none, interview the human briefly
(a grilling skill such as grill-me if installed) and write the result down.
Done when: you can link the agreed plan, section by section.

## 2. Pick 5 questions

Candidates are the points where a different answer would change what you build: data shape, who does what,
what happens on failure, limits and numbers, what is out of scope. Rank them:

1. decisions the AI made on its own and nobody reviewed,
2. decisions approved in a batch ("all as you recommend"),
3. anything on the stop-and-ask list in SKILL.md,
4. everything else.

Drop any candidate whose answer would leave the code the same, and any that needs a document the human has
not been shown. Turn each into a concrete situation ("A rider cancels at 10:05 for the 10:00 slot ...")
rather than a definition ("What is D-9?").
Done when: 5 questions, each tied to a plan section, each passing rules 3-6 of SKILL.md.

## 3. Write and seal your expected answers

Write `quiz/YYYY-MM-DD-<slug>-ai-answers.md` (format: [log-template.md](log-template.md)): for each
question, the answer you expect and which plan section or decision it rests on. Then seal it
([sealing.md](sealing.md)).
Done when: the file is hashed and, in git, committed. Nothing has been sent to the human yet.

## 4. Send the questions

One message, in the user's language:

```
Before I write code for <feature>, 5 questions to check we read the plan the same way.
Answer in your own words; short is fine. My answers are sealed: <first 16 hex> (<file name>).

1. <2-3 lines of context in plain words: what this part of the plan does and why it matters>
   Plan: <link to the section>
   <open question>
...
```

Done when: every question has context, a link, and an open question with no answer inside it.

## 5. Grade

When the human answers, open the sealed file and grade each answer ([grading.md](grading.md)): one grade and
a one-line reason per question. Show your expected answer next to theirs. The human has the final say.
Done when: every question has a grade the human has seen.

## 6. Turn gaps into decisions

Every mismatch and every disagree becomes a decision: in the register if the project has one, otherwise in
the log entry. A "not evaluated" question is rephrased and asked again in the same round.
Done when: no mismatch, disagree or not-evaluated question is left open. Do not start coding before this holds.

## 7. Log and mark the after quiz as owed

Add the row to `quiz/QUIZ-LOG.md` and the human's answers under it. Write `quiz/PENDING` with one line
(`<slug>: after quiz owed (before quiz <date>)`). Commit both, and only them, using a pathspec:
`git add -- quiz/QUIZ-LOG.md quiz/PENDING && git commit -m "quiz: before round <slug>" -- quiz/QUIZ-LOG.md quiz/PENDING`.
Tell the human you made the commit (short hash) and never push it.
Done when: the log row, the human answers and `PENDING` are committed.

If the project moved the quiz folder (`opsta-ai-sdlc-quiz folder: <path>`), use that folder instead of `quiz/`
in every path and commit command above.
