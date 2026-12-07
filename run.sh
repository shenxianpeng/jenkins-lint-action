#!/usr/bin/env bash
# Runs jenkins-lint and records whether it found anything.
set -euo pipefail

if [[ "${JL_ADVANCED_SECURITY}" == true && "${JL_ANNOTATIONS}" == true ]]; then
  echo "::error::annotations needs advanced-security: false"
  exit 1
fi

read -r -a paths <<< "${JL_INPUTS}"
# Pass only what was set, so that .jenkins-lint.yml applies otherwise.
args=()
if [[ -n "${JL_PERSONA}" ]]; then
  args+=(--persona "${JL_PERSONA}")
fi
if [[ -n "${JL_IGNORE}" ]]; then
  args+=(--ignore "${JL_IGNORE}")
fi

if [[ "${JL_ADVANCED_SECURITY}" == true ]]; then
  sarif="${RUNNER_TEMP}/jenkins-lint.sarif"
  jenkins-lint ${args[@]+"${args[@]}"} --output-format sarif "${paths[@]}" > "${sarif}"
  echo "sarif-file=${sarif}" >> "${GITHUB_OUTPUT}"
fi

# sarif always exits with 0, so this run gives the exit code and the log.
if [[ "${JL_ANNOTATIONS}" == true ]]; then
  format=github
else
  format=full
fi
status=0
jenkins-lint ${args[@]+"${args[@]}"} --output-format "${format}" "${paths[@]}" || status=$?

if [[ "${status}" -eq 1 ]]; then
  echo "failed=true" >> "${GITHUB_OUTPUT}"
elif [[ "${status}" -ne 0 ]]; then
  exit "${status}"
fi
