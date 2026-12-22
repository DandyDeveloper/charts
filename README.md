[![Artifact Hub](https://img.shields.io/endpoint?url=https://artifacthub.io/badge/repository/dandydev-charts)](https://artifacthub.io/packages/search?repo=dandydev-charts)

# DandyDev Helm Charts

A Helm chart repository for a small set of community-maintained charts. Several were originally migrated from [`helm/stable`](https://github.com/helm/charts), which has since been deprecated and archived; this repository is now their maintained home.

## Charts

| Chart | Description |
| ----- | ----------- |
| [`redis-ha`](charts/redis-ha) | Highly available Redis (or Valkey) with a master/replica topology and Sentinel sidecars for failover. Optional HAProxy, Prometheus exporter, and per-pod availability-zone placement. |
| [`grafana-agent`](charts/grafana-agent) | Grafana Agent DaemonSet for scraping Prometheus metrics and remote-writing them, with an optional Consul-backed scraping service mode. |

Each chart's README documents its prerequisites, upgrade notes, and every configurable value.

## Usage

### Helm repository

```bash
helm repo add dandydev https://dandydeveloper.github.io/charts
helm repo update
helm search repo dandydev
helm install my-redis dandydev/redis-ha
```

### OCI registry

Charts are also published to GitHub Container Registry:

```bash
helm install my-redis oci://ghcr.io/dandydeveloper/charts/redis-ha --version <version>
```

Chart versions are listed on the [releases page](https://github.com/DandyDeveloper/charts/releases) and on [Artifact Hub](https://artifacthub.io/packages/search?repo=dandydev-charts).

## Repository layout

```
charts/            One directory per chart (Chart.yaml, values.yaml, templates/, README.md)
.ci/               chart-testing config, kind cluster config, and extra test scripts
.github/workflows/ Test and publish pipelines
MAINTAINERS.md     Current maintainers
```

## Contributing

1. Make your change under `charts/<chart>/`.
2. Bump `version` in that chart's `Chart.yaml`. Releases are cut from every merge to `master`, so an unbumped chart is not published.
3. Document any new or changed values in the chart's README. `README.md.gotmpl` is the template for the generated README.
4. Add a values file under `charts/<chart>/ci/` if the change needs its own install test.
5. Open a pull request against `master`, titled with the chart name and following the [pull request template](.github/PULL_REQUEST_TEMPLATE.md).

Pull requests are linted and installed on a [kind](https://kind.sigs.k8s.io/) cluster with [chart-testing](https://github.com/helm/chart-testing) against multiple Kubernetes versions. To run the same checks locally:

```bash
ct lint --config .ci/ct-config.yaml --chart-repos hashicorp=https://helm.releases.hashicorp.com
ct install --config .ci/ct-config.yaml
```

## Releases

Pushes to `master` run [chart-releaser](https://github.com/helm/chart-releaser-action), which packages any chart with a new version, creates a GitHub release, updates the `gh-pages` branch that serves the Helm repository index, and pushes the package to GHCR.

## Maintainers

See [MAINTAINERS.md](MAINTAINERS.md).

## License

Apache License 2.0. See [LICENSE](LICENSE).
