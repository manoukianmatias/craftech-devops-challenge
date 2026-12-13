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

## Decisiones técnicas

| Decisión | Justificación |
|---|---|
| Imágenes base oficiales | Seleccionadas según las tecnologías, versiones y dependencias existentes, validando su compatibilidad mediante builds. |
| Python Slim | Entorno reducido y compatible con Django. |
| Multi-Stage Build | Separar la compilación de React de su ejecución. |
| Nginx | Servir contenido estático y actuar como reverse proxy. |
| Docker Compose | Centralizar la configuración y ejecución de los servicios. |
| Red interna Docker | Permitir la comunicación sin publicar puertos innecesarios. |
| Healthchecks | Verificar la disponibilidad básica de los servicios. |
| Variables de entorno | Separar la configuración de las imágenes. |
| Volumen persistente | Conservar los datos de PostgreSQL. |
| Migraciones existentes | Inicializar la base de datos sin modificar su esquema desde el código fuente. |

Durante la compilación del frontend se reemplazó la URL absoluta de la API (http://localhost:8000/api/) por una ruta relativa (/api/), sin modificar los archivos originales del repositorio.

Esta decisión permite:

- Evitar la dependencia de un hostname o dirección IP específica.

- Facilitar la portabilidad entre entornos locales, cloud y Kubernetes.

- Centralizar las solicitudes mediante Nginx como reverse proxy.

- Evitar la exposición directa del backend.

- Mantener las solicitudes bajo un mismo origen, evitando problemas de CORS entre el frontend y la API.

## Ejecución local

### Requisitos

- Docker Engine.
- Docker Compose V2 o posterior.
- Docker Buildx recomendado.

### Variables de entorno

Se utiliza el archivo `backend/.env.postgres`.

### Validar la configuración

Desde el directorio `prueba-2/`:

```bash
docker compose --env-file backend/.env.postgres config --quiet
```

### Construir y levantar los servicios

```bash
docker compose --env-file backend/.env.postgres up -d --build
```

### Acceder a la aplicación

Abrir en el navegador: [http://localhost:3000](http://localhost:3000).

### Operación

```bash
# Consultar estado
docker compose --env-file backend/.env.postgres ps

# Consultar logs
docker compose --env-file backend/.env.postgres logs -f

# Detener servicios
docker compose --env-file backend/.env.postgres down

# Iniciar servicios
docker compose --env-file backend/.env.postgres up -d
```

> No utilizar `down -v` si se desea conservar los datos de PostgreSQL.

## Validaciones realizadas

- [x] Construcción de ambas imágenes.
- [x] Django System Check.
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
| Configuración de seguridad permisiva | Revisar SECRET_KEY, DEBUG y ALLOWED_HOSTS. |

Se decidió no refactorizar la aplicación ni actualizar sus dependencias, manteniendo el alcance del desafío centrado en infraestructura y deployment.

## Deployment en AWS

🚧 **Documentación en construcción.**

## Desafío adicional — Kubernetes

🚧 **En construcción.**

Deployment sobre un cluster local utilizando Kind, contemplando Deployments, Services, Ingress, persistencia y gestión de configuración y secretos.

## Continuous Integration

🚧 **Pendiente de implementación.**

Workflow básico de GitHub Actions para validar la construcción de imágenes y la configuración de Docker Compose.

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
- **Prompts:** análisis de dependencias, selección de imágenes, Dockerfiles, Nginx, Docker Compose y troubleshooting.
- **Conceptos:** contenerización, networking, persistencia y orquestación.
- **MCP:** no se utilizaron MCP externos.

Las configuraciones fueron revisadas, ejecutadas y validadas en un entorno local.

---

[← Volver al README principal](../README.md)