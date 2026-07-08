# 06 - Flujo End-to-End

## Introducción

Este capítulo describe el funcionamiento completo de la plataforma desde que un desarrollador modifica un Helm Chart hasta que la aplicación queda desplegada automáticamente en OpenShift.

El objetivo es comprender cómo interactúan todos los componentes implementados durante el laboratorio.

---

# Arquitectura completa

```text
                         Developer
                              │
                         Modifica Chart
                              │
                              ▼
                     Git Push (main)
                              │
                              ▼
                       GitLab CE
                 Repositorio Helm Charts
                              │
                    Webhook / Trigger
                              │
                              ▼
              OpenShift Pipelines (Tekton)
                              │
                 helm lint
                              │
                 helm dependency update
                              │
                 helm package
                              │
                 helm registry login
                              │
                 helm push OCI
                              │
                              ▼
                     Quay OCI Registry
                              │
                     Nueva versión disponible
                              │
                              ▼
                      OpenShift GitOps
                          Argo CD
                              │
                      Detecta nueva versión
                              │
                       Sincronización
                              │
                              ▼
                         OpenShift
                app-dev / app-test / app-prod
```

---

# Paso 1 - Desarrollo

El desarrollador modifica el Helm Chart.

Ejemplo:

```text
charts/app-demo/
```

Los cambios pueden incluir:

* Nuevos Deployments.
* ConfigMaps.
* Services.
* Ingresses o Routes.
* Cambios en `values.yaml`.
* Actualización de imágenes.

---

# Paso 2 - Commit

Una vez validados los cambios:

```bash
git add .
git commit -m "Update application"
git push origin main
```

GitLab almacena el cambio y genera una nueva revisión del repositorio.

---

# Paso 3 - Inicio del Pipeline

El cambio dispara una ejecución de OpenShift Pipelines.

La Pipeline realizará las siguientes tareas:

```text
Clone Repository

↓

Helm Lint

↓

Dependency Update

↓

Package

↓

Registry Login

↓

Push OCI
```

---

# Paso 4 - Validación

El primer paso consiste en validar el Helm Chart.

```bash
helm lint charts/app-demo
```

Si existe un error:

* La Pipeline finaliza.
* No se publica ninguna versión.
* Argo CD no detecta cambios.

Esto evita desplegar configuraciones inválidas.

---

# Paso 5 - Dependencias

Si el chart utiliza dependencias:

```bash
helm dependency update
```

Las dependencias se descargan antes del empaquetado.

---

# Paso 6 - Empaquetado

El Helm Chart se convierte en un artefacto OCI.

```bash
helm package charts/app-demo
```

Resultado:

```text
app-demo-1.0.0.tgz
```

---

# Paso 7 - Publicación

La Pipeline publica el artefacto.

```bash
helm push app-demo-1.0.0.tgz \
oci://quay.example.com/helm
```

Quay almacena una nueva versión.

---

# Paso 8 - Detección

Argo CD consulta periódicamente el origen configurado.

Cuando detecta una nueva versión:

```text
Version 1.0.1

↓

Version 1.1.0

↓

Nueva sincronización
```

---

# Paso 9 - Comparación

Argo CD compara:

Estado actual del clúster

contra

Estado definido por el Helm Chart.

Si existen diferencias:

```text
OutOfSync

↓

Sync
```

---

# Paso 10 - Despliegue

OpenShift recibe la nueva definición.

Se actualizan automáticamente:

* Deployments
* Services
* ConfigMaps
* Secrets (si forman parte del chart)
* Routes
* PersistentVolumeClaims
* HorizontalPodAutoscalers

---

# Paso 11 - Estado Final

Los tres entornos quedan sincronizados.

```text
app-dev

↓

app-test

↓

app-prod
```

Cada Application de Argo CD mantiene su propio estado.

---

# Recuperación automática

Si un recurso cambia manualmente:

```bash
oc edit deployment app-demo
```

Argo CD detecta la diferencia.

```text
OutOfSync

↓

Self Heal

↓

Sync

↓

Estado restaurado
```

---

# Rollback

Si una versión presenta errores:

```text
Versiones

1.0.0

1.0.1

1.1.0

↓

Rollback

↓

1.0.1
```

El despliegue puede volver a una versión estable.

---

# Beneficios de la arquitectura

Esta plataforma proporciona:

* Automatización completa.
* Trazabilidad de extremo a extremo.
* Versionado de aplicaciones.
* Versionado de Helm Charts.
* Versionado de imágenes.
* Recuperación automática.
* Despliegues declarativos.
* Eliminación de configuraciones manuales.
* Alta repetibilidad.

---

# Flujo resumido

```text
Developer

↓

Git Push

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

Quay OCI Registry

↓

Argo CD

↓

Sync

↓

OpenShift
```

---

# Resultado del laboratorio

Al finalizar este laboratorio dispondrás de una plataforma GitOps completa donde un simple:

```bash
git push origin main
```

desencadenará automáticamente el siguiente proceso:

1. Validación del Helm Chart.
2. Resolución de dependencias.
3. Empaquetado del chart.
4. Publicación en Quay como artefacto OCI.
5. Detección automática por Argo CD.
6. Sincronización del clúster OpenShift.
7. Despliegue de la nueva versión sin intervención manual.

Este flujo representa una implementación moderna de GitOps basada en estándares OCI y componentes cloud-native ampliamente utilizados en entornos empresariales.

