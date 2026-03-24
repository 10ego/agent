---
name: pr-comments
description: Retrieve unattended GitHub pull request review comments and triage whether each comment should be addressed or skipped. Use when asked to collect PR feedback, list unresolved review comments, or recommend action for each comment before writing replies.
---

# PR Comments

Fetch and triage unresolved PR review comments.

## Run

1. Set the skill path.
```bash
SKILL_DIR="${CODEX_HOME:-$HOME/.codex}/skills/pr-comments"
```
2. Fetch unattended comments.
```bash
bash "$SKILL_DIR/scripts/pr-comments.sh" "$ARGUMENTS"
```
If `ARGUMENTS` is provided, pass a numeric review ID or a review URL containing `pullrequestreview-<id>`.

## Output Expectations

For each returned comment:
- Recommend `address` or `skip`.
- Provide one concise rationale.
- Identify any prerequisite code change for `address` comments.

## References

- Read `references/fetch-comments.md` for fetch and triage guidance.
