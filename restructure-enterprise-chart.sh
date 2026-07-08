#!/usr/bin/env bash
set -euo pipefail

echo "=================================================="
echo " Reestructurando Helm Chart app-demo"
echo "=================================================="

CHART_DIR="charts/app-demo"
TEMPLATES_DIR="${CHART_DIR}/templates"
BACKUP_DIR=".backup-$(date +%Y%m%d-%H%M%S)"

if [[ ! -d "${CHART_DIR}" ]]; then
  echo "[ERROR] No existe ${CHART_DIR}"
  exit 1
fi

echo "[INFO] Creando backup en ${BACKUP_DIR}"
mkdir -p "${BACKUP_DIR}"
cp -a "${CHART_DIR}" "${BACKUP_DIR}/app-demo"

echo "[INFO] Creando nueva estructura enterprise..."

mkdir -p "${TEMPLATES_DIR}"
mkdir -p "${CHART_DIR}/charts"

touch "${CHART_DIR}/values-dev.yaml"
touch "${CHART_DIR}/values-test.yaml"
touch "${CHART_DIR}/values-prod.yaml"

cat > "${TEMPLATES_DIR}/deployment.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Chart.Name }}
  labels:
    app.kubernetes.io/name: {{ .Chart.Name }}
    app.kubernetes.io/instance: {{ .Release.Name }}
    app.kubernetes.io/version: {{ .Chart.AppVersion }}
    app.kubernetes.io/managed-by: Helm
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app.kubernetes.io/name: {{ .Chart.Name }}
      app.kubernetes.io/instance: {{ .Release.Name }}
  template:
    metadata:
      labels:
        app.kubernetes.io/name: {{ .Chart.Name }}
        app.kubernetes.io/instance: {{ .Release.Name }}
    spec:
      serviceAccountName: {{ .Chart.Name }}
      containers:
        - name: {{ .Chart.Name }}
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
          imagePullPolicy: {{ .Values.image.pullPolicy }}
          ports:
            - name: http
              containerPort: {{ .Values.service.port }}
              protocol: TCP
          readinessProbe:
            httpGet:
              path: /
              port: http
            initialDelaySeconds: 10
            periodSeconds: 10
          livenessProbe:
            httpGet:
              path: /
              port: http
            initialDelaySeconds: 30
            periodSeconds: 20
          resources:
            {{- toYaml .Values.resources | nindent 12 }}
EOF

cat > "${TEMPLATES_DIR}/serviceaccount.yaml" <<'EOF'
apiVersion: v1
kind: ServiceAccount
metadata:
  name: {{ .Chart.Name }}
  labels:
    app.kubernetes.io/name: {{ .Chart.Name }}
    app.kubernetes.io/instance: {{ .Release.Name }}
EOF

cat > "${TEMPLATES_DIR}/configmap.yaml" <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ .Chart.Name }}-config
  labels:
    app.kubernetes.io/name: {{ .Chart.Name }}
    app.kubernetes.io/instance: {{ .Release.Name }}
data:
  APP_NAME: "{{ .Chart.Name }}"
  ENVIRONMENT: "{{ .Values.environment }}"
EOF

cat > "${TEMPLATES_DIR}/secret.yaml" <<'EOF'
{{- if .Values.secret.enabled }}
apiVersion: v1
kind: Secret
metadata:
  name: {{ .Chart.Name }}-secret
type: Opaque
stringData:
  SAMPLE_SECRET: "{{ .Values.secret.sampleValue }}"
{{- end }}
EOF

cat > "${TEMPLATES_DIR}/hpa.yaml" <<'EOF'
{{- if .Values.autoscaling.enabled }}
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: {{ .Chart.Name }}
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: {{ .Chart.Name }}
  minReplicas: {{ .Values.autoscaling.minReplicas }}
  maxReplicas: {{ .Values.autoscaling.maxReplicas }}
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: {{ .Values.autoscaling.targetCPUUtilizationPercentage }}
{{- end }}
EOF

cat > "${TEMPLATES_DIR}/pdb.yaml" <<'EOF'
{{- if .Values.pdb.enabled }}
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: {{ .Chart.Name }}
spec:
  minAvailable: {{ .Values.pdb.minAvailable }}
  selector:
    matchLabels:
      app.kubernetes.io/name: {{ .Chart.Name }}
      app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
EOF

cat > "${TEMPLATES_DIR}/networkpolicy.yaml" <<'EOF'
{{- if .Values.networkPolicy.enabled }}
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: {{ .Chart.Name }}
spec:
  podSelector:
    matchLabels:
      app.kubernetes.io/name: {{ .Chart.Name }}
      app.kubernetes.io/instance: {{ .Release.Name }}
  policyTypes:
    - Ingress
  ingress:
    - from:
        - namespaceSelector: {}
      ports:
        - protocol: TCP
          port: {{ .Values.service.port }}
{{- end }}
EOF

cat > "${TEMPLATES_DIR}/NOTES.txt" <<'EOF'
App Demo instalada correctamente.

Namespace:
  {{ .Release.Namespace }}

Service:
  {{ .Chart.Name }}

Route:
  oc get route {{ .Chart.Name }} -n {{ .Release.Namespace }}
EOF

cat > "${CHART_DIR}/values.yaml" <<'EOF'
environment: default

replicaCount: 1

image:
  repository: registry.access.redhat.com/ubi9/nginx-124
  tag: latest
  pullPolicy: IfNotPresent

service:
  type: ClusterIP
  port: 8080

route:
  enabled: true
  host: ""
  tls:
    enabled: false

resources:
  requests:
    cpu: 100m
    memory: 128Mi
  limits:
    cpu: 500m
    memory: 512Mi

secret:
  enabled: false
  sampleValue: change-me

autoscaling:
  enabled: false
  minReplicas: 1
  maxReplicas: 3
  targetCPUUtilizationPercentage: 80

pdb:
  enabled: false
  minAvailable: 1

networkPolicy:
  enabled: false
EOF

cat > "${CHART_DIR}/values-dev.yaml" <<'EOF'
environment: dev

replicaCount: 1

route:
  enabled: true
  tls:
    enabled: false

resources:
  requests:
    cpu: 50m
    memory: 64Mi
  limits:
    cpu: 250m
    memory: 256Mi
EOF

cat > "${CHART_DIR}/values-test.yaml" <<'EOF'
environment: test

replicaCount: 2

route:
  enabled: true
  tls:
    enabled: false

resources:
  requests:
    cpu: 100m
    memory: 128Mi
  limits:
    cpu: 500m
    memory: 512Mi
EOF

cat > "${CHART_DIR}/values-prod.yaml" <<'EOF'
environment: prod

replicaCount: 3

route:
  enabled: true
  tls:
    enabled: true

autoscaling:
  enabled: true
  minReplicas: 3
  maxReplicas: 6
  targetCPUUtilizationPercentage: 75

pdb:
  enabled: true
  minAvailable: 2

networkPolicy:
  enabled: true

resources:
  requests:
    cpu: 200m
    memory: 256Mi
  limits:
    cpu: 1000m
    memory: 1Gi
EOF

echo "=================================================="
echo " Estructura reestructurada correctamente"
echo "=================================================="
echo
tree "${CHART_DIR}" || find "${CHART_DIR}" -print
echo
echo "[OK] Backup disponible en: ${BACKUP_DIR}"

