# actions-client-tools


## Install binary action

The internal `install-binary` composite action is tailored to GitHub Releases
assets: it downloads a `.tar.gz` archive, optionally verifies its SHA256, and
installs the named binary from the archive into `/usr/local/bin`.

## Poutine

The Poutine composite action installs the pinned Poutine release, verifies its
checksum when supplied, and scans the checked-out repository. Check out the
caller repository before invoking the action.

```yaml
steps:
  - uses: actions/checkout@v7
    with:
      persist-credentials: false

  - uses: RedHatInsights/actions-client-tools/.github/actions/poutine@<ref>
    with:
      poutine-version: "1.1.6"
      poutine-sha256: "abde716599a65608b023a69ed9316e5f083a7bca48612151c2720835883757ea"
      args: --skip github_action_from_unverified_creator_used --fail-on-violation
```

`poutine-version` and `poutine-sha256` default to the values shown above. Keep
them paired when overriding the release. Pass an empty `poutine-sha256` to skip
verification; the installer emits a warning. `args` accepts whitespace-separated
arguments for `poutine analyze_local` and defaults to `--fail-on-violation`.
The action appends `.` to scan the checked-out repository.

## zizmor

The zizmor composite action installs the pinned release, verifies its checksum
when supplied, and scans the checked-out repository. Check out the caller
repository before invoking the action.

```yaml
steps:
  - uses: actions/checkout@v7
    with:
      persist-credentials: false

  - uses: RedHatInsights/actions-client-tools/.github/actions/zizmor@<ref>
    with:
      zizmor-version: "1.31.1"
      zizmor-sha256: "d185f726bdaf92df78273217dfdd24ebcd6b0ef48cf3ce776ff5762b6e138c99"
      args: --offline --strict-collection --quiet --min-severity=informational --format=github
```

`zizmor-version` and `zizmor-sha256` default to the values shown above. Keep
them paired when overriding the release. Pass an empty `zizmor-sha256` to skip
verification; the installer emits a warning. `args` accepts whitespace-separated
arguments for zizmor and defaults to the options shown above. The action appends
`.` to scan the checked-out repository.

## Gitleaks

The Gitleaks composite action installs the pinned release, verifies its
checksum when supplied, and scans the checked-out repository. Check out the
caller repository before invoking the action.

```yaml
steps:
  - uses: actions/checkout@v7
    with:
      fetch-depth: 0
      persist-credentials: false

  - uses: RedHatInsights/actions-client-tools/.github/actions/gitleaks@<ref>
    with:
      gitleaks-version: "8.30.1"
      gitleaks-sha256: "551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb"
      args: detect --redact --verbose
      # Optional: scan only a pull request's commits after the target branch's merge base.
      log-opts: --no-merges ${{ github.event.pull_request.base.sha }}..${{ github.event.pull_request.head.sha }}
```

`gitleaks-version` and `gitleaks-sha256` default to the values shown above. Keep
them paired when overriding the release. Pass an empty `gitleaks-sha256` to skip
verification; the installer emits a warning. `args` accepts whitespace-separated
arguments and defaults to `detect --redact --verbose`; the action appends
`--source .` to scan the checked-out repository. `log-opts` is optional and is
passed as one argument, preserving spaces in the revision range.
