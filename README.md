# jenkins-lint-action

Run [jenkins-lint](https://github.com/jenkinsci/jenkins-lint) in GitHub Actions: Groovy syntax, Declarative Pipeline structure and security checks for Jenkinsfiles and shared libraries, with the results in code scanning. No Python needed: the action downloads the release binary, checks its SHA-256 and its build provenance attestation.

## Usage

```yaml
name: jenkins-lint

on:
  push:
    branches: [main]
  pull_request:

permissions: {}

jobs:
  jenkins-lint:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      security-events: write  # upload to code scanning
    steps:
      - uses: actions/checkout@v7
        with:
          persist-credentials: false
      - uses: shenxianpeng/jenkins-lint-action@v1
```

Findings show up in the Security tab and on the lines of a pull request. Code scanning on a private repository needs GitHub Advanced Security; without it, use annotations:

```yaml
      - uses: shenxianpeng/jenkins-lint-action@v1
        with:
          advanced-security: false
          annotations: true
```

## Inputs

| Input | Default | Description |
|---|---|---|
| `inputs` | `.` | Files and directories to check, separated by whitespace. |
| `version` | `latest` | The jenkins-lint version, such as `2.4.0`. |
| `persona` | | `regular`, `pedantic` or `auditor`. Overrides `persona` in `.jenkins-lint.yml`, which is `regular` when unset. |
| `ignore` | | Rules to turn off, separated by commas, such as `unpinned-library`. Added to the rules ignored in `.jenkins-lint.yml`. |
| `advanced-security` | `true` | Upload the results as SARIF to code scanning. |
| `annotations` | `false` | Show the results as annotations instead. Needs `advanced-security: false`. |
| `fail-on-findings` | `true` | Fail the job when there are errors or findings. |
| `token` | `github.token` | Token for the download and the attestation check. |

jenkins-lint reads the nearest [`.jenkins-lint.yml`](https://jenkinsci.github.io/jenkins-lint/configuration/) of each file, as it does locally, so the settings there apply in the action too. Inputs that are set win over the file.

The `sarif-file` output is the path of the SARIF report.

Pin a version, `version: 2.4.0`, to keep new rules from failing a build. Runs on Linux (x86_64, aarch64, i686, armv7), macOS and Windows runners.

## License

MIT
