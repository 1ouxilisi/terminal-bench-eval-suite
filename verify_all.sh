#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATUS=0

for task in tinyinfer torch; do
  echo
  echo "============================================================"
  echo "verify: $task"
  echo "============================================================"
  if ! "$ROOT/tasks/$task/verify.sh"; then
    echo "FAILED: $task"
    STATUS=1
  else
    echo "PASSED: $task"
  fi
done

echo
if [ "$STATUS" -eq 0 ]; then
  echo "ALL TASKS PASSED"
else
  echo "SOME TASKS FAILED"
fi
exit "$STATUS"
