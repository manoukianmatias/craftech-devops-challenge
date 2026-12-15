# Prueba 1 — AWS Network Architecture

![AWS](https://img.shields.io/badge/AWS-232F3E?style=for-the-badge&logo=amazonwebservices&logoColor=white)
![Status](https://img.shields.io/badge/Status-Completed-success?style=for-the-badge)

## Objetivo

Diseñar una arquitectura distribuida sobre AWS capaz de soportar cargas variables, priorizando alta disponibilidad, escalabilidad, seguridad, resiliencia y optimización de costos.

## Arquitectura

![Network Architecture](network-architecture-draw.svg)

La infraestructura se distribuye en dos Availability Zones y utiliza servicios administrados de AWS para reducir la complejidad operativa.

| Servicio | Función |
|---|---|
| VPC | Segmentación y aislamiento de red. |
| CloudFront | Distribución de contenido y optimización de latencia. |
| ALB | Distribución del tráfico. |
| ECS Fargate | Ejecución de frontend, backend y workers. |
| RDS Multi-AZ | Base de datos relacional. |
| DynamoDB | Base de datos no relacional. |
| SQS + DLQ | Procesamiento asíncrono y gestión de errores. |
| NAT Gateway | Conectividad saliente. |
| Secrets Manager | Gestión de secretos. |
| CloudWatch | Monitoreo y observabilidad. |
| IAM | Gestión de permisos. |

## Funcionamiento

- El tráfico ingresa mediante CloudFront y Application Load Balancer.
- Frontend y backend se ejecutan sobre ECS Fargate en subredes privadas, con escalabilidad independiente.
- El backend se comunica con RDS y DynamoDB según las necesidades de persistencia.
- La integración con microservicios externos se realiza mediante SQS y workers independientes, permitiendo desacoplar solicitudes y gestionar errores.
- La seguridad se establece mediante segmentación de red, Security Groups, IAM Roles y Secrets Manager.
- CloudWatch centraliza las métricas y logs de infraestructura.

## Decisiones técnicas

- **ECS Fargate:** reducir la administración de servidores.
- **Multi-AZ:** mejorar la disponibilidad de los servicios.
- **Subredes privadas:** minimizar la exposición a Internet.
- **SQS y workers:** desacoplar servicios y mejorar la resiliencia.
- **VPC Endpoint:** acceder a DynamoDB sin utilizar NAT Gateway.
- **Auto Scaling:** adaptar los recursos a la demanda.
- **CloudFront** almacenaría en caché los archivos estáticos del frontend. Para las solicitudes a `/api/*`, se deshabilitaría la caché, se permitirían los métodos HTTP necesarios y se reenviarían al origen los encabezados de autenticación, como `Authorization`.
- **SQS** supongo que las operaciones con los dos microservicios externos admiten procesamiento asíncrono. Si el backend necesita una respuesta inmediata para alguna operación, se evaluaría una llamada síncrona con tiempos de espera definidos, reintentos limitados para operaciones idempotentes y un *circuit breaker*.

## Desafío adicional — Cost Optimization

Se realizó una estimación mensual mediante AWS Pricing Calculator, contemplando:

- Dimensionamiento y costos por servicio.
- Distribución del presupuesto.
- Reducción presupuestaria del 30%.
- Duplicación del tráfico.
- Trade-offs entre disponibilidad, rendimiento y costos.

## Entregables

| Archivo | Descripción |
|---|---|
| [Network Architecture](network-architecture-draw.svg) | Diagrama de infraestructura. |
| [Architecture Description](network-architecture-description.pdf) | Descripción y justificación técnica. |
| [Bonus Challenge](bonus-challenge.pdf) | Análisis de costos y escenarios alternativos. |
| [AWS Pricing Estimate](aws-pricing-estimate.pdf) | Estimación mediante AWS Pricing Calculator. |

## Uso de IA

- **Herramienta:** ChatGPT / Codex.
- **Prompts:** análisis de alternativas de costos, generación de plantillas para el diagrama, elaboración y revisión de documentación.
- **Conceptos:** arquitectura distribuida, seguridad, escalabilidad y resiliencia.
- **MCP:** no se utilizaron MCP externos.

Las decisiones arquitectónicas fueron evaluadas considerando los requerimientos técnicos y económicos de la prueba.

---

[← Volver al README principal](../README.md)