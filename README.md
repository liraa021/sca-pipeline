# sca-pipeline

[![GitHub Actions](https://github.com/liraa021/sca-pipeline/actions/workflows/sca.yml/badge.svg)](https://github.com/liraa021/sca-pipeline/actions)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![OPA](https://img.shields.io/badge/Policy-OPA-purple)](https://www.openpolicyagent.org/)
[![Syft](https://img.shields.io/badge/SBOM-Syft-orange)](https://github.com/anchore/syft)
[![Grype](https://img.shields.io/badge/Scanner-Grype-red)](https://github.com/anchore/grype)
[![Cosign](https://img.shields.io/badge/Signing-Cosign-blue)](https://github.com/sigstore/cosign)

**Software Composition Analysis (SCA) pipeline template for GitHub Actions.**

Production-ready supply chain security: SBOM generation → Vulnerability scanning → Policy enforcement → Attestation → PR comments.

## ✨ Features

| Stage | Tool | Purpose | Output |
|---|---|---|---|
| **SBOM** | Syft | Generate Software Bill of Materials | SPDX, CycloneDX, JSON |
| **Scan** | Grype | Vulnerability scanning | SARIF, JSON, Table |
| **Policy** | OPA | Policy-as-Code enforcement | Pass/Fail, violations |
| **Attest** | Cosign | Sign SBOMs & scan results | Keyless (GitHub OIDC) |
| **Report** | PR Comments | Annotated PR with findings | Inline annotations, summary |

## 🚀 Quick Start

### 1. Use in Your Repository

Create `.github/workflows/sca.yml`:

```yaml
name: Software Composition Analysis

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]
  schedule:
    - cron: '0 2 * * 1'  # Weekly Monday 2AM

jobs:
  sca:
    uses: liraa021/sca-pipeline/.github/workflows/sca.yml@main
    secrets: inherit
    with:
      severity-threshold: critical
      fail-on-critical: true
      fail-on-high: false
      policy-bundle: policies/
      sarif-upload: true
      comment-on-pr: true
```

### 2. Configure Policy (Optional)

Customize `policies/` for your requirements:

```rego
# policies/custom.rego
package sca.policy

# Block critical CVEs in production images
deny[msg] {
  input.vulnerability.severity == "Critical"
  input.vulnerability.fixed_version == ""
  msg := sprintf("Critical CVE %s has no fix available", [input.vulnerability.id])
}

# Warn on high CVEs older than 90 days
warn[msg] {
  input.vulnerability.severity == "High"
  input.vulnerability.published < time.now_ns() - 90*24*60*60*1e9
  msg := sprintf("High CVE %s older than 90 days", [input.vulnerability.id])
}

# Block non-permissive licenses
deny[msg] {
  input.license.type == "non-permissive"
  msg := sprintf("Non-permissive license: %s", [input.license.name])
}
```

## 📋 Pipeline Stages

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   Source    │───▶│   Syft      │───▶│   Grype     │───▶│    OPA      │
│   Code      │    │   SBOM      │    │   Scan      │    │   Policy    │
└─────────────┘    └─────────────┘    └─────────────┘    └─────────────┘
       │                                    │                    │
       ▼                                    ▼                    ▼
┌─────────────┐                        ┌─────────────┐    ┌─────────────┐
│   Git       │                        │   SARIF     │    │   PR        │
│   Checkout  │                        │   Upload    │    │   Comment   │
└─────────────┘                        └─────────────┘    └─────────────┘
                                              │
                                              ▼
                                       ┌─────────────┐
                                       │  Cosign     │
                                       │  Sign/Attest│
                                       └─────────────┘
```

## 🔧 Configuration Inputs

| Input | Required | Default | Description |
|---|---|---|---|
| `severity-threshold` | No | `critical` | Minimum severity to fail: `critical`, `high`, `medium`, `low` |
| `fail-on-critical` | No | `true` | Fail build on critical vulnerabilities |
| `fail-on-high` | No | `false` | Fail build on high vulnerabilities |
| `policy-bundle` | No | `policies/` | Path to OPA policy bundle |
| `sarif-upload` | No | `true` | Upload SARIF to GitHub Security tab |
| `comment-on-pr` | No | `true` | Post annotated comment on PR |
| `sbom-formats` | No | `spdx-json,cyclonedx-json` | SBOM output formats |
| `grype-db` | No | `auto` | Grype vulnerability DB source |

## 📦 Supported Languages/Ecosystems

| Language | Package Manager | Lockfile |
|---|---|---|
| Go | Go Modules | `go.mod` / `go.sum` |
| JavaScript/TypeScript | npm, yarn, pnpm | `package-lock.json`, `yarn.lock`, `pnpm-lock.yaml` |
| Python | pip, poetry, pipenv | `requirements.txt`, `poetry.lock`, `Pipfile.lock` |
| Java | Maven, Gradle | `pom.xml`, `build.gradle`, `gradle.lockfile` |
| Rust | Cargo | `Cargo.lock` |
| .NET | NuGet | `packages.lock.json` |
| PHP | Composer | `composer.lock` |
| Ruby | Bundler | `Gemfile.lock` |
| Docker | — | `Dockerfile`, `docker-compose.yml` |

## 🛡️ Default Policies (in `policies/`)

| Policy | Severity | Description |
|---|---|---|
| `critical.rego` | Critical | Block unfixed critical CVEs |
| `high.rego` | High | Warn on high CVEs > 90 days |
| `medium.rego` | Medium | Info on medium CVEs |
| `license.rego` | License | Flag non-permissive licenses (GPL, AGPL) |
| `malware.rego` | Malware | Detect known malicious packages |
| `maintenance.rego` | Maintenance | Flag unmaintained packages (>2 years) |

## 📊 Output Artifacts

| Artifact | Format | Retention |
|---|---|---|
| SBOM | SPDX JSON, CycloneDX JSON | 90 days |
| Vulnerability Report | SARIF, JSON, Table | 90 days |
| Policy Report | JSON, Markdown | 90 days |
| Cosign Signatures | `.sig`, `.pem` | Permanent |

## 🔐 Secrets Required

| Secret | Required For |
|---|---|
| `GITHUB_TOKEN` | Auto-provided (SARIF upload, PR comments) |
| `COSIGN_PRIVATE_KEY` | Optional (keyless via OIDC by default) |
| `COSIGN_PASSWORD` | Optional (if using encrypted key) |

## 🏷️ GitHub Topics

`sca`, `software-composition-analysis`, `syft`, `grype`, `opa`, `github-actions`, `supply-chain-security`, `devsecops`, `ci-cd`, `security`, `containers`, `vulnerability-scanning`

## 📄 License

MIT License - see [LICENSE](LICENSE) for details.

## 👤 Author

**Rodrigo Lira** — Cloud Engineer | Platform Engineer | SRE
- LinkedIn: [linkedin.com/in/liraa021](https://linkedin.com/in/liraa021)
- Email: rodrigolira94@gmail.com
- GitHub: [@liraa021](https://github.com/liraa021)

## 🙏 Acknowledgments

- [Syft](https://github.com/anchore/syft) — SBOM generation
- [Grype](https://github.com/anchore/grype) — Vulnerability scanner
- [OPA](https://www.openpolicyagent.org/) — Policy engine
- [Cosign](https://github.com/sigstore/cosign) — Container signing
- [GitHub Security](https://github.com/features/security) — SARIF integration