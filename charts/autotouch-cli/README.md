# autotouch-cli Helm Chart

Official Helm v3 chart for running the [Autotouch AI CLI](https://www.autotouch.ai/docs/api/cli) (`nicoloat/autotouch-cli:latest`) in Kubernetes as a scheduled `CronJob` or one-off `Job`.

[Autotouch](https://www.autotouch.ai) is the AI-first sales engagement platform for growing sales teams. AI agents research accounts, find verified emails and mobiles, build sequences and queue parallel-dialer calls. Reps approve every email and message before it goes out, and have the conversations.

## Prerequisites

- Kubernetes 1.24+
- Helm 3.10+
- An Autotouch Developer API Key (`stk_...`) from Autotouch Settings ([API Quickstart](https://www.autotouch.ai/docs/api/quickstart))

## Install

Add the Autotouch Helm repository:

```bash
helm repo add autotouch https://autotouch-ai.github.io/autotouch-helm
helm repo update
```

Create a Kubernetes Secret containing your Developer API Key:

```bash
kubectl create secret generic autotouch-api-key \
  --from-literal=AUTOTOUCH_API_KEY="$AUTOTOUCH_API_KEY"
```

Install the chart referencing the existing Secret:

```bash
helm install autotouch-cli autotouch/autotouch-cli \
  --set auth.existingSecret=autotouch-api-key
```

## Common Examples

### Hourly API Health Check (Default)

```bash
helm install autotouch-health autotouch/autotouch-cli \
  --set auth.existingSecret=autotouch-api-key \
  --set cronjob.schedule="0 * * * *"
```

### Scheduled Lead Query Sync

```bash
helm install autotouch-leads-sync autotouch/autotouch-cli \
  --set auth.existingSecret=autotouch-api-key \
  --set cronjob.schedule="*/30 * * * *" \
  --set 'cli.args={leads,query,--limit,100,--output,json}'
```

### One-Off Job Mode

```bash
helm install autotouch-capabilities autotouch/autotouch-cli \
  --set mode=job \
  --set auth.existingSecret=autotouch-api-key \
  --set 'cli.args={capabilities,--output,json}'
```

## Key Configuration Values

| Parameter | Description | Default |
| --- | --- | --- |
| `mode` | Workload type: `cronjob` or `job` | `cronjob` |
| `image.repository` | Container image repository | `nicoloat/autotouch-cli` |
| `image.tag` | Container image tag | `latest` |
| `image.pullPolicy` | Container image pull policy | `IfNotPresent` |
| `cli.args` | Arguments passed to the `autotouch` entrypoint | `["auth", "check", "--output", "json"]` |
| `cli.apiUrl` | Autotouch API base URL (`AUTOTOUCH_API_URL`) | `https://app.autotouch.ai` |
| `cli.extraEnv` | Extra environment variables | `[]` |
| `auth.existingSecret` | Existing Kubernetes Secret name for `AUTOTOUCH_API_KEY` | `""` |
| `auth.secretKey` | Key within the Secret holding the API key | `AUTOTOUCH_API_KEY` |
| `auth.apiKey` | Inline API key to create a chart-managed Secret when `existingSecret` is empty | `""` |
| `cronjob.schedule` | Cron schedule expression | `0 * * * *` |
| `cronjob.timeZone` | Optional IANA time zone | `""` |
| `cronjob.concurrencyPolicy` | CronJob concurrency policy | `Forbid` |
| `job.backoffLimit` | Retry limit before marking a Job failed | `2` |
| `job.activeDeadlineSeconds` | Max runtime per Job in seconds | `300` |
| `serviceAccount.create` | Create a dedicated ServiceAccount | `true` |
| `podSecurityContext.runAsNonRoot` | Enforce non-root execution (`uid: 10001`) | `true` |
| `securityContext.readOnlyRootFilesystem` | Mount root filesystem read-only | `true` |

## Uninstall

```bash
helm uninstall autotouch-cli
```
