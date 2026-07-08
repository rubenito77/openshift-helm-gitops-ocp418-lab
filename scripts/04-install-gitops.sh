[200~```bash
#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="openshift-gitops"
OPERATOR_NAMESPACE="openshift-operators"
GITOPS_CHANNEL="${GITOPS_CHANNEL:-latest}"

echo "=================================================="
echo " OpenShift Helm GitOps Lab"
echo " Instalación de OpenShift GitOps / Argo CD"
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
echo "[INFO] Instalando OpenShift GitOps Operator"
echo

cat <<EOF | oc apply -f -
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: openshift-gitops-operator
  namespace: ${OPERATOR_NAMESPACE}
spec:
  channel: ${GITOPS_CHANNEL}
  installPlanApproval: Automatic
  name: openshift-gitops-operator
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

echo "[INFO] Esperando pods de OpenShift GitOps..."

for i in {1..90}; do
  NOT_READY="$(oc get pods -n "${NAMESPACE}" --no-headers 2>/dev/null | grep -v -E 'Running|Completed' || true)"

  if [[ -z "${NOT_READY}" ]] && [[ "$(oc get pods -n "${NAMESPACE}" --no-headers 2>/dev/null | wc -l)" -gt 0 ]]; then
    echo "[OK] Pods de OpenShift GitOps disponibles"
    break
  fi

  if [[ "$i" -eq 90 ]]; then
    echo "[WARN] Timeout esperando todos los pods en Running"
    oc get pods -n "${NAMESPACE}" || true
    break
  fi

  sleep 10
done

echo "[INFO] Creando ServiceAccount argocd-deployer..."

oc create sa argocd-deployer \
  -n "${NAMESPACE}" \
  --dry-run=client -o yaml | oc apply -f -

echo "[INFO] Asignando permisos de Argo CD sobre namespaces de aplicación..."

for APP_NS in app-dev app-test app-prod; do
  if oc get namespace "${APP_NS}" >/dev/null 2>&1; then
    oc adm policy add-role-to-user edit \
      system:serviceaccount:${NAMESPACE}:argocd-deployer \
      -n "${APP_NS}" >/dev/null

    oc adm policy add-role-to-user edit \
      system:serviceaccount:${NAMESPACE}:openshift-gitops-argocd-application-controller \
      -n "${APP_NS}" >/dev/null

    echo "[OK] Permisos asignados en ${APP_NS}"
  else
    echo "[WARN] Namespace ${APP_NS} no existe"
  fi
done

echo
echo "=================================================="
echo " OpenShift GitOps / Argo CD instalado"
echo "=================================================="
echo
echo "Verificación:"
echo "  oc get pods -n ${NAMESPACE}"
echo "  oc get route -n ${NAMESPACE}"
echo
echo "Password inicial de Argo CD:"
echo "  oc extract secret/openshift-gitops-cluster -n ${NAMESPACE} --to=-"
echo
echo "URL:"
echo "  oc get route openshift-gitops-server -n ${NAMESPACE}"
echo
echo "[OK] Finalizado"
```

