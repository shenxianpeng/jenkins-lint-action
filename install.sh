#!/usr/bin/env bash
# Downloads the jenkins-lint binary of a release and verifies it.
set -euo pipefail

repo=jenkinsci/jenkins-lint

case "${RUNNER_OS}/${RUNNER_ARCH}" in
  Linux/X64) target=x86_64-unknown-linux-musl ;;
  Linux/ARM64) target=aarch64-unknown-linux-musl ;;
  Linux/X86) target=i686-unknown-linux-musl ;;
  Linux/ARM) target=armv7-unknown-linux-musleabihf ;;
  macOS/X64) target=x86_64-apple-darwin ;;
  macOS/ARM64) target=aarch64-apple-darwin ;;
  Windows/X64 | Windows/ARM64) target=x86_64-pc-windows-msvc ;;
  Windows/X86) target=i686-pc-windows-msvc ;;
  *)
    echo "::error::no jenkins-lint binary for ${RUNNER_OS}/${RUNNER_ARCH}"
    exit 1
    ;;
esac

if [[ "${target}" == *windows* ]]; then
  file="jenkins-lint-${target}.zip"
else
  file="jenkins-lint-${target}.tar.gz"
fi

if [[ "${JL_VERSION}" == latest ]]; then
  url="https://github.com/${repo}/releases/latest/download"
else
  url="https://github.com/${repo}/releases/download/v${JL_VERSION#v}"
fi

dir="${RUNNER_TEMP}/jenkins-lint"
mkdir -p "${dir}"
cd "${dir}"

curl -fsSL --retry 3 -o "${file}" "${url}/${file}"
curl -fsSL --retry 3 -o "${file}.sha256" "${url}/${file}.sha256"

expected=$(cut -d ' ' -f 1 "${file}.sha256")
actual=$(sha256sum "${file}" 2>/dev/null || shasum -a 256 "${file}")
if [[ "${actual%% *}" != "${expected}" ]]; then
  echo "::error::checksum mismatch for ${file}"
  exit 1
fi

if command -v gh >/dev/null; then
  gh attestation verify "${file}" --repo "${repo}"
else
  echo "::warning::gh is not installed, so the attestation of ${file} is not verified"
fi

if [[ "${file}" == *.zip ]]; then
  powershell -NoProfile -Command "Expand-Archive -Force -Path '${file}' -DestinationPath ."
else
  tar -xzf "${file}" jenkins-lint
fi

echo "${dir}" >> "${GITHUB_PATH}"
"${dir}/jenkins-lint" --version
