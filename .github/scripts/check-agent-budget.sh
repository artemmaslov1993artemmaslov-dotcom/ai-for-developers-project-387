#!/usr/bin/env bash
set -euo pipefail

limit="${AGENT_RUN_LIMIT:-3}"
pr="${PR_NUMBER:?PR_NUMBER is required}"
title="${RUN_TITLE:?RUN_TITLE is required}"

used=$(gh api "repos/${GITHUB_REPOSITORY}/actions/workflows/opencode.yml/runs?per_page=100" \
  --jq "[.workflow_runs[] | select(.display_title == \"${title}\" and .id != ${GITHUB_RUN_ID} and .conclusion != \"skipped\") | .run_attempt] | add // 0")

echo "Agent runs used on PR #${pr}: ${used}/${limit}"

if [ "$used" -lt "$limit" ]; then
  exit 0
fi

head_sha=$(gh pr view "$pr" --json headRefOid --jq .headRefOid)
run_url="${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}/actions/runs/${GITHUB_RUN_ID}"

gh pr comment "$pr" --body "limit_exhausted: исчерпан лимит ${limit} запусков агента на этот PR. SHA: ${head_sha}. Ссылка на лог: ${run_url}. Нужен человек: автоматический цикл остановлен."
exit 1
