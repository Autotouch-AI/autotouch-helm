# Autotouch AI — Official Helm Charts

[Autotouch](https://www.autotouch.ai) is the AI-first sales engagement platform for growing sales teams. AI agents research accounts, find verified emails and mobiles, build sequences and queue parallel-dialer calls. Reps approve every email and message before it goes out, and have the conversations.

This repository hosts the official Helm v3 charts for deploying [Autotouch AI](https://www.autotouch.ai) workloads on Kubernetes, published via GitHub Pages for [CNCF Artifact Hub](https://artifacthub.io).

## Available Charts

| Chart | Version | App Version | Description |
| --- | --- | --- | --- |
| [`autotouch-cli`](./charts/autotouch-cli) | `0.1.0` | `0.2.137` | Runs the official multi-architecture Docker image (`nicoloat/autotouch-cli:latest`) as a configurable Kubernetes `CronJob` or `Job` for automated B2B outbound syncs, lead and company queries, and API health checks. |

## Quick Start

Add the official Autotouch Helm repository:

```bash
helm repo add autotouch https://autotouch-ai.github.io/autotouch-helm
helm repo update
```

Store your Autotouch Developer API Key (`stk_...`) in a Kubernetes Secret:

```bash
kubectl create secret generic autotouch-api-key \
  --from-literal=AUTOTOUCH_API_KEY="$AUTOTOUCH_API_KEY"
```

Deploy a scheduled `CronJob` (defaults to hourly `autotouch auth check --output json`):

```bash
helm install autotouch-cli autotouch/autotouch-cli \
  --set auth.existingSecret=autotouch-api-key
```

Or run a scheduled lead query or Smart Table command:

```bash
helm install autotouch-sync autotouch/autotouch-cli \
  --set auth.existingSecret=autotouch-api-key \
  --set cronjob.schedule="0 */6 * * *" \
  --set 'cli.args={tables,list,--output,json}'
```

To run a single one-off Kubernetes `Job` instead of a `CronJob`:

```bash
helm install autotouch-check autotouch/autotouch-cli \
  --set mode=job \
  --set auth.existingSecret=autotouch-api-key
```

## Security Defaults

- Runs as non-root user `10001:10001` matching the official `nicoloat/autotouch-cli` container image
- `allowPrivilegeEscalation: false`, `readOnlyRootFilesystem: true`, `capabilities.drop: ["ALL"]`, `seccompProfile.type: RuntimeDefault`
- `automountServiceAccountToken: false` by default
- Supports externally managed Secrets via `auth.existingSecret` (External Secrets Operator, Sealed Secrets, Vault, or `kubectl create secret`)

## Local Validation

```bash
helm lint charts/autotouch-cli
helm template test charts/autotouch-cli
```

## Documentation & Links

- Website: https://www.autotouch.ai
- CLI Documentation: https://www.autotouch.ai/docs/api/cli
- API Quickstart: https://www.autotouch.ai/docs/api/quickstart
- Official Docker Image: https://github.com/Autotouch-AI/autotouch-docker
- Helm Repository Index: https://autotouch-ai.github.io/autotouch-helm/index.yaml

## License

MIT License — see [LICENSE](./LICENSE).
