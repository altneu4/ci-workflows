# ci-workflows

Shared GitHub Actions workflows for the altneu4 repos. Each repo keeps a small
`.github/workflows/ci.yml` that calls these, so a fix here reaches every repo.
The same rules as homelab-iac: lint looks at the files a change touches, the weekly
run looks at every file and only reports, and a `ci-ok` job is the one required check.

## Workflows

| Workflow | Checks |
| --- | --- |
| `basics.yml` | gitleaks (secret scan), pre-commit file hygiene, Renovate config |
| `python.yml` | ruff, pytest (when tests exist), pip-audit of the project's dependencies |
| `docker.yml` | every Dockerfile: hadolint, build, Trivy (blocks only when the change touched that image) |
| `k8s.yml` | yamllint, kubeconform (schemas for the cluster version, CRDs from the datree catalog), kube-linter |
| `node.yml` | lockfile install, then the `lint`/`typecheck`/`test`/`build` scripts that exist, production audit |
| `powershell.yml` | every script parses, PSScriptAnalyzer |

Self-contained: the workflows fetch nothing from this repo at run time, so it can stay
private (Settings, Actions, Access: "Accessible from repositories owned by altneu4").
Defaults used when a repo has none of its own (pre-commit, yamllint, kube-linter configs)
are written by the workflow steps. Tool pins are the `# renovate: docker` and
`# renovate: pypi <package>` lines in the workflows; Renovate updates them.

## Use in a repo

Copy the matching file from `templates/` to `.github/workflows/ci.yml`, adjust the
`branches:` line if the default branch is not `main`, and require the `ci-ok` check on
the default branch (repo Settings, Rules).

Inputs worth knowing:

- `python.yml`: `working-directory`, `python-version`, `ruff-format: true` once the
  repo has been formatted, `tests: false` to skip pytest.
- `node.yml`: `working-directory`, `node-version`, `scripts`, `audit-level`.
- `k8s.yml`: `kubernetes-version`, `kube-linter-blocking: true` once its report is clean.

## Releasing a change

Repos call `@v1`. After a change is merged to `main` and its own CI is green:

```sh
git fetch origin
git tag -f v1 origin/main
git push -f origin v1
```

Every repo's next run uses it. For a breaking change, tag `v2` and move repos over one
at a time.

## One-time setup

- Settings, Actions, General, Access: "Accessible from repositories owned by altneu4".
- Add the repo to the Renovate GitHub App installation, so its pins stay current.
