# Desafío adicional — Kubernetes

✅ **Implementado y validado.**

Se desplegó la misma aplicación en un cluster local Kind con un único nodo, reutilizando los Dockerfiles y la configuración Nginx del deployment original, sin Helm ni autoscaling.

## Arquitectura

```text
Navegador (localhost:8080)
            │
   Kind (8080 → 30080)
            │
   Traefik (NodePort)
            │
      Regla Ingress
            │
   Service frontend :80
            │
      React + Nginx
            │ /api/
   Service backend :8000
            │
          Django
            │
      Service db :5432
            │
        PostgreSQL
            │
        PVC (1 GiB)
```

## Requisitos y ejecución

Para garantizar un deployment reproducible del cluster local, se requieren las siguientes herramientas y condiciones:

| Requisito | Descripción |
|---|---|
| Sistema operativo | Linux (AMD64), con Bash, Git y curl. |
| Docker Engine | Motor activo, permisos de ejecución y soporte para `docker save --platform`. |
| Kind | v0.30.0, utilizado para aprovisionar Kubernetes v1.34.0. |
| kubectl | Versión compatible con Kubernetes v1.34.0 (validado con v1.35.11). |
| Recursos | CPU, memoria y almacenamiento suficientes para ejecutar el cluster y sus servicios. |
| Conectividad | Acceso a Internet para descargar imágenes y dependencias. |
| Networking | Puerto TCP 8080 disponible para acceder a la aplicación mediante Ingress. |

Desde la raíz del repositorio clonado, ejecutar:

```bash
bash prueba-2/kubernetes/deploy.sh
```

El script crea el cluster si no existe, construye las imágenes, las importa en Kind, genera el Secret local si no existe, aplica los manifests y espera la disponibilidad de los servicios. Finalmente verifica el acceso HTTP.

No se requiere editar manifests, crear secretos manualmente ni instalar un Ingress Controller por separado.

Acceder a [http://localhost:8080](http://localhost:8080).

## Operación

```bash
# Check application resources.
kubectl --context kind-craftech get deployments,pods,services,ingress,pvc -n craftech
# Check backend logs.
kubectl --context kind-craftech logs deployment/backend -n craftech
# Delete the local cluster.
kind delete cluster --name craftech
```

> Eliminar el cluster implica perder sus datos locales de PostgreSQL. El volumen de Docker Compose es independiente.

## Organización y justificación de los manifests

| Archivo | Función y justificación |
|---|---|
| [`kind-config.yaml`](kind-config.yaml) | Cluster de un nodo con Kubernetes v1.34.0 y mapeo de puertos limitado a localhost. |
| [`namespace.yaml`](namespace.yaml) | Agrupación lógica de los recursos de la aplicación. |
| [`configmap.yaml`](configmap.yaml) | Configuración no sensible, independiente de las imágenes. |
| [`postgres.yaml`](postgres.yaml) | Deployment de una réplica, estrategia Recreate, Service interno y PVC de 1 GiB. |
| [`backend.yaml`](backend.yaml) | Deployment y Service interno de Django, migraciones al inicio y readiness probe. |
| [`frontend.yaml`](frontend.yaml) | Deployment y Service interno de React + Nginx, con readiness probe HTTP. |
| [`ingress-controller.yaml`](ingress-controller.yaml) | Traefik, permisos RBAC, IngressClass y Service NodePort. |
| [`ingress.yaml`](ingress.yaml) | Regla de acceso HTTP hacia el Service del frontend. |
| [`deploy.sh`](deploy.sh) | Automatización de la instalación, orden de despliegue y validación HTTP. |

Los manifests se agrupan por servicio para facilitar su lectura y mantenimiento. Los tres Services de aplicación son de tipo ClusterIP; únicamente Traefik recibe tráfico desde el host mediante NodePort. El Ingress define las reglas y Traefik las ejecuta. Nginx conserva el reverse proxy hacia Django, utilizando el DNS interno de Kubernetes.

Se eligió un único nodo y una réplica por componente para reducir el consumo de recursos del laboratorio. El PVC utiliza la StorageClass `standard` de Kind y conserva los datos ante la recreación del Pod, no ante la eliminación del cluster. En producción se evaluaría un StatefulSet o una base de datos administrada.

## Variables de entorno y secretos

El ConfigMap contiene los parámetros no sensibles (motor, host, puerto y nombre de la base de datos). El Secret `craftech-secret` se genera desde el script con credenciales exclusivas de demostración y se conserva en ejecuciones posteriores. Django referencia las mismas credenciales mediante `secretKeyRef`, sin duplicar valores.

En un entorno real se utilizarían credenciales específicas por ambiente, AWS Secrets Manager integrado mediante External Secrets Operator o Secrets Store CSI Driver, controles RBAC de mínimo privilegio y cifrado en reposo. Base64 no constituye cifrado. También se externalizaría `SECRET_KEY` y se revisarían `DEBUG` y `ALLOWED_HOSTS` antes de exponer la aplicación.

## Validaciones realizadas

- [x] Creación del cluster y disponibilidad de los componentes.
- [x] Construcción e importación de imágenes (archivo TAR específico para `linux/amd64` como solución al problema de importación observado con Docker 29).
- [x] Deployments, Services, ConfigMap, Secret y PVC.
- [x] Migraciones y readiness probes de la aplicación.
- [x] Acceso mediante Ingress y respuesta HTTP 200.
- [x] Recreación automática del Pod de PostgreSQL y conservación del mismo volumen persistente.
- [x] Ejecución del script sobre el cluster existente y despliegue desde cero, con funcionamiento de la aplicación confirmado.

La solución valida recuperación de Pods y persistencia local, no alta disponibilidad ni recuperación ante la pérdida del nodo. El script no fuerza la actualización de Pods existentes cuando se reconstruyen imágenes con el mismo tag.

---

[← Volver al README de la Prueba 2](../README.md)