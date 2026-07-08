# 04 - OpenShift Pipelines

## Introducción

OpenShift Pipelines es la implementación de Red Hat de **Tekton**, un framework Kubernetes-native para la automatización de procesos de Integración Continua (CI).

En este laboratorio, OpenShift Pipelines será responsable de construir los artefactos que posteriormente serán consumidos por Argo CD.

Su función será:

* Obtener el código fuente desde GitLab CE.
* Validar el Helm Chart.
* Resolver dependencias.
* Empaquetar el chart.
* Publicarlo en Quay como artefacto OCI.

OpenShift Pipelines **no realizará despliegues** sobre OpenShift.

Los despliegues serán responsabilidad exclusiva de Argo CD.

---

# Rol dentro de la plataforma

```text
                     GitLab CE
                          │
                          │
                     Git Clone
                          │
                          ▼
              OpenShift Pipelines (Tekton)
                          │
        ┌─────────────────┼─────────────────┐
        │                 │                 │
        ▼                 ▼                 ▼
   helm lint      helm dependency      helm package
                      update
        │
        ▼
     helm push OCI
        │
        ▼
          Quay Registry
```

La pipeline generará un Helm Chart listo para producción.

---

# Arquitectura de Tekton

Tekton está compuesto por varios recursos Kubernetes.

```text
PipelineRun
      │
      ▼
 Pipeline
      │
 ┌────┴────┐
 │         │
 ▼         ▼
Task     Task
 │         │
 ▼         ▼
Step     Step
```

Cada nivel tiene una responsabilidad diferente.

---

# Task

Una **Task** representa una unidad de trabajo reutilizable.

Ejemplos:

* Clonar un repositorio Git.
* Ejecutar `helm lint`.
* Ejecutar `helm package`.
* Publicar un chart en Quay.
* Ejecutar pruebas.

Una misma Task puede reutilizarse en múltiples Pipelines.

---

# Pipeline

Una **Pipeline** define el flujo completo.

Para este laboratorio la secuencia será:

```text
Clone Repository

↓

Helm Lint

↓

Dependency Update

↓

Helm Package

↓

Login Quay

↓

Helm Push OCI
```

Cada Task dependerá de la anterior.

---

# PipelineRun

El PipelineRun representa una ejecución concreta de una Pipeline.

Ejemplo:

```text
Pipeline

↓

PipelineRun #1

↓

PipelineRun #2

↓

PipelineRun #3
```

Cada ejecución generará:

* Logs.
* Estado.
* Resultados.
* Tiempo de ejecución.

---

# Workspaces

Los Workspaces permiten compartir información entre Tasks.

En este laboratorio se utilizará un Workspace común donde se almacenará temporalmente el repositorio clonado.

```text
Workspace

└── charts/
      └── app-demo
```

De este modo cada Task podrá reutilizar el mismo contenido sin volver a clonar el repositorio.

---

# Parámetros

La Pipeline será parametrizable.

Ejemplo:

| Parámetro         | Descripción                |
| ----------------- | -------------------------- |
| `chart-path`      | Ruta del Helm Chart        |
| `chart-version`   | Versión a publicar         |
| `quay-repository` | Repositorio OCI de destino |
| `git-revision`    | Rama o tag a construir     |

Esto permitirá reutilizar la misma Pipeline para diferentes aplicaciones.

---

# Credenciales

La autenticación con Quay no utilizará usuarios personales.

Se empleará un **Robot Account** almacenado como Secret en OpenShift.

```text
OpenShift Secret

↓

Pipeline ServiceAccount

↓

helm registry login

↓

Quay
```

Las credenciales nunca se almacenarán en el repositorio Git.

---

# Flujo de ejecución

La Pipeline ejecutará las siguientes etapas:

```text
1. Git Clone

↓

2. helm lint

↓

3. helm dependency update

↓

4. helm package

↓

5. helm registry login

↓

6. helm push
```

Al finalizar, el Helm Chart quedará disponible en Quay.

---

# Artefacto generado

Ejemplo:

```text
app-demo-1.0.0.tgz
```

Publicado como:

```text
oci://quay.example.com/helm/app-demo
```

---

# Manejo de errores

La Pipeline finalizará con error cuando ocurra alguna de las siguientes situaciones:

* El repositorio Git no sea accesible.
* El Helm Chart contenga errores de sintaxis.
* Existan dependencias no resueltas.
* No sea posible autenticarse en Quay.
* La publicación del chart falle.

Esto evita que artefactos inválidos lleguen al registry.

---

# Buenas prácticas

* Diseñar Tasks pequeñas y reutilizables.
* Parametrizar la Pipeline.
* Utilizar Workspaces compartidos.
* No almacenar credenciales en Git.
* Ejecutar siempre `helm lint` antes de empaquetar.
* Publicar únicamente versiones válidas.
* Utilizar ServiceAccounts dedicadas para las Pipelines.

---

# Integración con el resto de la plataforma

```text
Developer

↓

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

Cada componente tiene una responsabilidad específica.

OpenShift Pipelines es el único encargado de construir y publicar los Helm Charts.

---

# Objetivo del componente

Al finalizar esta etapa dispondremos de una Pipeline reutilizable que permitirá construir Helm Charts de forma automática y publicarlos en Quay como artefactos OCI listos para ser desplegados.

El siguiente capítulo mostrará cómo Argo CD detecta esos artefactos y sincroniza automáticamente los cambios sobre OpenShift.

