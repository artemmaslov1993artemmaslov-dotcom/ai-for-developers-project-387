#!/usr/bin/env bash
set -euo pipefail

number="${ISSUE_NUMBER:?ISSUE_NUMBER is required}"
run_url="${RUN_URL:?RUN_URL is required}"
budget_outcome="${BUDGET_OUTCOME:-}"
budget_reason="${BUDGET_REASON:-}"
checkout_outcome="${CHECKOUT_OUTCOME:-}"
agent_outcome="${AGENT_OUTCOME:-}"
is_pr="${IS_PR:-false}"
timeout_minutes="${AGENT_TIMEOUT_MINUTES:-50}"

if [ "$budget_reason" = "limit_exhausted" ]; then
  echo "limit_exhausted already published by check-agent-budget.sh"
  exit 0
fi

if [ "$budget_outcome" = "failure" ] || [ "$budget_reason" = "infra" ]; then
  reason="infra"
elif [ -n "$checkout_outcome" ] && [ "$checkout_outcome" != "success" ]; then
  reason="infra"
elif [ "$agent_outcome" = "failure" ]; then
  started="${AGENT_STARTED_AT:-}"
  if [ -z "$started" ]; then
    reason="infra"
  else
    elapsed=$(( $(date +%s) - started ))
    if [ "$elapsed" -ge $(( timeout_minutes * 60 - 60 )) ]; then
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
  if pr_sha=$(gh pr view "$number" --json headRefOid --jq .headRefOid 2>/dev/null); then
    sha="$pr_sha"
  fi
fi

case "$reason" in
  timeout)
    explanation="агент не уложился в ${timeout_minutes} мин, шаг Run OpenCode остановлен по таймауту"
    ;;
  infra)
    explanation="сбой инфраструктуры до запуска агента или при подготовке запуска"
    ;;
  agent_failed)
    explanation="шаг Run OpenCode завершился с ошибкой без таймаута"
    ;;
esac

body="Агент остановлен. Причина: ${reason} — ${explanation}. SHA: ${sha}. Ссылка на лог: ${run_url}. Автоматический цикл остановлен, нужен человек."

if [ "$is_pr" = "true" ]; then
  gh pr comment "$number" --body "$body"
else
  gh issue comment "$number" --body "$body"
fi
