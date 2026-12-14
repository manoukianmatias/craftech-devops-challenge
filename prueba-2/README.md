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
- [x] Clonación limpia y ejecución de Docker Compose en un entorno independiente (Docker-in-Docker sobre Alpine Linux).
- [x] Creación y recreación del cluster Kind mediante `deploy.sh`, validando Pods, PVC, Ingress, registro y autenticación.

### Troubleshooting

| Hallazgo durante las pruebas | Solución aplicada |
|---|---|
| Compatibilidad de las dependencias originales de Django | Selección de Python 3.10 Slim. |
| URL fija de la API y `flush` en el entrypoint original | Reverse proxy con Nginx y ejecución de migraciones sin eliminar datos. |
| Error de importación de imágenes en Kind con Docker 29 | Exportación de imágenes mediante `docker save --platform linux/amd64` e importación del archivo TAR. |
| Incompatibilidad de `mktemp --suffix` con BusyBox | Uso de `mktemp` sin parámetros, validado recreando el cluster desde cero. |
| HTTP 404 transitorio durante la inicialización del Ingress | Reintentos HTTP y verificación posterior de respuesta 200. |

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

Deployment local mediante Kind, reutilizando las imágenes Docker existentes e incorporando Deployments, Services, Ingress, ConfigMap, Secret y almacenamiento persistente. El despliegue se automatiza mediante `deploy.sh`, sin Helm ni autoscaling.

**[Ver documentación de Kubernetes: arquitectura, requisitos, ejecución y decisiones técnicas →](kubernetes/README.md)**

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
| [Kubernetes](kubernetes/README.md) | Manifests y automatización del cluster local. |

## Uso de IA

- **Herramienta:** ChatGPT.
- **Prompts:** análisis de dependencias, selección de imágenes, Dockerfiles, Nginx, Docker Compose, troubleshooting, alternativas de deployment, manifests de Kubernetes y automatización con Bash script.
- **Conceptos:** contenerización, networking, persistencia, orquestación, Kubernetes, Ingress, configuración, secretos e Infrastructure as Code.
- **MCP:** no se utilizaron MCP externos.

La IA fue utilizada como herramienta de asistencia técnica, análisis y documentación, como así también velocidad de desarrollo. Las configuraciones implementadas fueron revisadas, ejecutadas y validadas en un entorno local.

---

[← Volver al README principal](../README.md)