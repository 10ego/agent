# Fetch And Triage PR Review Comments

Fetch all top-level PR review comments without replies.

Treat `ARGUMENTS` as optional:
- Numeric review ID, or
- Review URL containing `pullrequestreview-<id>`.

Run:

```bash
SKILL_DIR="${CODEX_HOME:-$HOME/.codex}/skills/pr-comments"
bash "$SKILL_DIR/scripts/pr-comments.sh" "$ARGUMENTS"
```

Then triage each comment with:
- `address` or `skip`
- One-line rationale
- Required next code action (if any)
