# Prueba 2 — Deployment Django + React.js

![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Django](https://img.shields.io/badge/Django-092E20?style=for-the-badge&logo=django&logoColor=white)
![React](https://img.shields.io/badge/React-20232A?style=for-the-badge&logo=react&logoColor=61DAFB)
![Nginx](https://img.shields.io/badge/Nginx-009639?style=for-the-badge&logo=nginx&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Status](https://img.shields.io/badge/Status-In_Progress-orange?style=for-the-badge)

## Objetivo

Contenerizar una aplicación existente desarrollada en Django y React.js, utilizando un único Docker Compose para gestionar todos sus servicios.

Se prioriza una infraestructura sencilla, reproducible y mantenible, preservando el código fuente y las dependencias originales del proyecto.

## Arquitectura

```text
              Usuario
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
- Configurar las variables de entorno mediante el archivo `backend/.env.postgres`.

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

Esta alternativa permite reutilizar el deployment validado localmente, minimizando la complejidad inicial.

```text
              Terraform (IaC)
                     │
                     ▼
            Infraestructura AWS
                     │
           ┌─────────┴─────────┐
           │  Security Group  │
           │     Amazon EC2    │
           │     Amazon EBS    │
           └─────────┬─────────┘
                     │
               Docker Compose
                     │
           ┌─────────┼─────────┐
           │         │         │
        Frontend  Backend  PostgreSQL
```

### Infraestructura propuesta

| Componente | Configuración |
|---|---|
| Infrastructure as Code | Terraform |
| Región | `us-east-1` |
| Instancia EC2 | `t3.medium` — 2 vCPU, 4 GiB RAM |
| Sistema operativo | Ubuntu Server 24.04 LTS |
| Almacenamiento | 30 GiB EBS gp3 |
| Red | Subred pública con conectividad a Internet |
| Security Group | Puertos 22 y 3000 restringidos a IP autorizadas |
| Inicialización | EC2 User Data |
| Persistencia | Volumen Docker respaldado por EBS |

El dimensionamiento es una estimación inicial y se debe ajustar según las métricas reales de consumo.

### Procedimiento de despliegue

1. Definir mediante Terraform los recursos de infraestructura detallados anteriormente, incluyendo la configuración de User Data para instalar Docker, Docker Compose y Git.
2. Configurar un perfil autorizado de AWS para el aprovisionamiento.
3. Una vez elaborados los archivos Terraform, ejecutar:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

4. Conectarse a la instancia EC2 mediante SSH y verificar la correcta inicialización de las herramientas.
5. Clonar el repositorio, posicionarse en `prueba-2/` y configurar las variables de entorno.
6. Construir y ejecutar los servicios:

```bash
docker compose --env-file backend/.env.postgres config --quiet
docker compose --env-file backend/.env.postgres up -d --build
docker compose --env-file backend/.env.postgres ps
```

7. Acceder a `http://<EC2_PUBLIC_IP>:3000` y validar el funcionamiento de la aplicación.

Los puertos del backend y PostgreSQL permanecen sin exposición pública.

Para eliminar la infraestructura de demostración, previa revisión y respaldo de los datos necesarios:

```bash
terraform destroy
```

### Limitaciones y evolución arquitectónica

La solución inicial presenta limitaciones de disponibilidad, escalabilidad y administración, debido principalmente a la concentración de los servicios en una única instancia EC2.

Como evolución productiva, se propone adoptar servicios administrados de AWS, siguiendo los criterios establecidos en la [Prueba 1](../prueba-1/README.md).

| Solución inicial | Evolución propuesta |
|---|---|
| EC2 + Docker Compose | Amazon ECS Fargate |
| PostgreSQL en contenedor | Amazon RDS Multi-AZ |
| Construcción local de imágenes | Amazon ECR |
| Acceso directo a EC2 | Application Load Balancer + HTTPS |
| Variables de entorno locales | AWS Secrets Manager |
| Logs de Docker | Amazon CloudWatch |
| Escalabilidad manual | ECS Service Auto Scaling |
| Red interna Docker | VPC, Security Groups y ECS Service Connect |

Esta evolución permitiría mejorar la disponibilidad mediante redundancia Multi-AZ, reducir la administración de infraestructura y escalar los componentes de manera independiente.

La adopción de esta arquitectura dependerá de los requerimientos de disponibilidad, demanda y presupuesto.

> El deployment en AWS y el uso de Terraform corresponden a una propuesta de implementación. No se incluyen archivos IaC ni se aprovisionaron recursos efectivos en AWS. La aplicación fue desplegada y validada funcionalmente en un entorno local.

> Ante una evolución hacia múltiples ambientes, cuentas de AWS o componentes de infraestructura independientes, se podría incorporar Terragrunt para facilitar la reutilización de módulos Terraform, centralizar configuraciones y gestionar dependencias entre componentes, reduciendo la duplicación de código bajo el principio DRY (Don't Repeat Yourself).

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
| Terragrunt para facilitar la reutilización de módulos Terraform. |

### Estrategia de deployment

Se eligió Docker Compose por su simplicidad y capacidad de gestionar múltiples servicios mediante un único archivo declarativo.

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

Se decidió no refactorizar la aplicación ni actualizar sus dependencias, manteniendo el alcance del desafío centrado en infraestructura y deployment.

---

## Desafío adicional — Kubernetes

🚧 **En construcción.**

Deployment sobre un cluster local utilizando Kind, contemplando Deployments, Services, Ingress, persistencia y gestión de configuración y secretos.

## Continuous Integration

🚧 **Pendiente de implementación.**

Workflow básico de GitHub Actions para validar la construcción de imágenes y la configuración de Docker Compose.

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

## Uso de IA

- **Herramienta:** ChatGPT.
- **Prompts:** análisis de dependencias, selección de imágenes, Dockerfiles, Nginx, Docker Compose, troubleshooting y alternativas de deployment.
- **Conceptos:** contenerización, networking, persistencia, orquestación e Infrastructure as Code.
- **MCP:** no se utilizaron MCP externos.

La IA fue utilizada como herramienta de asistencia técnica, análisis y documentación. Las configuraciones implementadas fueron revisadas, ejecutadas y validadas en un entorno local.

---

[← Volver al README principal](../README.md)