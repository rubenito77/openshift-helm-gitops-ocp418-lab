```bash
#!/usr/bin/env bash
set -euo pipefail

LAB_NAME="openshift-helm-gitops-lab"

NAMESPACES=(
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
echo " Creación de namespaces base"
echo "=================================================="

if ! command -v oc >/dev/null 2>&1; then
  echo "[ERROR] No se encontró el comando oc"
  exit 1
fi

if ! oc whoami >/dev/null 2>&1; then
  echo "[ERROR] No estás autenticado en OpenShift"
  echo "Ejemplo:"
  echo "  oc login https://api.<cluster>:6443"
  exit 1
fi

echo "[INFO] Usuario actual: $(oc whoami)"
echo

for NS in "${NAMESPACES[@]}"; do
  if oc get namespace "${NS}" >/dev/null 2>&1; then
    echo "[OK] Namespace existente: ${NS}"
  else
    echo "[INFO] Creando namespace: ${NS}"
    oc create namespace "${NS}"
  fi

  echo "[INFO] Aplicando labels a ${NS}"
  oc label namespace "${NS}" \
    lab="${LAB_NAME}" \
    managed-by="bash" \
    component="helm-gitops-lab" \
    --overwrite >/dev/null
done

echo
echo "=================================================="
echo " Namespaces creados/verificados correctamente"
echo "=================================================="
echo

oc get namespaces | egrep 'gitlab-ce|quay-enterprise|openshift-pipelines|openshift-gitops|app-dev|app-test|app-prod' || true

echo
echo "[OK] Finalizado"
```

