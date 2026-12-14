{{/*
Expand the name of the chart.
*/}}
{{- define "autotouch-cli.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "autotouch-cli.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "autotouch-cli.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "autotouch-cli.labels" -}}
helm.sh/chart: {{ include "autotouch-cli.chart" . }}
{{ include "autotouch-cli.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "autotouch-cli.selectorLabels" -}}
app.kubernetes.io/name: {{ include "autotouch-cli.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use.
*/}}
{{- define "autotouch-cli.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "autotouch-cli.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Determine the Secret name holding AUTOTOUCH_API_KEY.
*/}}
{{- define "autotouch-cli.secretName" -}}
{{- if .Values.auth.existingSecret }}
{{- .Values.auth.existingSecret }}
{{- else }}
{{- include "autotouch-cli.fullname" . }}
{{- end }}
{{- end }}

{{/*
Whether a Secret reference should be wired into the container environment.
*/}}
{{- define "autotouch-cli.hasSecret" -}}
{{- if or .Values.auth.existingSecret .Values.auth.apiKey }}true{{- end }}
{{- end }}

{{/*
Shared PodSpec rendered by both CronJob and Job templates.
*/}}
{{- define "autotouch-cli.podSpec" -}}
{{- with .Values.imagePullSecrets }}
imagePullSecrets:
  {{- toYaml . | nindent 2 }}
{{- end }}
serviceAccountName: {{ include "autotouch-cli.serviceAccountName" . }}
automountServiceAccountToken: {{ .Values.serviceAccount.automount }}
restartPolicy: {{ .Values.job.restartPolicy | default "OnFailure" }}
{{- with .Values.podSecurityContext }}
securityContext:
  {{- toYaml . | nindent 2 }}
{{- end }}
containers:
  - name: {{ .Chart.Name }}
    image: "{{ .Values.image.repository }}:{{ .Values.image.tag | default .Chart.AppVersion }}"
    imagePullPolicy: {{ .Values.image.pullPolicy }}
    {{- with .Values.cli.args }}
    args:
      {{- toYaml . | nindent 6 }}
    {{- end }}
    env:
      - name: AUTOTOUCH_API_URL
        value: {{ .Values.cli.apiUrl | default "https://app.autotouch.ai" | quote }}
      - name: AUTOTOUCH_CONFIG_PATH
        value: /home/autotouch/.config/autotouch/config.json
      {{- if include "autotouch-cli.hasSecret" . }}
      - name: AUTOTOUCH_API_KEY
        valueFrom:
          secretKeyRef:
            name: {{ include "autotouch-cli.secretName" . }}
            key: {{ .Values.auth.secretKey | default "AUTOTOUCH_API_KEY" }}
      {{- end }}
      {{- with .Values.cli.extraEnv }}
      {{- toYaml . | nindent 6 }}
      {{- end }}
    {{- with .Values.securityContext }}
    securityContext:
      {{- toYaml . | nindent 6 }}
    {{- end }}
    {{- with .Values.resources }}
    resources:
      {{- toYaml . | nindent 6 }}
    {{- end }}
    volumeMounts:
      - name: tmp
        mountPath: /tmp
      - name: autotouch-config
        mountPath: /home/autotouch/.config/autotouch
      {{- with .Values.extraVolumeMounts }}
      {{- toYaml . | nindent 6 }}
      {{- end }}
volumes:
  - name: tmp
    emptyDir: {}
  - name: autotouch-config
    emptyDir: {}
  {{- with .Values.extraVolumes }}
  {{- toYaml . | nindent 2 }}
  {{- end }}
{{- with .Values.nodeSelector }}
nodeSelector:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- with .Values.affinity }}
affinity:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- with .Values.tolerations }}
tolerations:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}
