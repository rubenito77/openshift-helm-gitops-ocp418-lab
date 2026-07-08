# 02 - GitLab CE

## Introducción

GitLab CE será el punto de entrada de nuestra plataforma GitOps.

Su función no será desplegar aplicaciones ni ejecutar directamente los despliegues sobre OpenShift. En este laboratorio actuará como **repositorio fuente (Source of Truth)** para los Helm Charts que describen el estado deseado de las aplicaciones.

Toda modificación realizada por un desarrollador comenzará aquí.

---

# Rol dentro de la arquitectura

```text
Developer
    │
    │ git push
    ▼
+----------------------+
|      GitLab CE       |
|----------------------|
| Repositorio Git      |
| Helm Charts          |
| Versionado           |
| Branches             |
| Tags                 |
| Merge Requests       |
+----------+-----------+
           │
           ▼
OpenShift Pipelines
```

GitLab será el único componente donde los desarrolladores modificarán el código.

No se realizarán cambios manuales sobre OpenShift.

No se editarán recursos directamente en el clúster.

Todo cambio deberá originarse mediante un commit en Git.

---

# Responsabilidades

GitLab CE será responsable de:

* Almacenar los Helm Charts.
* Gestionar el versionado mediante Git.
* Administrar ramas (`main`, `develop`, `feature/*`, etc.).
* Gestionar Merge Requests.
* Disparar los pipelines mediante webhooks o integración con OpenShift Pipelines.
* Mantener el historial completo de cambios.

---

# ¿Qué almacenaremos?

El repositorio contendrá exclusivamente el código fuente de los Helm Charts.

Ejemplo:

```text
charts/
└── app-demo/
    ├── Chart.yaml
    ├── values.yaml
    ├── values-dev.yaml
    ├── values-test.yaml
    ├── values-prod.yaml
    └── templates/
```

No almacenaremos:

* Imágenes de contenedores.
* Archivos `.tgz` generados por `helm package`.
* Artefactos compilados.
* Secrets con credenciales.

Todos esos elementos pertenecen a otras capas de la plataforma.

---

# Flujo esperado

Cada cambio seguirá este recorrido:

```text
Developer

↓

Commit

↓

Push

↓

GitLab CE

↓

Webhook

↓

OpenShift Pipelines
```

GitLab únicamente notificará que existe una nueva versión del Helm Chart.

La construcción del artefacto será responsabilidad de OpenShift Pipelines.

---

# Organización de ramas

Se recomienda utilizar un flujo basado en GitFlow simplificado.

```text
main
 │
 ├── develop
 │
 ├── feature/nueva-version
 │
 ├── feature/cambio-service
 │
 └── hotfix/error-values
```

### main

Contendrá únicamente versiones estables.

### develop

Integrará el trabajo diario antes de promover cambios.

### feature/*

Cada nueva funcionalidad tendrá su propia rama.

### hotfix/*

Correcciones urgentes sobre una versión publicada.

---

# Versionado

Cada publicación del Helm Chart deberá asociarse con un tag Git.

Ejemplo:

```text
v1.0.0
v1.0.1
v1.1.0
v2.0.0
```

Este esquema facilita la trazabilidad entre:

* Commit.
* Helm Chart.
* Pipeline.
* Versión publicada en Quay.
* Despliegue realizado por Argo CD.

---

# Buenas prácticas

* Un único Helm Chart por aplicación.
* Commits pequeños y descriptivos.
* No almacenar credenciales en Git.
* Mantener `Chart.yaml` y `values.yaml` bajo control de versiones.
* Utilizar Merge Requests para validar cambios.
* Proteger la rama `main`.

---

# Integración con OpenShift Pipelines

GitLab notificará la existencia de cambios.

OpenShift Pipelines será quien:

1. Clone el repositorio.
2. Ejecute `helm lint`.
3. Actualice dependencias (`helm dependency update` si corresponde).
4. Empaquete el chart (`helm package`).
5. Publique el chart en Quay como artefacto OCI.

De esta forma se mantiene una separación clara de responsabilidades:

| Componente          | Responsabilidad                      |
| ------------------- | ------------------------------------ |
| GitLab CE           | Código fuente y control de versiones |
| OpenShift Pipelines | Construcción y publicación           |
| Quay                | Almacenamiento de artefactos OCI     |
| Argo CD             | Despliegue GitOps                    |
| OpenShift           | Ejecución de la aplicación           |

---

# Resultado esperado

Al finalizar la implementación de este componente tendremos un repositorio Git preparado para iniciar automáticamente el flujo CI/CD de la plataforma.

En el siguiente capítulo abordaremos **Quay OCI Registry**, donde se almacenarán tanto las imágenes de contenedores como los Helm Charts empaquetados.

