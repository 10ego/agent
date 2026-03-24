# Respond To PR Review Comments

Use this reference only after implementation is complete.

For each addressed comment:
- State exactly what changed.
- Keep replies short and concrete.

For skipped comments:
- Provide a concise, respectful reason.

Resolve context:

```bash
OWNER=$(gh pr view --json headRepositoryOwner --jq '.headRepositoryOwner.login')
REPO=$(gh pr view --json headRepository --jq '.headRepository.name')
PR_NUMBER=$(gh pr view --json number --jq '.number')
```

Post reply:

```bash
gh api --method POST \
  -f body="$REPLY_MESSAGE" \
  "/repos/$OWNER/$REPO/pulls/$PR_NUMBER/comments/$COMMENT_ID/replies"
```

If comment IDs are missing, run the fetch skill:

```bash
SKILL_DIR="${CODEX_HOME:-$HOME/.codex}/skills/pr-comments"
bash "$SKILL_DIR/scripts/pr-comments.sh" "$ARGUMENTS"
```
