# Sealing the expected answers

Sealing exists so you cannot quietly agree with the human after reading their answer. It is not
anti-cheating; it keeps your own understanding honest. Do it before the first question leaves.

## Steps

1. Get today's date from the machine (`date +%F`; never guess it) and write the expected answers to
   `quiz/YYYY-MM-DD-<slug>-ai-answers.md` (format in
   [log-template.md](log-template.md)).
2. Hash it with the first tool that works:

   ```bash
   sha256sum quiz/2026-11-28-overflow-return-ai-answers.md
   shasum -a 256 quiz/2026-11-28-overflow-return-ai-answers.md
   python3 -c "import hashlib,sys;print(hashlib.sha256(open(sys.argv[1],'rb').read()).hexdigest())" quiz/2026-11-28-overflow-return-ai-answers.md
   ```

   ```powershell
   (Get-FileHash -Algorithm SHA256 quiz\2026-11-28-overflow-return-ai-answers.md).Hash.ToLower()
   ```

3. If the project is in git, commit the answers file now, before asking, even if nobody asked you to commit:
   the commit is part of the seal, not a code change. If the project's rules forbid a
   separate commit (for example "one commit per task"), skip this step: the hash shown in the question
   message is the seal, and the answers file goes in with the task's commit.

   Commit only the quiz file, with a pathspec, so other staged work stays out of the commit:

   ```bash
   git add quiz/2026-11-28-overflow-return-ai-answers.md
   git commit -m "quiz: seal expected answers (overflow return, after)" -- quiz/2026-11-28-overflow-return-ai-answers.md
   ```

   Tell the human in the question message that you made this commit (its short hash). Never push it: pushing
   stays the human's call. Never use `git commit -a` or a commit without the pathspec here.

4. Put the first 16 hex characters of the hash and the file name in the message that carries the questions.
   Copy them from the command output (for example `sha256sum <file> | cut -c1-16`); never retype a hash by
   hand, one wrong character breaks the seal.
5. Record the same 16 hex (and the commit, if any) in the log row, again copied from the command output.

## If hashing is impossible

No shell, or no tool above works: write the file anyway, log the round as `not sealed`, and carry on with the
quiz. Say so in the question message.

## After sealing

The file is read-only from now on. If grading shows your answer was wrong, that is a result: log it. A fix to
the file would turn the seal into a lie.

If the project moved the quiz folder (`opsta-ai-sdlc-quiz folder: <path>`), use that folder instead of `quiz/`
in every path and commit command above.
