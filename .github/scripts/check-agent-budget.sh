#!/usr/bin/env bash
set -euo pipefail

limit="${AGENT_RUN_LIMIT:-3}"
pr="${PR_NUMBER:?PR_NUMBER is required}"
title="${RUN_TITLE:?RUN_TITLE is required}"

set_output() {
  if [ -n "${GITHUB_OUTPUT:-}" ]; then
    echo "$1" >> "$GITHUB_OUTPUT"
  fi
}

if ! used=$(gh api --paginate \
  "repos/${GITHUB_REPOSITORY}/actions/workflows/opencode.yml/runs?per_page=100" \
  --jq ".workflow_runs[] | select(.display_title == \"${title}\" and .conclusion != \"skipped\") | \"\\(.id) \\(if .id == ${GITHUB_RUN_ID} then (.run_attempt - 1) else .run_attempt end)\"" \
  | awk '!seen[$1]++ { total += $2 } END { print total + 0 }'); then
  set_output "reason=infra"
  exit 1
fi

echo "Agent runs used on PR #${pr}: ${used}/${limit}"

if [ "$used" -lt "$limit" ]; then
  exit 0
fi

set_output "reason=limit_exhausted"

head_sha=$(gh api "repos/${GITHUB_REPOSITORY}/pulls/${pr}" --jq .head.sha 2>/dev/null \
  || gh pr view "$pr" --repo "$GITHUB_REPOSITORY" --json headRefOid --jq .headRefOid 2>/dev/null \
  || true)
run_url="${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}/actions/runs/${GITHUB_RUN_ID}"

if [ -n "$head_sha" ] && gh pr comment "$pr" --repo "$GITHUB_REPOSITORY" --body "limit_exhausted: исчерпан лимит ${limit} запусков агента на этот PR. Причина: limit_exhausted. SHA: ${head_sha}. Ссылка на лог: ${run_url}. Нужен человек: автоматический цикл остановлен."; then
  set_output "published=true"
else
  set_output "published=false"
fi
exit 1
