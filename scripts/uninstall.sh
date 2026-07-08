[200~```bash
#!/usr/bin/env bash
set -euo pipefail

LAB_NAMESPACES=(
  "gitlab-ce"
  "quay-enterprise"
  "openshift-pipelines"
  "openshift-gitops"
  "app-dev"
  "app-test"
  "app-prod"
)

echo "=================================================="
echo " OpenShift Helm GitOps Lab"
echo " Desinstalación del laboratorio"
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
echo
read -r -p "¿Seguro que querés eliminar todo el laboratorio? [yes/no]: " CONFIRM

if [[ "${CONFIRM}" != "yes" ]]; then
  echo "[INFO] Operación cancelada"
  exit 0
fi

echo "[INFO] Eliminando recursos de GitLab CE..."
if command -v helm >/dev/null 2>&1; then
  helm uninstall gitlab -n gitlab-ce || true
fi

echo "[INFO] Eliminando QuayRegistry..."
oc delete quayregistry lab-quay -n quay-enterprise --ignore-not-found=true || true

echo "[INFO] Eliminando Subscriptions..."
oc delete subscription quay-operator -n quay-enterprise --ignore-not-found=true || true
oc delete subscription openshift-pipelines-operator-rh -n openshift-operators --ignore-not-found=true || true
oc delete subscription openshift-gitops-operator -n openshift-operators --ignore-not-found=true || true

echo "[INFO] Eliminando namespaces del laboratorio..."
for NS in "${LAB_NAMESPACES[@]}"; do
  if oc get namespace "${NS}" >/dev/null 2>&1; then
    echo "[INFO] Eliminando namespace: ${NS}"
    oc delete namespace "${NS}" --ignore-not-found=true
  else
    echo "[OK] Namespace inexistente: ${NS}"
  fi
done

echo
echo "=================================================="
echo " Desinstalación solicitada"
echo "=================================================="
echo
echo "Verificar estado:"
echo "  oc get ns | egrep 'gitlab-ce|quay-enterprise|openshift-pipelines|openshift-gitops|app-dev|app-test|app-prod'"
echo
echo "[OK] Finalizado"
```

