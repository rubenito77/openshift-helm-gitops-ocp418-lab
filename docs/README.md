````markdown
# OpenShift Helm GitOps Lab

Laboratorio DevOps/GitOps sobre OpenShift para validar un flujo completo de publicación y despliegue de Helm Charts utilizando:

- GitLab CE como repositorio fuente de Helm Charts
- OpenShift Pipelines como motor de CI
- Quay como registry OCI para Helm Charts
- Argo CD / OpenShift GitOps como motor de CD
- OpenShift como plataforma de ejecución

---

## Objetivo del laboratorio

El objetivo es construir una arquitectura GitOps donde los Helm Charts se versionen en GitLab CE, se validen y empaqueten con OpenShift Pipelines, se publiquen en Quay como artefactos OCI y finalmente sean consumidos por Argo CD para desplegar aplicaciones en OpenShift.

---

## Arquitectura general

```text
Developer
   |
   v
GitLab CE
Helm Chart Repository
   |
   v
OpenShift Pipelines
helm lint / helm package / helm push
   |
   v
Quay Registry
OCI Helm Chart Repository
   |
   v
Argo CD / OpenShift GitOps
Helm OCI Consumer
   |
   v
OpenShift
app-dev / app-test / app-prod
````

---

## Componentes

| Componente          | Rol                                                 |
| ------------------- | --------------------------------------------------- |
| GitLab CE           | Repositorio fuente de Helm Charts                   |
| OpenShift Pipelines | Validación, empaquetado y publicación de charts     |
| Quay                | Registry OCI para almacenar Helm Charts versionados |
| Argo CD             | Despliegue GitOps desde charts OCI                  |
| OpenShift           | Plataforma de ejecución de las aplicaciones         |

---

## Flujo del laboratorio

```text
1. El desarrollador modifica un Helm Chart.
2. El cambio se sube a GitLab CE.
3. OpenShift Pipelines ejecuta helm lint.
4. OpenShift Pipelines empaqueta el chart con helm package.
5. OpenShift Pipelines publica el chart en Quay usando helm push OCI.
6. Argo CD consume el chart desde Quay.
7. Argo CD despliega la aplicación en OpenShift.
```

---

## Estructura del repositorio

```text
openshift-helm-gitops-lab/
├── README.md
├── docs/
│   ├── 01-architecture.md
│   ├── 02-gitlab-ce.md
│   ├── 03-quay-oci-registry.md
│   ├── 04-openshift-pipelines.md
│   ├── 05-argocd-helm-oci.md
│   └── 06-end-to-end-flow.md
├── scripts/
│   ├── 00-create-namespaces.sh
│   ├── 01-install-gitlab-ce.sh
│   ├── 02-install-quay.sh
│   ├── 03-install-pipelines.sh
│   ├── 04-install-gitops.sh
│   ├── verify.sh
│   └── uninstall.sh
├── charts/
│   └── app-demo/
├── pipelines/
│   ├── tasks/
│   ├── pipeline-helm-chart.yaml
│   └── pipelinerun-helm-chart.yaml
├── argocd/
│   ├── app-demo-dev.yaml
│   ├── app-demo-test.yaml
│   └── app-demo-prod.yaml
└── quay/
    ├── robot-account.md
    └── registry-secret.yaml
```

---

## Namespaces utilizados

```bash
gitlab-ce
quay-enterprise
openshift-pipelines
openshift-gitops
app-dev
app-test
app-prod
```

---

## Requisitos

* Cluster OpenShift funcionando
* Usuario con permisos de `cluster-admin`
* Cliente `oc` instalado
* Helm instalado
* Acceso a StorageClass dinámica
* Acceso a Internet o mirror interno de imágenes
* Quay instalado o disponible mediante Operator
* OpenShift Pipelines instalado
* OpenShift GitOps instalado

---

## Instalación base

Crear namespaces:

```bash
./scripts/00-create-namespaces.sh
```

Instalar GitLab CE:

```bash
./scripts/01-install-gitlab-ce.sh
```

Instalar Quay:

```bash
./scripts/02-install-quay.sh
```

Instalar OpenShift Pipelines:

```bash
./scripts/03-install-pipelines.sh
```

Instalar OpenShift GitOps:

```bash
./scripts/04-install-gitops.sh
```

Validar el laboratorio:

```bash
./scripts/verify.sh
```

---

## Resultado esperado

Al finalizar el laboratorio, se podrá ejecutar un flujo completo:

```text
GitLab CE
   ↓
OpenShift Pipelines
   ↓
Quay OCI Registry
   ↓
Argo CD
   ↓
OpenShift
```

La aplicación demo será desplegada en los namespaces:

```bash
app-dev
app-test
app-prod
```

---

## Limpieza

Para eliminar los recursos del laboratorio:

```bash
./scripts/uninstall.sh
```

---

## Estado del proyecto

Este laboratorio está diseñado como una base progresiva para construir una plataforma DevOps/GitOps sobre OpenShift.

Versión inicial:

```text
v1.0.0
```

```
```

