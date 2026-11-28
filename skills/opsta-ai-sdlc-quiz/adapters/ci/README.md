# CI check (optional)

The hooks only remind. If a project wants merging to stop while the after quiz is owed, add one of these jobs
and make it a required check (GitLab: "Pipelines must succeed"; GitHub: branch protection required check).

- GitLab CI: copy the `quiz-pending` job from `gitlab-ci.yml` into `.gitlab-ci.yml`.
- GitHub Actions: copy `github-quiz-pending.yml` to `.github/workflows/quiz-pending.yml`.

The job fails when `quiz/PENDING` exists. It passes after the after quiz is logged and `PENDING` is removed,
or after the human skips it and someone deletes `PENDING` on purpose (that deletion is visible in the diff).
