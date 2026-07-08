```bash
#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="openshift-pipelines"
OPERATOR_NAMESPACE="openshift-operators"
PIPELINES_CHANNEL="${PIPELINES_CHANNEL:-latest}"

echo "=================================================="
echo " OpenShift Helm GitOps Lab"
echo " Instalación de OpenShift Pipelines"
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
echo "[INFO] Instalando OpenShift Pipelines Operator"
echo

cat <<EOF | oc apply -f -
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: openshift-pipelines-operator-rh
  namespace: ${OPERATOR_NAMESPACE}
spec:
  channel: ${PIPELINES_CHANNEL}
  installPlanApproval: Automatic
  name: openshift-pipelines-operator-rh
  source: redhat-operators
  sourceNamespace: openshift-marketplace
EOF

echo "[INFO] Esperando namespace ${NAMESPACE}..."

for i in {1..60}; do
  if oc get namespace "${NAMESPACE}" >/dev/null 2>&1; then
    echo "[OK] Namespace ${NAMESPACE} disponible"
    break
  fi

  if [[ "$i" -eq 60 ]]; then
    echo "[ERROR] Timeout esperando namespace ${NAMESPACE}"
    exit 1
  fi

  sleep 10
done

echo "[INFO] Creando ServiceAccount para pipelines Helm..."

oc create sa pipeline-helm-builder \
  -n "${NAMESPACE}" \
  --dry-run=client -o yaml | oc apply -f -

echo "[INFO] Creando Secret placeholder para credenciales Quay..."

cat <<EOF | oc apply -f -
apiVersion: v1
kind: Secret
metadata:
  name: quay-robot-secret
  namespace: ${NAMESPACE}
type: Opaque
stringData:
  QUAY_REGISTRY: "quay.apps.<cluster-domain>"
  QUAY_USERNAME: "robot\$helm_pusher"
  QUAY_PASSWORD: "CHANGE_ME"
EOF

echo "[INFO] Asignando permisos sobre namespaces de aplicación..."

for APP_NS in app-dev app-test app-prod; do
  if oc get namespace "${APP_NS}" >/dev/null 2>&1; then
    oc adm policy add-role-to-user edit \
      system:serviceaccount:${NAMESPACE}:pipeline-helm-builder \
      -n "${APP_NS}" >/dev/null
    echo "[OK] Permisos asignados en ${APP_NS}"
  else
    echo "[WARN] Namespace ${APP_NS} no existe"
  fi
done

echo
echo "=================================================="
echo " OpenShift Pipelines instalado / configurado"
echo "=================================================="
echo
echo "Verificación:"
echo "  oc get pods -n openshift-pipelines"
echo "  oc get sa -n openshift-pipelines"
echo "  oc get secret quay-robot-secret -n openshift-pipelines"
echo
echo "[OK] Finalizado"
```

