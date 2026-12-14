#EN DESARROLLO.

# Prueba 3 — CI/CD con Nginx

![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)

![Nginx](https://img.shields.io/badge/Nginx-009639?style=for-the-badge&logo=nginx&logoColor=white)

![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)

## Objetivo y alcance

Automatizar la construcción de una imagen Nginx y la actualización de su servicio ante cambios en `index.html`.

La solución base utiliza GitHub Actions y Docker Compose sobre un runner administrado por GitHub. El desafío adicional se resuelve mediante una propuesta de arquitectura de despliegue persistente en AWS, acompañada de un diagrama y una descripción técnica, sin aprovisionar recursos cloud.

## 1. Implementación

### Estructura

```text

.github/workflows/prueba-3-cicd.yml
prueba-3/
├── Dockerfile
├── .dockerignore
├── index.html
├── docker-compose.yml
├── cicd-architecture.drawio
├── cicd-architecture.svg
└── README.md

```

### Dockerización

Se utiliza `nginx:stable-alpine` como imagen base por su tamaño reducido y por incluir la configuración de Nginx necesaria para servir contenido estático. El Dockerfile copia `index.html` a `/usr/share/nginx/html/index.html` y documenta el puerto 80. Se conserva el entrypoint y el comando de la imagen oficial. El HTML original fue utilizado como punto de partida y posteriormente modificado para verificar el trigger automático.

`.dockerignore` restringe el contexto de construcción a los archivos necesarios.

### Pipeline CI/CD

Workflow: [prueba-3-cicd.yml](../.github/workflows/prueba-3-cicd.yml).

El workflow se dispara ante pushes a cualquier rama que modifiquen `prueba-3/index.html`, `Dockerfile`, `.dockerignore`, `docker-compose.yml` o el propio workflow. Los cambios ajenos a estos archivos no disparan normalmente el pipeline.

El job tiene un timeout de 10 minutos y permisos `contents: read`. No requiere secretos, credenciales AWS ni un runner propio.

El job se ejecuta sobre `ubuntu-24.04`. Las etapas del workflow son:

| Etapa | Descripción |
|---|---|
| Checkout repository | Descarga el código fuente del repositorio. |
| Verify Docker environment | Verifica la disponibilidad de Docker y Docker Compose. |
| Deploy baseline service | Despliega una instancia inicial de Nginx. |
| Build Docker image | Construye la nueva imagen y la identifica con el SHA completo del commit. |
| Update Nginx service | Recrea el contenedor del servicio existente mediante Docker Compose y espera su estado saludable. |
| Validate deployment | Comprueba la respuesta HTTP, la coincidencia exacta del HTML y la referencia de la imagen ejecutada. |
| Collect logs on failure | Recopila información de diagnóstico ante errores. |
| Cleanup | Elimina los contenedores y la red temporales, incluso si falla un paso anterior. |

### Validación del pipeline

Se realizaron dos ejecuciones exitosas en GitHub Actions. La segunda se disparó automáticamente al modificar únicamente `index.html`, sin modificar el workflow.

| Validación | Primera ejecución | Segunda ejecución |
|---|---|---|
| Commit SHA (abreviado) | `4ba79df` | `07d77b5` |
| Trigger | Push inicial | Modificación de `index.html` |
| Image ID (abreviado) | `sha256:9d147f8...` | `sha256:a2e41fa...` |
| Build de imagen | Exitoso | Exitoso |
| Actualización del servicio | Exitosa | Exitosa |
| Healthcheck | Healthy | Healthy |
| Validación HTTP y contenido | Exitosa | Exitosa |
| Resultado | Success | Success |

En ambos casos, los logs registraron la recreación del contenedor (`Recreated`) y el mensaje `Deployment successfully validated.`. También se validó localmente la ejecución simultánea de dos proyectos Compose independientes, en los puertos 8081 y 8082.

### Replicar el entorno local

Requisitos: Git, Docker Engine operativo, Docker Compose v2 con soporte para `--wait` y curl. Ejecutar desde la raíz del repositorio clonado:

```bash

cd prueba-3

export APP_PORT=8081

export COMPOSE_PROJECT_NAME=craftech-nginx-demo

export IMAGE_REF="craftech-nginx:$(git rev-parse HEAD)"

# Desplegar la versión inicial.

IMAGE_REF=nginx:stable-alpine docker compose up -d --wait

# Construir y actualizar el mismo servicio.

docker build -t "$IMAGE_REF" .

docker compose up -d --wait --no-build

# Validar contenido y referencia de imagen.

curl --fail --silent --show-error "http://127.0.0.1:${APP_PORT}/" -o /tmp/craftech-index.html

diff index.html /tmp/craftech-index.html

CONTAINER_ID=$(docker compose ps -q nginx)

test "$(docker inspect --format '{{.Config.Image}}' "$CONTAINER_ID")" = "$IMAGE_REF"

docker compose ps

# Eliminar el entorno de demostración.

docker compose down

```

El puerto 8081 debe estar libre; si ya está ocupado por otro proyecto, seleccionar otro puerto en `APP_PORT`; la URL de validación utiliza esa misma variable. El acceso está limitado a localhost por defecto.

Para replicar la automatización, clonar o hacer fork del repositorio, habilitar Actions si fuera necesario, modificar únicamente `prueba-3/index.html`, hacer commit y push a una rama propia y consultar la pestaña **Actions**, workflow **Prueba 3 - Nginx CI/CD**. No se requiere configuración adicional de infraestructura.

### Justificación y limitaciones

- **GitHub Actions:** integración con el repositorio, disparadores por ruta y trazabilidad por commit, sin administrar servidores de CI.
- **Docker:** artefacto autocontenido y versionado por commit.
- **Docker Compose:** permite actualizar el servicio declarativamente, validar su salud y replicar el flujo sin la complejidad de un orquestador distribuido.

El deployment es una **demostración efímera**: se actualiza un servicio en ejecución dentro de cada runner, pero no se conserva el estado ni la imagen entre jobs. No se actualiza un servidor persistente de una ejecución a otra ni se ofrece una URL pública permanente. Si se requiere ese alcance, se debe implementar un destino de despliegue persistente como el propuesto a continuación. El tag SHA identifica el commit; una reejecución del mismo commit puede volver a generar ese tag local. La imagen base `nginx:stable-alpine` es un tag mutable, por lo que no se garantiza una reconstrucción idéntica en el tiempo.

---

## 2. Desafío adicional — Propuesta técnica AWS

**Diseño no aprovisionado ni probado en AWS.**

![Arquitectura propuesta de CI/CD en AWS](cicd-architecture.svg)

[Diagrama editable (draw.io)](cicd-architecture.drawio).

### 2.1. Ambientes diferenciados

Se propone GitHub Actions + Amazon ECR + Amazon ECS Fargate. Un repositorio privado ECR almacena las imágenes; dos ECS Services independientes (`nginx-staging` y `nginx-production`) ejecutan sus propias tareas y utilizan familias de Task Definition separadas. Para una aplicación de este tamaño pueden compartir un cluster ECS y una VPC, sin compartir contenedores ni configuración de despliegue.

| Evento | Acción propuesta |
|---|---|
| Push en rama de desarrollo con cambios en la aplicación | Build y pruebas, sin despliegue cloud. |
| Push a `main` | Construir y validar la imagen del commit si no existe, publicar en ECR y actualizar Staging. |
| Tag de release `vX.Y.Z` | Verificar que apunta a un commit de `main` previamente validado en Staging y promover exactamente ese digest a Production. Si no existe evidencia de validación, detener el release. |

El flujo de `main` considera todos los pushes para que un tag sobre un commit de documentación tampoco quede sin artefacto asociado. Las ejecuciones de despliegue se serializan por ambiente para evitar actualizaciones concurrentes. La promoción usa la versión probada y no una reconstrucción.

### 2.2. Versionado y promoción

Cada build se identifica con el SHA completo del commit; en ECR se habilitarían tags inmutables. Si un SHA ya existe, se reutiliza el artefacto y se verifica su identidad, en lugar de sobrescribirlo. Una release puede agregar un alias `v1.0.0` al mismo manifiesto, sin reconstruir la imagen. La Task Definition referencia el digest ECR (`repository@sha256:...`) para garantizar que ambos ambientes ejecuten exactamente el mismo artefacto. Se conserva una evidencia durable de la validación por SHA y digest (por ejemplo, un registro de release o un artefacto de CI con retención adecuada).

No se utiliza `latest`. Se retienen las imágenes activas y un conjunto de versiones anteriores necesarias para rollback.

### 2.3. Autenticación y permisos

GitHub Actions se autenticaría mediante OIDC y AWS STS, con credenciales temporales y `id-token: write` únicamente en los jobs AWS. Se crearían roles de publicación y deployment con permisos mínimos, restringiendo la confianza al repositorio y a la rama o GitHub Environment correspondiente. El ambiente de producción puede exigir aprobación y restringir los tags permitidos, según las capacidades del plan GitHub.

El rol CI publica en el repositorio ECR autorizado; los roles CD registran revisiones de Task Definition y actualizan únicamente el servicio permitido, con `iam:PassRole` limitado al rol ECS necesario. La Task Execution Role de ECS permite descargar las imágenes y enviar logs a CloudWatch. Nginx no necesita permisos de aplicación sobre AWS.

### 2.4. Deployment persistente

Para materializar el diseño se crearían:

1. Un repositorio ECR privado, con tags inmutables y retención de versiones.
2. Un cluster ECS Fargate y dos servicios con Task Definitions independientes (puerto 80, healthcheck HTTP, logs CloudWatch).
3. Una VPC con conectividad de salida para ECR y CloudWatch mediante NAT o endpoints correspondientes. Para acceso HTTP persistente, un ALB público con dos target groups independientes y reglas por hostname, tareas privadas y security groups restringidos al ALB. Para una prueba interna puede utilizarse acceso privado en lugar de ALB público.
4. El proveedor OIDC, roles IAM y variables de configuración del workflow.
5. Jobs de build, publicación, actualización de Staging y promoción a Production. Cada deployment registra una revisión con el digest elegido, actualiza el ECS Service, espera estabilidad y comprueba el endpoint y la versión esperada antes de registrar éxito.

Se propone rolling deployment con ECS Deployment Circuit Breaker y rollback habilitado, más healthchecks del contenedor y del target group. Una tarea por ambiente es suficiente para el ejemplo, pero no constituye alta disponibilidad. Para un entorno crítico se utilizarían al menos dos tareas por servicio distribuidas en distintas AZ.

### 2.5. Rollback

Antes de actualizar Production se registra la última revisión estable y su digest. Si ECS detecta un fallo durante el rolling deployment, el circuit breaker puede restaurar automáticamente el último deployment completado, siempre que exista uno previo. El pipeline verifica que la versión objetivo realmente quedó desplegada: que ECS vuelva a un estado estable por rollback no equivale a éxito de la release.

Si el error se detecta después de finalizar el deployment (por ejemplo, una regresión funcional), se ejecutaría un rollback manual o un workflow autorizado que actualice el servicio con la revisión estable anterior y valide nuevamente el endpoint. No se reconstruye ni se sobrescribe la imagen.

### 2.6. Decisiones y evolución

ECR desacopla build y ejecución, conserva versiones y facilita la promoción. Fargate permite ejecutar contenedores persistentes sin administrar instancias EC2 ni desplegar Kubernetes para una aplicación estática. El diseño incorpora costos de ejecución, almacenamiento, logs y eventualmente red/ALB.

Como mejoras futuras: infraestructura como código (Terraform), escaneo de vulnerabilidades, fijación de imágenes base y acciones por digest/SHA, alarmas CloudWatch, protección de releases y aislamiento de ambientes mediante cuentas AWS independientes si el contexto y el presupuesto lo permiten.

### Referencias técnicas

- [GitHub Actions — sintaxis de workflows](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax)
- [GitHub Actions — OIDC en AWS](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws)
- [Amazon ECR — inmutabilidad de tags](https://docs.aws.amazon.com/AmazonECR/latest/userguide/image-tag-mutability.html)
- [Amazon ECS — Task Execution IAM Role](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/task_execution_IAM_role.html)
- [Amazon ECS — rolling deployments](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/deployment-type-ecs.html)
- [Amazon ECS — Deployment Circuit Breaker](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/deployment-circuit-breaker.html)