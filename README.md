# opsta-ai-sdlc-quiz

An agent skill that keeps a human and an AI coding agent on one understanding of the work.
Before code is written, the agent asks five open questions about the agreed plan; before merge or release,
it explains what it built and asks three scenario cards. The agent writes and hashes its own expected answers
first (a sealed file), so it cannot quietly agree after reading the human's answer.
Gaps become decisions; every round is logged in `quiz/QUIZ-LOG.md`, and `quiz/PENDING` shows an owed quiz.

The skill itself is plain Markdown in [`skills/opsta-ai-sdlc-quiz/`](skills/opsta-ai-sdlc-quiz/SKILL.md)
(Agent Skills format). The adapters below only decide where it runs.

## Install

### Claude Code

```text
/plugin marketplace add opsta/opsta-ai-sdlc-quiz
/plugin install opsta-ai-sdlc-quiz@opsta-ai-sdlc-quiz
```

The plugin adds the skill and a Stop hook that reminds the agent, once per session, while `quiz/PENDING`
exists. Update with `/plugin marketplace update opsta-ai-sdlc-quiz`.

### Kiro (CLI and IDE)

Follow [`skills/opsta-ai-sdlc-quiz/adapters/kiro/README.md`](skills/opsta-ai-sdlc-quiz/adapters/kiro/README.md):
it copies the skill, an always-on steering file and a Stop hook into the project's `.kiro/` folder. Pin a
release tag (for example `v1.0.0`); the default branch is the "latest" option.

### AWS AI-DLC

The `opsta-quiz` AI-DLC plugin runs the quiz at four points of the AI-DLC workflow. Install the skill first,
then follow [`skills/opsta-ai-sdlc-quiz/adapters/aidlc/README.md`](skills/opsta-ai-sdlc-quiz/adapters/aidlc/README.md).

### Other agents

Any agent that reads the Agent Skills standard folder can use the skill as it is: copy
`skills/opsta-ai-sdlc-quiz/` to `.agents/skills/opsta-ai-sdlc-quiz/` in the project (or to the agent's own
skills folder). The folder name must stay `opsta-ai-sdlc-quiz`.

```bash
git clone --depth 1 --branch v1.0.0 https://github.com/opsta/opsta-ai-sdlc-quiz.git /tmp/opsta-ai-sdlc-quiz
mkdir -p .agents/skills
cp -R /tmp/opsta-ai-sdlc-quiz/skills/opsta-ai-sdlc-quiz .agents/skills/
```

### Optional: CI check

[`skills/opsta-ai-sdlc-quiz/adapters/ci/`](skills/opsta-ai-sdlc-quiz/adapters/ci/README.md) has a GitLab CI
job and a GitHub Actions workflow that fail a merge request or pull request while `quiz/PENDING` exists.

## Files the quiz writes

All in `quiz/` at the repository root, committed to git: `QUIZ-LOG.md`, one sealed
`YYYY-MM-DD-<slug>-ai-answers.md` per round, and `PENDING` while an after quiz is owed. Never put secrets or
personal data in them. The agent commits only these files, says so, and never pushes.

## License

Apache License 2.0, see [LICENSE](LICENSE) and [NOTICE](NOTICE).
