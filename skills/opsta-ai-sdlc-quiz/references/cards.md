# Cards: bad and good

Fictional project for all examples: a bike-share service. The feature just built lets a rider end a trip
at a full dock by locking the bike next to it ("overflow return"). Module `dockd` handles returns;
decision R-4 (made by the AI while coding, never reviewed) charges a 2-unit fee for overflow returns;
R-2 (approved in a batch) keeps overflow bikes out of the dock's free-space count.

## Bad card 1: unexplained names, unread document, too broad

> Q3. How does `dockd` apply R-4 in the new flow described in section 8 of the design note?

What went wrong:
- `dockd` and R-4 are project-only names the human was never told about.
- Section 8 was never sent to the human: they cannot answer from what they have seen.
- "How does it apply" is too broad: any answer is half right, so the grade means nothing.

Grade it "not evaluated", say it was your question that failed, rephrase, and ask again.

## Bad card 2: choices and an answer inside the question

> Q2. When a dock is full the rider can lock the bike beside it, and I made the code charge a small fee
> for that. Is that right? (a) yes (b) no, it should be free

What went wrong:
- The question tells the answer ("I made the code charge a small fee").
- a/b tests recognition. A "yes" here proves nothing about what the human expects.

## Bad card 3: the answer does not change the code

> Q1. Which logging library does the return handler use?

Whatever the human answers, nothing gets built differently. Drop it.

## Good card

**Story.** Rider Mai reaches Riverside dock at 08:55. All 12 slots are full. She locks bike 3071 to the
rail beside the dock and ends the trip in the app.

**Picture.**

```
Mai ends trip ──> return handler ──> dock full? ──yes──> overflow return ──> fee? ──> trip closed
                                         │
                                         └──no──> normal return ──> trip closed
```

**Why it matters.** If we read this differently, riders are either charged when they did nothing wrong or
the dock fills with bikes the count does not show, and the next rider is sent to a dock with no room.

**Question.** What should Mai pay for this trip, and what should the next rider see as free space at
Riverside dock? Answer in your own words.

**Glossary.**
- *overflow return*: ending a trip with the bike locked beside a full dock instead of in a slot.
- *free-space count*: the number of empty slots the app shows for a dock.

Sealed expected answer for this card (in the answers file, not in the card): "Mai pays the normal fare
plus the 2-unit overflow fee (AI-made decision, never reviewed: weight it). Riverside still shows 0 free,
because overflow bikes are not counted as free space (batch-approved)."

Why it is good: a real situation, real names explained, a picture of the actual branch, the risk in one
line, an open question whose two answers would change the code, and no answer inside it. It targets an
AI-made decision and a batch-approved one.
