# actions-client-tools

Container image with Client Tools' team CI workflows tools baked in.

## Usage

```yaml
jobs:
  rpmbuild:
    name: "rpmbuild"
    runs-on: ubuntu-latest
    container:
      image: "ghcr.io/redhatinsights/actions-client-tools:latest"

    steps:
      - name: "Checkout repository"
        uses: actions/checkout@<pinned>
        with:
          persist-credentials: false

      - name: "Install required packages"
        run: |
          dnf --setopt install_weak_deps=False builddep -y rhc.spec

      - name: "Build RPM artifacts"
        run: |
          make rpm
```

Lint and security jobs use the same container and invoke the tools as plain CLIs, e.g.:

```yaml
- run: golangci-lint run --verbose
- run: shellcheck ./data/completion/rhc.bash
- run: betterleaks detect --source . --redact --verbose --log-opts "..."
- run: poutine analyze_local --skip github_action_from_unverified_creator_used --fail-on-violation .
- run: zizmor --offline --strict-collection --quiet --min-severity=informational --format=github .
```
