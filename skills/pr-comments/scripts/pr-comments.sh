#!/usr/bin/env bash
set -euo pipefail

# Script to fetch pull request review comments without replies
# Usage:
#   ./pr-review-comments.sh [REVIEW_ID or REVIEW_LINK]

INPUT="${1:-}"

# ===== Help message =====
if [[ "$INPUT" == "-h" || "$INPUT" == "--help" ]]; then
    SCRIPT_NAME=$(basename "$0")
    echo "Usage: $SCRIPT_NAME [REVIEW_ID or REVIEW_LINK]"
    echo
    echo "If no argument is provided, fetches all top-level review comments without replies"
    echo "for the open PR associated with the current branch."
    echo
    echo "Examples:"
    echo "  $SCRIPT_NAME"
    echo "  $SCRIPT_NAME 3457426542"
    echo "  $SCRIPT_NAME https://github.com/org/repo/pull/124#pullrequestreview-3457426542"
    exit 0
fi

# ===== Detect repository =====
REPO_FULL=$(gh repo view --json nameWithOwner --jq '.nameWithOwner' 2>/dev/null || true)
if [[ -z "$REPO_FULL" ]]; then
    echo "❌ Could not detect GitHub repository. Are you in a repo?"
    exit 1
fi

# ===== Get current user =====
CURRENT_USER=$(gh api user --jq '.login')

# ===== Determine PR number =====
CURRENT_BRANCH=$(git branch --show-current)
if [[ -z "$CURRENT_BRANCH" ]]; then
    echo "❌ Could not determine current branch"
    exit 1
fi

PR_NUMBER=$(gh pr view --json number --jq '.number' 2>/dev/null ||
    gh pr list --head "$CURRENT_BRANCH" --state open --json number --jq '.[0].number' 2>/dev/null || true)

if [[ -z "$PR_NUMBER" && -z "$INPUT" ]]; then
    echo "❌ Could not find an open PR for branch '$CURRENT_BRANCH'."
    exit 1
fi

# ===== Determine review ID (if provided) =====
# REVIEW_ID=""
# if [[ -n "$INPUT" ]]; then
#     if [[ "$INPUT" =~ pullrequestreview-([0-9]+) ]]; then
#         REVIEW_ID="${BASH_REMATCH[1]}"
#     elif [[ "$INPUT" =~ ^[0-9]+$ ]]; then
#         REVIEW_ID="$INPUT"
#     else
#         echo "❌ Invalid argument. Must be a review ID or GitHub review URL."
#         exit 1
#     fi
# fi
REVIEW_ID=""
if [[ -n "$INPUT" ]]; then
    # Try numeric input first
    if [[ "$INPUT" =~ ^[0-9]+$ ]]; then
        REVIEW_ID="$INPUT"
    # Try URL with fragment
    elif [[ "$INPUT" =~ pullrequestreview-([0-9]+) ]]; then
        REVIEW_ID="${BASH_REMATCH[1]}"
    else
        echo "❌ Invalid argument. Must be a numeric review ID or GitHub review URL."
        exit 1
    fi
fi

# ===== Fetch and filter comments =====
echo "Fetching review comments for PR #$PR_NUMBER..."

RESULT=$(gh api "/repos/$REPO_FULL/pulls/$PR_NUMBER/comments" --paginate | jq -r --arg review_id "$REVIEW_ID" '
  . as $all |
  [ $all[] | select(.in_reply_to_id == null) ] |
  .[] as $root |
  # Filter by review_id if provided, safely
  (if $review_id != "" then select((.pull_request_review_id?|tostring) == $review_id) else . end) |
  # Keep only comments with no replies
  ( [ $all[] | select(.in_reply_to_id == $root.id) ] | select(length == 0) ) |
  "Comment ID: \($root.id) | Author: \($root.user.login) | Path: \($root.path) | Line: \($root.line // "-")\n\($root.body)\n---\n"
')

COMMENT_COUNT=$(echo "$RESULT" | grep -c "^Comment ID:" || echo 0)

if [[ "$COMMENT_COUNT" -eq 0 ]]; then
    echo "✅ No unattended review comments found."
else
    echo "Total unattended review comments found: $COMMENT_COUNT"
    echo "$RESULT"
fi
