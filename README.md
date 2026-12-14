# Craftech | DevOps Technical Challenge

![AWS](https://img.shields.io/badge/AWS-232F3E?style=for-the-badge&logo=amazonwebservices&logoColor=white) ![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white) ![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white) ![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white) ![Nginx](https://img.shields.io/badge/Nginx-009639?style=for-the-badge&logo=nginx&logoColor=white) ![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white) ![React](https://img.shields.io/badge/React-20232A?style=for-the-badge&logo=react&logoColor=white) ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)

## 🎯 Objetivo

Repositorio correspondiente a la evaluación técnica de DevOps de Craftech, orientada al diseño, implementación y operación de infraestructura, priorizando la seguridad, disponibilidad, escalabilidad, optimización de costos y simplicidad operativa.

Las soluciones fueron desarrolladas considerando tanto los requisitos de cada consigna como sus posibles escenarios de evolución hacia ambientes productivos.

## 📋 Pruebas

| Prueba                  | Descripción                                        | Estado                         |
| ----------------------- | -------------------------------------------------- | ------------------------------ |
| [Prueba 1](./prueba-1/) | AWS Network Architecture + Cost Analysis           | 🟢 Completada                  |
| [Prueba 2](./prueba-2/) | Deployment Django + React.js — Docker & Kubernetes | 🟢 Completada                  |
| [Prueba 3](./prueba-3/) | CI/CD — GitHub Actions & Docker Compose            | 🟢

Cada directorio contiene sus respectivos entregables, documentación, justificaciones y desafíos adicionales.

## 🧭 Alcance de las soluciones

| Prueba   | Consigna principal                         | Desafío adicional                                                 |
| -------- | ------------------------------------------ | ----------------------------------------------------------------- |
| Prueba 1 | Diseño de arquitectura AWS                 | Estimación de costos y análisis de trade-offs                     |
| Prueba 2 | Dockerización y validación funcional       | Deployment automatizado sobre Kubernetes local mediante Kind      |
| Prueba 3 | Pipeline CI/CD funcional en GitHub Actions | Diseño de deployment multiambiente sobre Amazon ECR y ECS Fargate |

Las arquitecturas cloud propuestas corresponden a diseños técnicos. No se aprovisionaron recursos en AWS.

Los deployments locales de Docker Compose y Kubernetes, así como el pipeline de GitHub Actions, fueron ejecutados y validados funcionalmente. El deployment de la Prueba 3 se realiza dentro de un runner efímero, sin persistencia entre ejecuciones.

---

## 🤖 Uso de inteligencia artificial

### 🛠️ Herramientas utilizadas

Durante el desarrollo de la evaluación se utilizó ChatGPT (OpenAI + Codex) como herramienta de asistencia para el análisis técnico, evaluación de alternativas, generación de configuraciones, troubleshooting y documentación.

El desarrollo se realizó mediante un proceso iterativo, revisando las propuestas generadas, evaluando su aplicabilidad y ajustándolas según los requisitos de cada prueba.

### 🔄 Metodología de trabajo

La metodología utilizada consistió en:

1. Analizar los requisitos y restricciones de cada consigna.
2. Evaluar alternativas técnicas y arquitectónicas.
3. Seleccionar las soluciones considerando complejidad, costos, seguridad y mantenibilidad.
4. Utilizar IA como asistencia para generar configuraciones, comandos, diagramas, templates y documentación.
5. Revisar y comprender los componentes propuestos antes de incorporarlos.
6. Ejecutar las pruebas funcionales y analizar los resultados.
7. Corregir inconsistencias y documentar las decisiones y limitaciones.

Las recomendaciones de la IA fueron utilizadas como punto de partida, sujetas a revisión, modificaciones y validaciones durante el desarrollo.

### 💬 Síntesis de los prompts utilizados

Los prompts fueron principalmente iterativos y orientados a resolver problemas concretos de cada prueba.

### 💬 Síntesis de los prompts utilizados

Las consultas realizadas a ChatGPT estuvieron orientadas principalmente a contrastar alternativas técnicas, resolver dudas puntuales, asistir en la elaboración de configuraciones y mejorar la documentación.

A continuación, se presenta una síntesis de las principales consultas realizadas durante cada prueba.

#### ☁️ Prueba 1 — Arquitectura AWS

| Consulta | Objetivo |
|---|---|
| Revisar parámetros de AWS Pricing Calculator y escenarios alternativos. | Analizar costos y trade-offs. |

#### 🐳 Prueba 2 — Docker y Kubernetes

| Consulta | Objetivo |
|---|---|
| Revisar la compatibilidad de imágenes base y configuraciones de Docker. | Validar las decisiones de containerización. |
| Asistir en la elaboración de manifests y automatización del deployment en Kind. | Facilitar la replicación del entorno. |
| Analizar errores detectados durante las pruebas de despliegue. | Resolver inconvenientes técnicos puntuales. |

#### 🚀 Prueba 3 — CI/CD

| Consulta | Objetivo |
|---|---|
| Evaluar alternativas para implementar un pipeline con GitHub Actions. | Seleccionar una solución sencilla y funcional. |
| Revisar la configuración del workflow y sus mecanismos de validación. | Verificar el funcionamiento del pipeline en conjunto. |
| Contrastar estrategias de versionado, promoción y rollback en AWS. | Complementar el diseño del desafío adicional. |

Las propuestas y configuraciones obtenidas fueron revisadas, ajustadas y validadas durante el desarrollo. La selección final de tecnologías, las decisiones de arquitectura y la ejecución de las pruebas estuvieron bajo mi responsabilidad.

### 🔌 MCPs

No se utilizaron integraciones MCP para operar directamente sobre infraestructura AWS, ejecutar deployments o modificar el repositorio. Las operaciones sobre estos entornos fueron realizadas manualmente mediante las herramientas correspondientes.

### 🧩 Conceptos técnicos aplicados

| Área                  | Conceptos                                                                                                    |
| --------------------- | ------------------------------------------------------------------------------------------------------------ |
| Cloud Architecture    | Alta disponibilidad, Multi-AZ, escalabilidad horizontal, servicios administrados y arquitectura distribuida. |
| Networking            | VPC, subredes públicas y privadas, routing, Security Groups, NAT Gateway y VPC Endpoints.                    |
| Seguridad             | IAM, mínimo privilegio, gestión de secretos y autenticación mediante OIDC.                                   |
| Sistemas distribuidos | Desacoplamiento, procesamiento asíncrono, SQS, Dead Letter Queues y resiliencia.                             |
| FinOps                | Dimensionamiento, estimación de costos, optimización y análisis de trade-offs.                               |
| Docker                | Containerización, imágenes base, multi-stage builds, networking, persistencia y healthchecks.                |
| Kubernetes            | Deployments, Services, Ingress, ConfigMaps, Secrets, PVC y readiness probes.                                 |
| CI/CD                 | Workflows, triggers, runners, versionado de artefactos y validación automatizada.                            |
| Release Management    | Build Once, Deploy Many, promoción de imágenes, separación de ambientes y rollback.                          |

### ⚙️ Decisiones técnicas y criterio aplicado

Durante el desarrollo se evaluaron diferentes alternativas, priorizando soluciones proporcionales a los requisitos de la evaluación.

Entre las principales decisiones se destacan:

- Selección de ECS Fargate frente a alternativas basadas en EC2 y EKS, priorizando servicios administrados y simplicidad operativa.
- Distribución de los componentes de red en múltiples zonas de disponibilidad.
- Utilización de SQS y workers independientes para desacoplar el consumo de servicios externos.
- Revisión de los parámetros de AWS Pricing Calculator y evaluación de escenarios de optimización.
- Conservación de la estructura original de la aplicación Django y React, evitando modificaciones funcionales innecesarias.
- Utilización de Docker Compose para simplificar el deployment y Kind para validar la alternativa Kubernetes.
- Selección de GitHub-hosted Runners para evitar dependencias de infraestructura personal.
- Separación entre la implementación funcional del pipeline y el diseño de su evolución hacia un ambiente cloud persistente.
- Utilización de identificadores basados en commits y propuesta de promoción de imágenes mediante digest.
- Exclusión de herramientas y componentes cuya complejidad no resultaba necesaria para satisfacer las consignas.

### ✅ Validaciones realizadas

| Prueba   | Validaciones                                                                                                                                                                                               |
| -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Prueba 1 | Revisión de arquitectura, conectividad, disponibilidad, servicios seleccionados, parámetros de dimensionamiento y estimaciones de costos.                                                                  |
| Prueba 2 | Construcción de imágenes, ejecución de Docker Compose, funcionamiento del frontend y backend, autenticación, persistencia de datos y despliegue automatizado sobre Kubernetes.                             |
| Prueba 3 | Ejecución de GitHub Actions, detección automática de cambios en index.html, construcción de imágenes versionadas, actualización de contenedores, healthchecks y comparación del contenido HTTP desplegado. |

---

<p align="center"><strong>DevOps Technical Assessment · Craftech</strong></p>