```bash
#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="gitlab-ce"
RELEASE_NAME="gitlab"
GITLAB_DOMAIN="${GITLAB_DOMAIN:-apps.example.com}"
ROOT_PASSWORD="${ROOT_PASSWORD:-GitLabRoot12345!}"
STORAGE_CLASS="${STORAGE_CLASS:-}"
TIMEOUT="${TIMEOUT:-900s}"

echo "=================================================="
echo " OpenShift Helm GitOps Lab"
echo " Instalación de GitLab CE"
echo "=================================================="

if ! command -v oc >/dev/null 2>&1; then
  echo "[ERROR] No se encontró el comando oc"
  exit 1
fi

if ! command -v helm >/dev/null 2>&1; then
  echo "[ERROR] No se encontró el comando helm"
  exit 1
fi

if ! oc whoami >/dev/null 2>&1; then
  echo "[ERROR] No estás autenticado en OpenShift"
  exit 1
fi

echo "[INFO] Usuario actual: $(oc whoami)"
echo "[INFO] Namespace: ${NAMESPACE}"
echo "[INFO] Dominio GitLab: gitlab.${GITLAB_DOMAIN}"
echo

oc get namespace "${NAMESPACE}" >/dev/null 2>&1 || oc create namespace "${NAMESPACE}"

echo "[INFO] Agregando repositorio Helm oficial de GitLab..."
helm repo add gitlab https://charts.gitlab.io >/dev/null 2>&1 || true
helm repo update gitlab

echo "[INFO] Creando secret de password inicial para root..."

oc create secret generic "${RELEASE_NAME}-gitlab-initial-root-password" \
  -n "${NAMESPACE}" \
  --from-literal=password="${ROOT_PASSWORD}" \
  --dry-run=client -o yaml | oc apply -f -

VALUES_FILE="$(mktemp)"

cat > "${VALUES_FILE}" <<EOF
global:
  edition: ce
  hosts:
    domain: ${GITLAB_DOMAIN}
    https: true
  ingress:
    configureCertmanager: false
    class: none
  shell:
    port: 22

certmanager:
  install: false

nginx-ingress:
  enabled: false

prometheus:
  install: false

gitlab-runner:
  install: false

registry:
  enabled: false

gitlab:
  migrations:
    initialRootPassword:
      secret: ${RELEASE_NAME}-gitlab-initial-root-password
      key: password
EOF

if [[ -n "${STORAGE_CLASS}" ]]; then
cat >> "${VALUES_FILE}" <<EOF

global:
  storage:
    class: ${STORAGE_CLASS}
EOF
fi

echo "[INFO] Instalando GitLab CE con Helm..."

helm upgrade --install "${RELEASE_NAME}" gitlab/gitlab \
  -n "${NAMESPACE}" \
  -f "${VALUES_FILE}" \
  --timeout "${TIMEOUT}"

rm -f "${VALUES_FILE}"

echo
echo "=================================================="
echo " GitLab CE instalado / actualizado"
echo "=================================================="
echo
echo "URL estimada:"
echo "  https://gitlab.${GITLAB_DOMAIN}"
echo
echo "Usuario inicial:"
echo "  root"
echo
echo "Password inicial:"
echo "  ${ROOT_PASSWORD}"
echo
echo "Verificación:"
echo "  oc get pods -n ${NAMESPACE}"
echo "  helm status ${RELEASE_NAME} -n ${NAMESPACE}"
echo
echo "[OK] Finalizado"
```

