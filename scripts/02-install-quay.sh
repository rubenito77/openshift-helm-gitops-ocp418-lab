```bash
#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="quay-enterprise"
OPERATOR_NAMESPACE="openshift-operators"
QUAY_REGISTRY_NAME="${QUAY_REGISTRY_NAME:-lab-quay}"
QUAY_CHANNEL="${QUAY_CHANNEL:-stable-3.13}"
STORAGE_CLASS="${STORAGE_CLASS:-}"
MANAGED_COMPONENTS="${MANAGED_COMPONENTS:-true}"

echo "=================================================="
echo " OpenShift Helm GitOps Lab"
echo " Instalación de Quay Operator + QuayRegistry"
echo "=================================================="

if ! command -v oc >/dev/null 2>&1; then
  echo "[ERROR] No se encontró el comando oc"
  exit 1
fi

if ! oc whoami >/dev/null 2>&1; then
  echo "[ERROR] No estás autenticado en OpenShift"
  exit 1
fi

echo "[INFO] Usuario actual: $(oc whoami)"
echo "[INFO] Namespace Quay: ${NAMESPACE}"
echo "[INFO] Nombre QuayRegistry: ${QUAY_REGISTRY_NAME}"
echo

oc get namespace "${NAMESPACE}" >/dev/null 2>&1 || oc create namespace "${NAMESPACE}"

echo "[INFO] Instalando Quay Operator..."

cat <<EOF | oc apply -f -
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: quay-operator-group
  namespace: ${NAMESPACE}
spec:
  targetNamespaces:
    - ${NAMESPACE}
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: quay-operator
  namespace: ${NAMESPACE}
spec:
  channel: ${QUAY_CHANNEL}
  installPlanApproval: Automatic
  name: quay-operator
  source: redhat-operators
  sourceNamespace: openshift-marketplace
EOF

echo "[INFO] Esperando CRD quayregistries.quay.redhat.com..."

for i in {1..60}; do
  if oc get crd quayregistries.quay.redhat.com >/dev/null 2>&1; then
    echo "[OK] CRD disponible"
    break
  fi

  if [[ "$i" -eq 60 ]]; then
    echo "[ERROR] Timeout esperando CRD quayregistries.quay.redhat.com"
    exit 1
  fi

  sleep 10
done

echo "[INFO] Creando QuayRegistry..."

if [[ -n "${STORAGE_CLASS}" ]]; then
cat <<EOF | oc apply -f -
apiVersion: quay.redhat.com/v1
kind: QuayRegistry
metadata:
  name: ${QUAY_REGISTRY_NAME}
  namespace: ${NAMESPACE}
spec:
  components:
    - kind: objectstorage
      managed: ${MANAGED_COMPONENTS}
    - kind: postgres
      managed: ${MANAGED_COMPONENTS}
    - kind: redis
      managed: ${MANAGED_COMPONENTS}
    - kind: horizontalpodautoscaler
      managed: ${MANAGED_COMPONENTS}
    - kind: route
      managed: ${MANAGED_COMPONENTS}
    - kind: mirror
      managed: false
    - kind: clair
      managed: false
    - kind: monitoring
      managed: false
  configBundleSecret: ""
EOF
else
cat <<EOF | oc apply -f -
apiVersion: quay.redhat.com/v1
kind: QuayRegistry
metadata:
  name: ${QUAY_REGISTRY_NAME}
  namespace: ${NAMESPACE}
spec:
  components:
    - kind: objectstorage
      managed: ${MANAGED_COMPONENTS}
    - kind: postgres
      managed: ${MANAGED_COMPONENTS}
    - kind: redis
      managed: ${MANAGED_COMPONENTS}
    - kind: horizontalpodautoscaler
      managed: ${MANAGED_COMPONENTS}
    - kind: route
      managed: ${MANAGED_COMPONENTS}
    - kind: mirror
      managed: false
    - kind: clair
      managed: false
    - kind: monitoring
      managed: false
  configBundleSecret: ""
EOF
fi

echo
echo "=================================================="
echo " Quay Operator / QuayRegistry solicitado"
echo "=================================================="
echo
echo "Verificación:"
echo "  oc get pods -n ${NAMESPACE}"
echo "  oc get quayregistry -n ${NAMESPACE}"
echo "  oc get route -n ${NAMESPACE}"
echo
echo "Esperar estado:"
echo "  oc get quayregistry ${QUAY_REGISTRY_NAME} -n ${NAMESPACE} -o yaml"
echo
echo "[OK] Finalizado"
```

