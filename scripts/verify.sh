```bash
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
echo " Verificación general"
echo "=================================================="

if ! command -v oc >/dev/null 2>&1; then
  echo "[ERROR] No se encontró el comando oc"
  exit 1
fi

if ! command -v helm >/dev/null 2>&1; then
  echo "[WARN] No se encontró helm en el sistema"
fi

if ! oc whoami >/dev/null 2>&1; then
  echo "[ERROR] No estás autenticado en OpenShift"
  exit 1
fi

echo "[INFO] Usuario actual: $(oc whoami)"
echo

echo "=================================================="
echo " Namespaces"
echo "=================================================="

for NS in "${LAB_NAMESPACES[@]}"; do
  if oc get namespace "${NS}" >/dev/null 2>&1; then
    echo "[OK] ${NS}"
  else
    echo "[ERROR] Falta namespace: ${NS}"
  fi
done

echo
echo "=================================================="
echo " GitLab CE"
echo "=================================================="

oc get pods -n gitlab-ce || true
echo
oc get route -n gitlab-ce || true
echo

echo "=================================================="
echo " Quay"
echo "=================================================="

oc get pods -n quay-enterprise || true
echo
oc get quayregistry -n quay-enterprise || true
echo
oc get route -n quay-enterprise || true
echo

echo "=================================================="
echo " OpenShift Pipelines"
echo "=================================================="

oc get pods -n openshift-pipelines || true
echo
oc get sa pipeline-helm-builder -n openshift-pipelines || true
echo
oc get secret quay-robot-secret -n openshift-pipelines || true
echo

echo "=================================================="
echo " OpenShift GitOps / Argo CD"
echo "=================================================="

oc get pods -n openshift-gitops || true
echo
oc get route -n openshift-gitops || true
echo
oc get sa argocd-deployer -n openshift-gitops || true
echo

echo "=================================================="
echo " Application Namespaces"
echo "=================================================="

for NS in app-dev app-test app-prod; do
  echo
  echo "Namespace: ${NS}"
  oc get all -n "${NS}" || true
done

echo
echo "=================================================="
echo " Helm local"
echo "=================================================="

if command -v helm >/dev/null 2>&1; then
  helm version || true
else
  echo "[WARN] helm no instalado"
fi

echo
echo "=================================================="
echo " Verificación finalizada"
echo "=================================================="
```

