ARG FROM=registry.fedoraproject.org/fedora:latest

# ============================================================================
# Builder
# ============================================================================
FROM registry.access.redhat.com/hi/go:latest AS golang

ENV GOBIN=/usr/local/bin
RUN    go install github.com/boostsecurityio/poutine@latest \
    && go install github.com/golangci/golangci-lint/v2/cmd/golangci-lint@latest \
    && go install golang.org/x/vuln/cmd/govulncheck@latest \
    && go install github.com/betterleaks/betterleaks/v2@latest \
    && go install github.com/aevea/commitsar@latest \
    && go install go.uber.org/nilaway/cmd/nilaway@latest \
    && rm -rf /root/.cache/go /root/go/pkg

# ============================================================================
# Builder
# ============================================================================
FROM ${FROM} AS curl

RUN curl -fsSL https://install.atomdrift.org/scan.sh | sh -s -- --dir /usr/local/bin --method binary

# ============================================================================
# Final image
# ============================================================================
FROM ${FROM}

# ----------------------------------------------------------------------------
# Base system
# ----------------------------------------------------------------------------
RUN dnf install -y \
    git make rpm-build \
    findutils tar gzip shellcheck \
    golang go-vendor-tools go-rpm-macros \
    python3 uv \
  && dnf clean all

# ----------------------------------------------------------------------------
# Tools
# ----------------------------------------------------------------------------
# Supply chain security
COPY --from=golang /usr/local/bin/poutine /usr/local/bin/poutine
COPY --from=curl /usr/local/bin/atomscan /usr/local/bin/atomscan
# Golang
COPY --from=golang /usr/local/bin/nilaway /usr/local/bin/nilaway
COPY --from=golang /usr/local/bin/golangci-lint /usr/local/bin/golangci-lint
COPY --from=golang /usr/local/bin/govulncheck /usr/local/bin/govulncheck
# Git
COPY --from=golang /usr/local/bin/commitsar /usr/local/bin/commitsar
COPY --from=golang /usr/local/bin/betterleaks /usr/local/bin/betterleaks
# GitHub Actions
RUN uv tool install --no-build zizmor

# ----------------------------------------------------------------------------
# Runner configuration
# ----------------------------------------------------------------------------
# Actions check out the repository into /__w; avoid git "dubious ownership"
# failures for any directory mounted into the container.
RUN git config --system --add safe.directory '*'
