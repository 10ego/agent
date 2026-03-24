---
name: pr-review
description: Draft and post final replies to GitHub pull request review comments after code changes are complete. Use only when implementation is done and you are ready to close the review loop with comment-by-comment responses.
---

# PR Review

Use this skill only after the related code changes are complete.

## Preconditions

- Comment IDs for the addressed comments are known.
- Reply text is ready or can be drafted from completed changes.

## Run

1. Resolve repository context.
```bash
OWNER=$(gh pr view --json headRepositoryOwner --jq '.headRepositoryOwner.login')
REPO=$(gh pr view --json headRepository --jq '.headRepository.name')
PR_NUMBER=$(gh pr view --json number --jq '.number')
```
2. Post each reply.
```bash
gh api --method POST \
  -f body="$REPLY_MESSAGE" \
  "/repos/$OWNER/$REPO/pulls/$PR_NUMBER/comments/$COMMENT_ID/replies"
```

## References

- Read `references/respond-comments.md` for reply guidance and fallback fetch instructions.
