# Craftech | DevOps Technical Challenge

![AWS](https://img.shields.io/badge/AWS-232F3E?style=for-the-badge&logo=amazonwebservices&logoColor=white) ![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white) ![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white) ![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white) ![Nginx](https://img.shields.io/badge/Nginx-009639?style=for-the-badge&logo=nginx&logoColor=white) ![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white) ![React](https://img.shields.io/badge/React-20232A?style=for-the-badge&logo=react&logoColor=white) ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)

Este repositorio reúne las tres pruebas de DevOps de Craftech y sus desafíos adicionales.

## 📋 Pruebas y entregables

Cada prueba tiene su propio **README** con el detalle de la solución y las decisiones técnicas.

| Prueba | Consigna principal | Desafío adicional |
|---|---|---|
| [Prueba&nbsp;1](./prueba-1/README.md) | [Diagrama de red en AWS](./prueba-1/network-architecture-draw.svg) · [Justificación](./prueba-1/network-architecture-description.pdf) | [Costos](./prueba-1/aws-pricing-estimate.pdf) · [Escenarios alternativos](./prueba-1/bonus-challenge.pdf) |
| [Prueba&nbsp;2](./prueba-2/README.md) | [Django y React con Docker Compose](./prueba-2/README.md#1-ejecución-local) · [Plan para EC2](./prueba-2/README.md#2-deployment-en-aws) | [Kubernetes local con Kind](./prueba-2/kubernetes/) |
| [Prueba&nbsp;3](./prueba-3/README.md) | [CI/CD de Nginx con GitHub Actions](./.github/workflows/prueba-3-cicd.yml) | [Diseño multiambiente](./prueba-3/cicd-architecture.svg) · [Rollback](./prueba-3/README.md#25-rollback) |

## 🔎 Decisiones y validaciones

### 1. Disponibilidad y costos en AWS

El diseño distribuye las tareas de ECS Fargate en dos zonas de disponibilidad. Elegí RDS PostgreSQL Multi-AZ para los datos relacionales y DynamoDB para los no relacionales. Para que una falla en un microservicio externo no bloquee al otro, propuse una cola SQS y un grupo de workers independientes por integración.

Además, realicé el desafío adicional utilizando AWS Pricing Calculator. Revisé qué componentes ajustaría con un 30 % menos de presupuesto y cómo respondería al doble de tráfico.

### 2. Despliegue de Django y React

Configuré Nginx para servir React y reenviar las solicitudes de `/api/` a Django. Así, el navegador usa un único origen y Docker Compose solo publica el puerto del frontend.

El script de arranque original incluía `flush`, que borra los datos. Opté por aplicar solo las migraciones existentes. Verifiqué el registro, el inicio de sesión y la persistencia de usuarios al recrear los contenedores. En Kind también comprobé el acceso por Ingress y la conservación del volumen al recrear el Pod de PostgreSQL.

### 3. Actualización de Nginx

Comprobé que un cambio en `index.html` basta para activar el pipeline. Cada ejecución construye la imagen, la etiqueta con el SHA del commit, actualiza el contenedor y compara el HTML servido con el archivo del repositorio. El servicio corre en un **runner efímero** de GitHub y se elimina al finalizar el job.

Para el despliegue persistente en AWS, propuse usar el digest para que producción reciba la misma imagen validada en staging y conservar la revisión estable anterior para posibles reversiones.

## 🤖 Uso de inteligencia artificial

Usé **ChatGPT y Codex (OpenAI)** para comparar alternativas, preparar configuraciones, investigar errores y revisar archivos del repositorio. También usé Codex para corregir el HTML y editar la documentación. No utilicé integraciones MCP externas para modificar el repositorio, ejecutar despliegues ni operar en AWS.

### Síntesis de los prompts y conceptos aplicados

| Prueba | Qué consulté | Conceptos aplicados |
|---|---|---|
| Arquitectura en AWS | Revisar los parámetros de AWS Pricing Calculator, comparar costos y preparar una plantilla para el diagrama. | Alta disponibilidad y costos. |
| Django y React | Revisar las imágenes base, configurar Nginx, preparar los manifiestos y resolver errores de importación de imágenes en Kind. | Compilación en varias etapas, proxy inverso, persistencia y orquestación. |
| CI/CD con Nginx | Revisar los disparadores y las validaciones del workflow. Comparar estrategias de promoción y rollback en AWS. | Versionado por SHA, promoción por digest y autenticación mediante OIDC en el diseño para AWS. |

Revisé las propuestas y elegí las soluciones según el alcance de cada prueba.