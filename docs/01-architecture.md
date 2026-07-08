# 01 - Arquitectura del Laboratorio

## Introducción

Este laboratorio implementa una plataforma **GitOps Enterprise** sobre OpenShift utilizando tecnologías cloud-native ampliamente adoptadas en entornos empresariales.

El objetivo es automatizar completamente el ciclo de vida de un Helm Chart, desde su desarrollo hasta su despliegue automático en OpenShift.

La arquitectura sigue los principios de:

* GitOps
* Infrastructure as Code (IaC)
* Declarative Deployments
* Immutable Artifacts
* Continuous Integration
* Continuous Delivery

---

# Arquitectura General

```text
                    +----------------------+
                    |      Developer       |
                    +----------+-----------+
                               |
                          Git Push
                               |
                               ▼
                    +----------------------+
                    |      GitLab CE       |
                    | Helm Chart Repository|
                    +----------+-----------+
                               |
                     Webhook / Trigger
                               |
                               ▼
               +-------------------------------+
               | OpenShift Pipelines (Tekton)  |
               +-------------------------------+
               |                               |
               | helm lint                     |
               | helm dependency update        |
               | helm package                  |
               | helm push (OCI)               |
               |                               |
               +---------------+---------------+
                               |
                               ▼
                 +-----------------------------+
                 |         Quay Registry       |
                 |      OCI Helm Registry      |
                 +--------------+--------------+
                                |
                         Helm OCI Pull
                                |
                                ▼
                 +-----------------------------+
                 | OpenShift GitOps (Argo CD)  |
                 +-----------------------------+
                                |
                       Sync Automático
                                |
                +---------------+----------------+
                |               |                |
                ▼               ▼                ▼
           app-dev         app-test        app-prod
```

---

# Flujo de Trabajo

## Paso 1

El desarrollador modifica un Helm Chart.

Ejemplo:

```
charts/app-demo
```

---

## Paso 2

El Helm Chart es almacenado en GitLab CE.

GitLab actuará exclusivamente como repositorio fuente.

No almacenará imágenes.

No almacenará artefactos.

El único artefacto será el código fuente del Helm Chart.

---

## Paso 3

OpenShift Pipelines detecta el cambio.

La pipeline realizará automáticamente:

```
helm lint

helm dependency update

helm package

helm push
```

---

## Paso 4

El chart empaquetado será publicado en Quay utilizando OCI.

Ejemplo:

```
oci://quay.apps.cluster.local/helm/app-demo
```

---

## Paso 5

Argo CD detectará una nueva versión del chart.

Realizará:

* Pull
* Validación
* Comparación
* Sincronización

---

## Paso 6

La aplicación será desplegada automáticamente.

Namespaces:

```
app-dev

app-test

app-prod
```

---

# Componentes

## GitLab CE

Responsabilidades:

* Versionado
* Git
* Merge Requests
* Branches
* Tags

No almacenará imágenes.

No realizará despliegues.

---

## OpenShift Pipelines

Motor CI basado en Tekton.

Responsabilidades:

* Validar Helm
* Empaquetar Charts
* Publicar Charts OCI
* Automatizar Builds

---

## Quay

Registry OCI.

Responsabilidades:

* Almacenar Helm Charts
* Almacenar imágenes de contenedores
* Versionado
* Robot Accounts

---

## Argo CD

Motor GitOps.

Responsabilidades:

* Observar repositorios OCI
* Sincronizar aplicaciones
* Self Heal
* Prune
* Rollback

---

## OpenShift

Plataforma de ejecución.

Namespaces:

```
gitlab-ce

quay-enterprise

openshift-pipelines

openshift-gitops

app-dev

app-test

app-prod
```

---

# Flujo CI/CD

```text
Developer

↓

Git Push

↓

GitLab CE

↓

Webhook

↓

OpenShift Pipelines

↓

helm lint

↓

helm package

↓

helm push OCI

↓

Quay Registry

↓

Argo CD

↓

Sync

↓

OpenShift
```

---

# Ventajas de OCI Helm

En este laboratorio se utilizará OCI como formato estándar para Helm Charts.

Beneficios:

* Versionado nativo
* Registry único para imágenes y charts
* Seguridad
* Firmado
* Escalabilidad
* Compatibilidad con Helm 3
* Compatibilidad con Argo CD

---

# Objetivo Final

Al finalizar el laboratorio, el siguiente comando será suficiente para iniciar todo el proceso:

```bash
git push origin main
```

El resultado será:

```text
GitLab CE

↓

OpenShift Pipelines

↓

Quay OCI

↓

Argo CD

↓

OpenShift
```

sin intervención manual.

---

# Próximos capítulos

* 02 - GitLab CE
* 03 - Quay OCI Registry
* 04 - OpenShift Pipelines
* 05 - Argo CD
* 06 - Flujo End-to-End

