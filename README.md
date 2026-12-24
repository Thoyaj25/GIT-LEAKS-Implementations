# Gitleaks implementation guide

> Practical DevSecOps lab: detect accidentally staged secrets before committing code. This repository is a generic demonstration, not a production credential inventory.

## What the lab covers

- Gitleaks v8.30.1 secret scanning, with upstream default rules and an explicit synthetic-only rule.
- A clean staged change that passes and a disposable synthetic leak that returns a dedicated failure code.
- Read-only pull-request CI on a standard Linux GitHub-hosted runner. No deployments, external credentials, or repository secrets are used.

A successful scan means the configured rules did not find a match in the scanned scope. It does not prove that a repository or its entire history is free of credentials.

## 1. Install Gitleaks

Download the appropriate binary from the [official v8.30.1 release](https://github.com/gitleaks/gitleaks/releases/tag/v8.30.1) and verify it using the release checksums before adding it to PATH. The CI workflow pins the Linux x64 archive and verifies its SHA-256 digest before extraction.

Verify your installation:

```bash
gitleaks version
git --version
python3 --version
```

## 2. Reproduce the safe lab

From this repository's root, run:

```bash
bash scripts/test-staged-scan.sh
```

Expected: both the clean staged-change test and the synthetic leak-detection test report PASS. The script creates a separate temporary Git repository, generates a non-credential marker, and cleans up temporary files. It never alters your staged work or commits to this repository.

## 3. Optional local pre-commit check

In a repository you control, first review any existing hook; do not overwrite existing hook or framework configuration. If appropriate, integrate this command in that hook (preserving its existing checks):

```bash
gitleaks git --staged --redact=100 --no-banner --exit-code 23 .
```

Only commit if the command succeeds. Exit code 23 means a finding was detected; other non-zero statuses also stop the commit and require troubleshooting. Hooks can be bypassed, so enforce independent scanning in CI.

## 4. Use the right scan scope

```bash
# staged diff only (before commit)
gitleaks git --staged --redact=100 --exit-code 23 .

# files in the current checkout (directory scan)
gitleaks dir --redact=100 --exit-code 23 .

# historical review: run locally in an authorized, private workspace
gitleaks git --redact=100 --exit-code 23 --log-opts="--all" .
```

The historical command covers reachable Git references, not backups or deleted objects. Do not publish raw findings or credential-containing reports. Before enabling a historical scanner on a shared/public runner, review logging, access, the project's history, and incident-response requirements. This repository's CI intentionally scans an archived current tree and a synthetic fixture, not historical commits.

## 5. Handle a finding responsibly

1. Stop the commit/merge and avoid sharing the value in issues or logs.
2. If the value could be real, revoke/rotate it with its owner and investigate where it was exposed. Removing it from the latest commit does not invalidate it.
3. Remove the value from tracked files, store credentials in an approved secrets manager, and re-run the scan. Review history separately when authorized.
4. Use a narrowly scoped documented allowlist only after verifying a false positive; do not suppress broad rule groups.

See the [upstream Gitleaks documentation](https://github.com/gitleaks/gitleaks/tree/v8.30.1), including its configuration and scan-scope reference.
