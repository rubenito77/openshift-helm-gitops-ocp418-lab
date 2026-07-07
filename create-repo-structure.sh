#!/usr/bin/env bash
set -euo pipefail

REPO_NAME="openshift-helm-gitops-ocp418-lab"

echo "Creando estructura del repositorio: ${REPO_NAME}"

mkdir -p "${REPO_NAME}/docs"
mkdir -p "${REPO_NAME}/scripts"
mkdir -p "${REPO_NAME}/charts/app-demo"
mkdir -p "${REPO_NAME}/pipelines/tasks"
mkdir -p "${REPO_NAME}/argocd"
mkdir -p "${REPO_NAME}/quay"

touch "${REPO_NAME}/README.md"

touch "${REPO_NAME}/docs/01-architecture.md"
touch "${REPO_NAME}/docs/02-gitlab-ce.md"
touch "${REPO_NAME}/docs/03-quay-oci-registry.md"
touch "${REPO_NAME}/docs/04-openshift-pipelines.md"
touch "${REPO_NAME}/docs/05-argocd-helm-oci.md"
touch "${REPO_NAME}/docs/06-end-to-end-flow.md"

touch "${REPO_NAME}/scripts/00-create-namespaces.sh"
touch "${REPO_NAME}/scripts/01-install-gitlab-ce.sh"
touch "${REPO_NAME}/scripts/02-install-quay.sh"
touch "${REPO_NAME}/scripts/03-install-pipelines.sh"
touch "${REPO_NAME}/scripts/04-install-gitops.sh"
touch "${REPO_NAME}/scripts/verify.sh"
touch "${REPO_NAME}/scripts/uninstall.sh"

touch "${REPO_NAME}/pipelines/pipeline-helm-chart.yaml"
touch "${REPO_NAME}/pipelines/pipelinerun-helm-chart.yaml"

touch "${REPO_NAME}/argocd/app-demo-dev.yaml"
touch "${REPO_NAME}/argocd/app-demo-test.yaml"
touch "${REPO_NAME}/argocd/app-demo-prod.yaml"

touch "${REPO_NAME}/quay/robot-account.md"
touch "${REPO_NAME}/quay/registry-secret.yaml"

chmod +x "${REPO_NAME}/scripts/"*.sh

echo "Estructura creada correctamente:"
echo
tree "${REPO_NAME}" || find "${REPO_NAME}" -print
