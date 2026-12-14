#!/usr/bin/env bash
set -euo pipefail

number="${ISSUE_NUMBER:?ISSUE_NUMBER is required}"
run_url="${RUN_URL:?RUN_URL is required}"
budget_outcome="${BUDGET_OUTCOME:-}"
budget_reason="${BUDGET_REASON:-}"
budget_published="${BUDGET_PUBLISHED:-}"
checkout_outcome="${CHECKOUT_OUTCOME:-}"
agent_outcome="${AGENT_OUTCOME:-}"
is_pr="${IS_PR:-false}"
timeout_minutes="${AGENT_TIMEOUT_MINUTES:-50}"
limit="${AGENT_RUN_LIMIT:-3}"

if [ "$budget_reason" = "limit_exhausted" ] && [ "$budget_published" = "true" ]; then
  echo "limit_exhausted already published by check-agent-budget.sh"
  exit 0
fi

if [ "$budget_reason" = "limit_exhausted" ]; then
  reason="limit_exhausted"
elif [ "$budget_outcome" = "failure" ] || [ "$budget_reason" = "infra" ]; then
  reason="infra"
elif [ -n "$checkout_outcome" ] && [ "$checkout_outcome" != "success" ]; then
  reason="infra"
elif [ "$agent_outcome" = "failure" ]; then
  started="${AGENT_STARTED_AT:-}"
  if [ -z "$started" ]; then
    reason="infra"
  else
    elapsed=$(( $(date +%s) - started ))
    if [ "$elapsed" -ge $(( timeout_minutes * 60 )) ]; then
      reason="timeout"
    else
      reason="agent_failed"
    fi
  fi
else
  reason="infra"
fi

sha="${EVENT_SHA:-${GITHUB_SHA:-unknown}}"
if [ "$is_pr" = "true" ]; then
  sha="${PR_HEAD_SHA:-}"
  if [ -z "$sha" ] && [ -n "${GITHUB_REPOSITORY:-}" ]; then
    sha=$(gh api "repos/${GITHUB_REPOSITORY}/pulls/${number}" --jq .head.sha 2>/dev/null || true)
  fi
  if [ -z "$sha" ] && [ -n "${GITHUB_REPOSITORY:-}" ]; then
    sha=$(gh pr view "$number" --repo "$GITHUB_REPOSITORY" --json headRefOid --jq .headRefOid 2>/dev/null || true)
  fi
  [ -n "$sha" ] || sha="${EVENT_SHA:-${GITHUB_SHA:-unknown}}"
fi

case "$reason" in
  limit_exhausted)
    body="limit_exhausted: исчерпан лимит ${limit} запусков агента на этот PR. Причина: limit_exhausted. SHA: ${sha}. Ссылка на лог: ${run_url}. Нужен человек: автоматический цикл остановлен."
    ;;
  timeout)
    body="Агент остановлен. Причина: timeout — агент не уложился в ${timeout_minutes} мин, шаг Run OpenCode остановлен по таймауту. SHA: ${sha}. Ссылка на лог: ${run_url}. Автоматический цикл остановлен, нужен человек."
    ;;
  infra)
    body="Агент остановлен. Причина: infra — сбой инфраструктуры до запуска агента или при подготовке запуска. SHA: ${sha}. Ссылка на лог: ${run_url}. Автоматический цикл остановлен, нужен человек."
    ;;
  agent_failed)
    body="Агент остановлен. Причина: agent_failed — шаг Run OpenCode завершился с ошибкой без таймаута. SHA: ${sha}. Ссылка на лог: ${run_url}. Автоматический цикл остановлен, нужен человек."
    ;;
esac

if [ "$is_pr" = "true" ]; then
  gh pr comment "$number" --repo "${GITHUB_REPOSITORY:?GITHUB_REPOSITORY is required}" --body "$body"
else
  gh issue comment "$number" --repo "${GITHUB_REPOSITORY:?GITHUB_REPOSITORY is required}" --body "$body"
fi
