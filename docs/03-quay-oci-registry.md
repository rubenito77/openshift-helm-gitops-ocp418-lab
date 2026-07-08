# 03 - Quay OCI Registry

## Introducción

En esta plataforma, Quay será el repositorio central de artefactos.

Su función será almacenar de forma segura y versionada:

* Imágenes de contenedores.
* Helm Charts empaquetados.
* Artefactos OCI.

Quay actuará como el único punto de distribución de artefactos para el clúster OpenShift.

---

# ¿Por qué Quay?

Quay es un registry empresarial compatible con OCI que ofrece:

* Almacenamiento de imágenes Docker/OCI.
* Almacenamiento de Helm Charts OCI.
* Versionado.
* Robot Accounts.
* Escaneo de vulnerabilidades (opcional).
* Control de acceso.
* Alta integración con OpenShift.

En este laboratorio utilizaremos Quay como registry privado.

---

# Arquitectura

```text
                    OpenShift Pipelines
                            │
                            │
                  helm package
                            │
                            │
                  helm push OCI
                            │
                            ▼
                  +-------------------+
                  |       Quay        |
                  |-------------------|
                  | OCI Registry      |
                  | Helm Charts       |
                  | Container Images  |
                  +---------+---------+
                            │
                      OCI Pull
                            │
                            ▼
                         Argo CD
```

---

# ¿Qué es OCI?

OCI (Open Container Initiative) define un estándar abierto para el almacenamiento y distribución de artefactos.

Aunque inicialmente se diseñó para imágenes de contenedores, Helm 3 permite almacenar Helm Charts utilizando exactamente el mismo estándar.

Esto elimina la necesidad de mantener un repositorio Helm tradicional basado en un archivo `index.yaml`.

---

# Helm Charts como artefactos OCI

Durante la pipeline se ejecutará el siguiente flujo:

```text
helm lint

↓

helm package

↓

app-demo-1.0.0.tgz

↓

helm push

↓

oci://quay/helm/app-demo
```

El resultado será un artefacto OCI almacenado en Quay.

---

# Organización recomendada

Proponemos separar claramente imágenes y charts.

```text
Quay

├── images
│      ├── nginx
│      ├── redis
│      └── app-demo
│
└── helm
       ├── app-demo
       ├── monitoring
       └── platform
```

Esta organización facilita la administración y el control de acceso.

---

# Versionado

Cada Helm Chart tendrá su propia versión.

Ejemplo:

```text
app-demo

1.0.0

1.0.1

1.1.0

2.0.0
```

Las versiones publicadas serán inmutables.

Una vez publicadas no deberán modificarse.

---

# Robot Accounts

OpenShift Pipelines no utilizará usuarios personales.

En su lugar se crearán Robot Accounts.

Ejemplo:

```text
robot$pipeline
```

Estas cuentas dispondrán únicamente de permisos para publicar nuevos artefactos.

Beneficios:

* Mayor seguridad.
* Auditoría.
* Rotación sencilla de credenciales.
* Automatización.

---

# Flujo de publicación

```text
Developer

↓

GitLab CE

↓

OpenShift Pipelines

↓

helm lint

↓

helm package

↓

helm push

↓

Quay OCI
```

OpenShift Pipelines será el único componente autorizado para publicar nuevos Helm Charts.

---

# Consumo desde Argo CD

Una vez publicado el chart, Argo CD lo descargará directamente desde Quay.

Ejemplo conceptual:

```text
repoURL:
oci://quay.example.com/helm

chart:
app-demo

targetRevision:
1.0.0
```

No será necesario utilizar un repositorio Helm clásico.

---

# Buenas prácticas

* Utilizar namespaces separados para imágenes y charts.
* Publicar únicamente versiones estables.
* No sobrescribir versiones existentes.
* Utilizar Robot Accounts.
* Habilitar TLS.
* Restringir permisos mediante RBAC.
* Mantener políticas de retención para limpiar versiones antiguas cuando corresponda.

---

# Integración con la plataforma

Quay se ubicará entre la etapa de construcción y la etapa de despliegue.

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

Esta separación garantiza que únicamente se desplieguen artefactos previamente construidos y publicados.

---

# Objetivo del componente

Al finalizar esta etapa tendremos un registry OCI capaz de almacenar Helm Charts versionados y servirlos como fuente para Argo CD.

En el siguiente capítulo veremos cómo OpenShift Pipelines automatiza la validación, el empaquetado y la publicación de estos artefactos.

