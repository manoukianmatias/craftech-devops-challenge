# Prueba 2 — Deployment Django + React.js

![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Django](https://img.shields.io/badge/Django-092E20?style=for-the-badge&logo=django&logoColor=white)
![React](https://img.shields.io/badge/React-20232A?style=for-the-badge&logo=react&logoColor=61DAFB)
![Nginx](https://img.shields.io/badge/Nginx-009639?style=for-the-badge&logo=nginx&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen?style=for-the-badge)

## Objetivo

Contenerizar una aplicación existente desarrollada en Django y React.js, utilizando un único Docker Compose para gestionar todos sus servicios.

Se prioriza una infraestructura sencilla, reproducible y mantenible, preservando el código fuente y las dependencias originales del proyecto.

## Arquitectura

```text
              Usuarios
                 │
           localhost:3000
                 │
                 ▼
         React + Nginx :80
                 │
               /api/
                 │
                 ▼
          Django :8000
                 │
                 ▼
        PostgreSQL :5432
                 │
                 ▼
         Persistent Volume
```

| Servicio | Imagen base | Puerto interno | Puerto publicado |
|---|---|---|---|
| Backend | `python:3.10-slim` | 8000 | — |
| Frontend (build) | `node:22-bookworm-slim` | — | — |
| Frontend (runtime) | `nginx:stable-alpine` | 80 | 3000 |
| Database | `postgres:12.0-alpine` | 5432 | — |

---

## 1. Ejecución local

### Requisitos

- Git.
- Docker Engine.
- Docker Compose V2 o posterior.
- Docker Buildx recomendado.

### Configuración

- Clonar el repositorio y posicionarse en el directorio `prueba-2/`.
- Configurar las variables de entorno mediante el archivo `backend/.env.postgres`. Si no existe, crearlo con la siguiente estructura:

```dotenv
DATABASE=postgres
POSTGRES_USER=craftech
POSTGRES_PASSWORD=REPLACE_WITH_PASSWORD
POSTGRES_DB=craftech
```

Utilizar credenciales propias del entorno y no versionar secretos en Git.

### Construcción y ejecución

```bash
# Validate Docker Compose configuration.
docker compose --env-file backend/.env.postgres config --quiet
# Build images and start services.
docker compose --env-file backend/.env.postgres up -d --build
# Verify service status.
docker compose --env-file backend/.env.postgres ps
```

Acceder a la aplicación desde [http://localhost:3000](http://localhost:3000).

### Operación

```bash
# Check service logs.
docker compose --env-file backend/.env.postgres logs -f
# Stop and remove containers.
docker compose --env-file backend/.env.postgres down
# Start services again.
docker compose --env-file backend/.env.postgres up -d
```

Los datos de PostgreSQL se conservan mediante un volumen persistente.

> No utilizar `down -v` si se desea conservar la información almacenada.

---

## 2. Deployment en AWS

### Propuesta de implementación en cloud AWS

Se propone desplegar la aplicación sobre Amazon EC2, utilizando Terraform como herramienta de Infrastructure as Code (IaC) para el aprovisionamiento y Docker Compose para la ejecución de los servicios.

Esta alternativa permite reutilizar el deployment validado localmente, minimizando la complejidad inicial. Por las características observadas, se considera como supuesto una aplicación de uso interno con acceso remoto desde Internet para usuarios autorizados; los requisitos de seguridad y la sensibilidad de los datos deberán confirmarse antes de su puesta en producción. Amazon Route 53 permite acceder a la aplicación mediante un dominio, sin depender de conocer la dirección IP de la instancia.

```text
                  Usuario
                     │
          Route 53 (DNS — registro A)
                     │
                 Elastic IP
                     │
               Security Group
                     │
                 Amazon EC2
                     │
               Docker Compose
               ├── Frontend (Nginx + React)
               ├── Backend (Django)
               └── PostgreSQL
                        │
                 Volumen sobre EBS
    Terraform (IaC): aprovisionamiento y DNS
```

### Infraestructura propuesta

| Componente | Configuración |
|---|---|
| Infrastructure as Code | Terraform |
| Región | `us-east-1` |
| Instancia EC2 | `t3.medium` — 2 vCPU, 4 GiB RAM |
| Sistema operativo | Ubuntu Server 24.04 LTS |
| Almacenamiento | 30 GiB EBS gp3 |
| Red | Subred pública con ruta hacia Internet Gateway |
| IP pública | Elastic IP asociada a EC2 |
| DNS | Route 53 — registro A asociado a la Elastic IP |
| Security Group | Puertos 22 y 3000 restringidos a IP autorizadas |
| Inicialización | EC2 User Data para instalar Docker, Compose y Git |
| Persistencia | Volumen Docker respaldado por EBS |

El dimensionamiento es una estimación inicial y se debe ajustar según las métricas reales de consumo. Para utilizar Route 53 se requiere un dominio propio y una zona pública correctamente delegada.

### Procedimiento de despliegue

1. Definir mediante Terraform los recursos detallados anteriormente, incluyendo la Elastic IP, el registro DNS y la configuración de User Data.

2. Configurar un perfil autorizado de AWS para el aprovisionamiento.

3. Una vez elaborados los archivos Terraform, ejecutar:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

4. Conectarse a EC2 mediante SSH y verificar la finalización de User Data.

5. Clonar el repositorio, posicionarse en `prueba-2/` y configurar las variables de entorno.

6. Construir y ejecutar los servicios:

```bash
docker compose --env-file backend/.env.postgres config --quiet
docker compose --env-file backend/.env.postgres up -d --build
docker compose --env-file backend/.env.postgres ps
```

7. Verificar la resolución DNS y acceder a `http://app.dominio.com:3000`, utilizando el dominio configurado en Route 53. Validar el registro, la autenticación y la persistencia de datos.

Los puertos del backend y PostgreSQL permanecen sin exposición pública. El acceso HTTP por el puerto 3000 se limita a una demostración controlada, con IP autorizadas y credenciales y datos de prueba. Para un uso interno real con acceso desde Internet se requiere HTTPS, autenticación y autorización de usuarios, y revisar el registro público de cuentas. Si las IP de los usuarios son variables, se deberá evaluar acceso mediante VPN o un mecanismo de acceso basado en identidad. Route 53 resuelve nombres DNS, pero no gestiona puertos ni terminación TLS.

Para eliminar la infraestructura de demostración, previa revisión y respaldo de los datos necesarios:

```bash
terraform destroy
```

### Limitaciones y evolución arquitectónica

La solución inicial presenta limitaciones de disponibilidad, escalabilidad y administración, debido principalmente a la concentración de los servicios en una única instancia EC2.

Como evolución productiva, se propone adoptar servicios administrados de AWS, siguiendo los criterios establecidos en la [Prueba 1](../prueba-1/README.md).

```text
                  Usuario
                     │
           Route 53 (A — Alias)
                     │
            ALB + HTTPS (ACM) ← AWS WAF
                     │
          ECS Fargate (Multi-AZ)
          ├── Frontend (Nginx + React)
          └── Backend (Django)
                     │
           Amazon RDS Multi-AZ
```

| Solución inicial | Evolución propuesta |
|---|---|
| EC2 + Docker Compose | Amazon ECS Fargate |
| PostgreSQL en contenedor | Amazon RDS Multi-AZ |
| Construcción local de imágenes | Amazon ECR |
| Elastic IP y acceso directo a EC2 | Application Load Balancer |
| Route 53 — registro A | Route 53 — registro A Alias hacia ALB |
| Acceso HTTP | HTTPS mediante ALB y AWS Certificate Manager (ACM) |
| Security Group con IP autorizadas | Security Groups + AWS WAF asociado al ALB |
| Variables de entorno locales | AWS Secrets Manager |
| Logs de Docker | Amazon CloudWatch |
| Escalabilidad manual | ECS Service Auto Scaling |
| Red interna Docker | VPC, Security Groups y ECS Service Connect |
| Terraform | Terraform + Terragrunt (según complejidad) |

Route 53 apuntaría al ALB y no directamente a las IP de las tareas Fargate, que pueden cambiar durante el escalado o la recreación de contenedores. El ALB terminaría HTTPS mediante ACM y distribuiría las solicitudes hacia las tareas del frontend. Nginx mantendría el reverse proxy hacia Django, adaptando la resolución interna mediante ECS Service Connect.

Para el acceso desde Internet se propone asociar AWS WAF al ALB, utilizando reglas administradas para mitigar amenazas como SQL Injection y XSS, junto con reglas de rate limiting para limitar abusos. WAF complementa la autenticación, autorización y seguridad de la aplicación; no las reemplaza. No se incorpora a la demostración inicial porque no puede asociarse directamente a EC2 o a su Elastic IP. Su configuración deberá ajustarse al tráfico esperado y a los requerimientos de seguridad.

Esta evolución permitiría mejorar la disponibilidad mediante redundancia Multi-AZ, reducir la administración de infraestructura y escalar los componentes de manera independiente. Su adopción dependerá de los requerimientos de disponibilidad, demanda y presupuesto.

Ante una evolución hacia múltiples ambientes, cuentas de AWS o componentes independientes, se podría incorporar Terragrunt para reutilizar módulos Terraform, centralizar configuraciones y gestionar dependencias, reduciendo la duplicación bajo el principio DRY (Don't Repeat Yourself).

> El deployment en AWS y el uso de Terraform corresponden a una propuesta de implementación. No se incluyen archivos IaC ni se aprovisionaron recursos efectivos en AWS. La aplicación fue desplegada y validada funcionalmente en un entorno local.

---

## 3. Justificación de las decisiones tomadas

Se realizó un relevamiento inicial de la aplicación, identificando las tecnologías, dependencias, versiones y mecanismos de comunicación entre servicios.

A partir de este análisis, se seleccionaron imágenes oficiales de Docker, validando su compatibilidad mediante la construcción y ejecución de los contenedores.

### Decisiones técnicas

| Decisión | Justificación |
|---|---|
| Imágenes oficiales | Priorizar una procedencia confiable y compatibilidad con las tecnologías existentes. |
| Python 3.10 Slim | Entorno reducido y compatible con las dependencias originales de Django. |
| Node.js 22 Bookworm Slim | Versión LTS cuya compatibilidad fue validada durante la compilación. |
| PostgreSQL 12 | Preservar la versión utilizada en el deployment original. |
| Multi-Stage Build | Separar la compilación de React de su ejecución, reduciendo el tamaño de la imagen final. |
| `npm ci` | Respetar las dependencias definidas en el lockfile original. |
| Nginx | Servir contenido estático y actuar como reverse proxy. |
| Docker Compose | Centralizar la configuración y ejecución de los servicios. |
| `.dockerignore` | Excluir archivos innecesarios y sensibles de las imágenes. |
| Red interna Docker | Permitir la comunicación sin publicar puertos innecesarios. |
| Healthchecks | Verificar la disponibilidad básica de los servicios durante el arranque. |
| Variables de entorno | Separar la configuración de las imágenes. |
| Volumen persistente | Conservar los datos de PostgreSQL. |
| Migraciones existentes | Inicializar el esquema sin generar nuevas migraciones. |
| Terraform (propuesto) | Automatizar y versionar el aprovisionamiento de infraestructura en AWS. |
| Route 53 y Elastic IP (propuestos) | Proporcionar acceso mediante un dominio y mantener una dirección pública estable para EC2. |
| AWS WAF (evolución propuesta) | Mitigar amenazas HTTP de capa 7 y abuso de solicitudes en el acceso desde Internet. |
| Terragrunt (evolución propuesta) | Reutilizar módulos y gestionar configuraciones y dependencias en múltiples ambientes. |

### Estrategia de deployment

Se eligió Docker Compose por su simplicidad y capacidad de gestionar múltiples servicios mediante un único archivo declarativo.

No se utilizó Supervisor, dado que cada contenedor dispone de su propio proceso principal y Docker administra su ciclo de vida de manera independiente.

Las migraciones existentes y el inicio de Django se gestionan desde Docker Compose, evitando scripts adicionales y operaciones destructivas presentes en el entrypoint original.

### Comunicación entre servicios

Durante la compilación del frontend se reemplaza la URL absoluta de la API (`http://localhost:8000/api/`) por una ruta relativa (`/api/`), sin modificar los archivos originales del repositorio.

Esta decisión permite:

- Evitar la dependencia de un hostname o dirección IP específica.
- Facilitar la portabilidad entre entornos locales, cloud y Kubernetes.
- Centralizar las solicitudes mediante Nginx como reverse proxy.
- Evitar la exposición directa del backend.
- Mantener las solicitudes bajo un mismo origen, evitando problemas de CORS.

---

## Validaciones realizadas

- [x] Construcción de ambas imágenes.
- [x] Django System Check.
- [x] Validación de Docker Compose.
- [x] Inicialización de PostgreSQL.
- [x] Aplicación de migraciones.
- [x] Healthchecks.
- [x] Comunicación entre frontend, backend y base de datos.
- [x] Registro e inicio de sesión.
- [x] Persistencia de usuarios tras recrear los contenedores.

## Hallazgos y recomendaciones

| Hallazgo | Recomendación para producción |
|---|---|
| Django `runserver` | Evaluar Gunicorn u otro servidor WSGI. |
| Dependencias antiguas | Revisar compatibilidad y vulnerabilidades. |
| PostgreSQL 12 fuera de soporte | Actualizar a una versión mantenida. |
| `flush` en el entrypoint original | Evitar operaciones destructivas durante el arranque. |
| URL de API hardcodeada | Externalizar la configuración. |
| Configuración de seguridad permisiva | Revisar `SECRET_KEY`, `DEBUG` y `ALLOWED_HOSTS`. |
| Persistencia local | Implementar backups y mecanismos de recuperación. |
| Acceso HTTP | Incorporar HTTPS para entornos productivos. |
| Exposición externa de una aplicación de uso interno (supuesto) | Restringir el acceso a usuarios autorizados, revisar el registro de cuentas e incorporar WAF al ALB en la evolución productiva. |

Se decidió no refactorizar la aplicación ni actualizar sus dependencias, manteniendo el alcance del desafío centrado en infraestructura y deployment.

---

## Desafío adicional — Kubernetes

✅ **Implementado y validado.**

Se desplegó la misma aplicación en un cluster local Kind con un único nodo, reutilizando los Dockerfiles y la configuración Nginx del deployment original, sin Helm ni autoscaling.

### Arquitectura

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

### Requisitos y ejecución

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

### Operación

```bash
# Check application resources.
kubectl --context kind-craftech get deployments,pods,services,ingress,pvc -n craftech

# Check backend logs.
kubectl --context kind-craftech logs deployment/backend -n craftech

# Delete the local cluster.
kind delete cluster --name craftech
```

> Eliminar el cluster implica perder sus datos locales de PostgreSQL. El volumen de Docker Compose es independiente.

### Organización y justificación de los manifests

| Archivo | Función y justificación |
|---|---|
| [`kind-config.yaml`](kubernetes/kind-config.yaml) | Cluster de un nodo con Kubernetes v1.34.0 y mapeo de puertos limitado a localhost. |
| [`namespace.yaml`](kubernetes/namespace.yaml) | Agrupación lógica de los recursos de la aplicación. |
| [`configmap.yaml`](kubernetes/configmap.yaml) | Configuración no sensible, independiente de las imágenes. |
| [`postgres.yaml`](kubernetes/postgres.yaml) | Deployment de una réplica, estrategia Recreate, Service interno y PVC de 1 GiB. |
| [`backend.yaml`](kubernetes/backend.yaml) | Deployment y Service interno de Django, migraciones al inicio y readiness probe. |
| [`frontend.yaml`](kubernetes/frontend.yaml) | Deployment y Service interno de React + Nginx, con readiness probe HTTP. |
| [`ingress-controller.yaml`](kubernetes/ingress-controller.yaml) | Traefik, permisos RBAC, IngressClass y Service NodePort. |
| [`ingress.yaml`](kubernetes/ingress.yaml) | Regla de acceso HTTP hacia el Service del frontend. |
| [`deploy.sh`](kubernetes/deploy.sh) | Automatización de la instalación, orden de despliegue y validación HTTP. |

Los manifests se agrupan por servicio para facilitar su lectura y mantenimiento. Los tres Services de aplicación son de tipo ClusterIP; únicamente Traefik recibe tráfico desde el host mediante NodePort. El Ingress define las reglas y Traefik las ejecuta. Nginx conserva el reverse proxy hacia Django, utilizando el DNS interno de Kubernetes.

Se eligió un único nodo y una réplica por componente para reducir el consumo de recursos del laboratorio. El PVC utiliza la StorageClass `standard` de Kind y conserva los datos ante la recreación del Pod, no ante la eliminación del cluster. En producción se evaluaría un StatefulSet o una base de datos administrada.

### Variables de entorno y secretos

El ConfigMap contiene los parámetros no sensibles (motor, host, puerto y nombre de la base de datos). El Secret `craftech-secret` se genera desde el script con credenciales exclusivas de demostración y se conserva en ejecuciones posteriores. Django referencia las mismas credenciales mediante `secretKeyRef`, sin duplicar valores.

En un entorno real se utilizarían credenciales específicas por ambiente, AWS Secrets Manager integrado mediante External Secrets Operator o Secrets Store CSI Driver, controles RBAC de mínimo privilegio y cifrado en reposo. Base64 no constituye cifrado. También se externalizaría `SECRET_KEY` y se revisarían `DEBUG` y `ALLOWED_HOSTS` antes de exponer la aplicación.

### Validaciones realizadas

- [x] Creación del cluster y disponibilidad de los componentes.
- [x] Construcción e importación de imágenes (archivo TAR específico para `linux/amd64` como solución al problema de importación observado con Docker 29).
- [x] Deployments, Services, ConfigMap, Secret y PVC.
- [x] Migraciones y readiness probes de la aplicación.
- [x] Acceso mediante Ingress y respuesta HTTP 200.
- [x] Recreación automática del Pod de PostgreSQL y conservación del mismo volumen persistente.
- [x] Ejecución del script sobre el cluster existente y despliegue desde cero, con funcionamiento de la aplicación confirmado.

La solución valida recuperación de Pods y persistencia local, no alta disponibilidad ni recuperación ante la pérdida del nodo. El script no fuerza la actualización de Pods existentes cuando se reconstruyen imágenes con el mismo tag.

---

## Entregables

| Archivo | Descripción |
|---|---|
| [Backend Dockerfile](backend/Dockerfile) | Contenerización de Django. |
| [Frontend Dockerfile](frontend/Dockerfile) | Multi-Stage Build de React. |
| [Nginx Configuration](frontend/nginx.conf) | Servidor web y reverse proxy. |
| [Backend Dockerignore](backend/.dockerignore) | Exclusiones del backend. |
| [Frontend Dockerignore](frontend/.dockerignore) | Exclusiones del frontend. |
| [Docker Compose](docker-compose.yml) | Orquestación de servicios. |
| [Kubernetes](kubernetes/) | Manifests y automatización del cluster local. |

## Uso de IA

- **Herramienta:** ChatGPT.
- **Prompts:** análisis de dependencias, selección de imágenes, Dockerfiles, Nginx, Docker Compose, troubleshooting, alternativas de deployment, manifests de Kubernetes y automatización con Bash script.
- **Conceptos:** contenerización, networking, persistencia, orquestación, Kubernetes, Ingress, configuración, secretos e Infrastructure as Code.
- **MCP:** no se utilizaron MCP externos.

La IA fue utilizada como herramienta de asistencia técnica, análisis y documentación, como así también velocidad de desarrollo. Las configuraciones implementadas fueron revisadas, ejecutadas y validadas en un entorno local.

---

[← Volver al README principal](../README.md)