# 05 - Argo CD y Helm OCI

## Introducción

Argo CD es el motor GitOps de la plataforma.

Su función consiste en garantizar que el estado del clúster OpenShift coincida permanentemente con el estado definido en el repositorio de artefactos.

En este laboratorio, Argo CD no consumirá Helm Charts desde un repositorio Helm clásico basado en `index.yaml`.

En su lugar, utilizará **Helm Charts publicados como artefactos OCI en Quay**, siguiendo las recomendaciones actuales del ecosistema Kubernetes.

---

# ¿Qué es GitOps?

GitOps es un modelo operativo en el que la configuración deseada de una plataforma se define de forma declarativa y es gestionada automáticamente.

En este laboratorio, el flujo será:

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

Una vez publicado un nuevo Helm Chart, Argo CD será el encargado de sincronizar el clúster.

---

# Rol de Argo CD

Argo CD será responsable de:

* Detectar nuevas versiones de Helm Charts.
* Comparar el estado deseado con el estado real.
* Sincronizar automáticamente los recursos.
* Corregir cambios manuales (Self Heal).
* Eliminar recursos obsoletos (Prune).
* Facilitar rollback a versiones anteriores.

No construirá artefactos ni ejecutará pipelines.

---

# Arquitectura

```text
                    Quay Registry

               OCI Helm Repository

                       │

                       │ OCI Pull

                       ▼

                 OpenShift GitOps

                     Argo CD

        ┌──────────────┼──────────────┐
        │              │              │
        ▼              ▼              ▼

     app-dev       app-test       app-prod
```

Argo CD actuará como consumidor de los Helm Charts publicados en Quay.

---

# OCI como origen

La fuente de despliegue será un registro OCI.

Ejemplo conceptual:

```text
oci://quay.example.com/helm/app-demo
```

Cada nueva versión publicada podrá ser desplegada indicando el número de versión correspondiente.

---

# Flujo de sincronización

Cuando una nueva versión esté disponible:

```text
Helm Chart 1.0.1

↓

Quay

↓

Argo CD detecta

↓

Comparación

↓

Sync

↓

OpenShift actualizado
```

Todo el proceso será automático.

---

# Estado deseado

Argo CD mantiene permanentemente dos estados.

## Estado deseado

Representa la configuración definida por el Helm Chart.

## Estado actual

Representa la configuración realmente desplegada en OpenShift.

Cuando ambos estados difieren, Argo CD ejecuta una sincronización.

---

# Self Heal

Si un administrador modifica manualmente un Deployment utilizando `oc edit`, el recurso quedará fuera del estado definido.

Ejemplo:

```text
Deployment

replicas = 1

↓

Administrador cambia

↓

replicas = 5

↓

Argo CD detecta Drift

↓

Sync

↓

replicas = 1
```

Esta funcionalidad evita configuraciones inconsistentes.

---

# Prune

Cuando un recurso deja de existir en el Helm Chart:

```text
Chart

↓

Service eliminado

↓

Argo CD

↓

Prune

↓

Service eliminado del clúster
```

Esto garantiza que el clúster no acumule recursos obsoletos.

---

# Rollback

Si una versión presenta problemas:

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

Argo CD puede volver a desplegar una versión estable del chart.

---

# Namespaces

En este laboratorio se desplegarán tres entornos independientes.

```text
app-dev

↓

app-test

↓

app-prod
```

Cada uno tendrá su propia Application de Argo CD.

---

# Organización recomendada

```text
argocd/

├── app-demo-dev.yaml
├── app-demo-test.yaml
└── app-demo-prod.yaml
```

Cada manifiesto representará una Application independiente.

Esto permitirá configurar políticas específicas por entorno.

---

# Beneficios

El uso de Argo CD aporta:

* Despliegues declarativos.
* Trazabilidad completa.
* Recuperación automática.
* Auditoría.
* Rollback sencillo.
* Alta disponibilidad.
* Eliminación de configuraciones manuales.

---

# Integración completa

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

Cada componente realiza una única función y se integra con el siguiente.

---

# Objetivo del componente

Al finalizar esta etapa, la plataforma será capaz de detectar automáticamente una nueva versión publicada en Quay y sincronizar el estado del clúster OpenShift sin intervención manual.

En el siguiente capítulo cerraremos el laboratorio describiendo el flujo completo de extremo a extremo, desde el desarrollo del Helm Chart hasta el despliegue automático en los entornos de desarrollo, pruebas y producción.

