# AWS Enterprise Governance & IAM Hardening via Terraform 🔐🏢

Este repositorio aborda el núcleo de la ciberseguridad en la nube: la **Gobernanza, Gestión de Identidades (IAM) y Control de Accesos**. Implementa políticas corporativas a gran escala mediante **Infraestructura como Código (IaC)**, mitigando riesgos de escalada de privilegios y accesos no autorizados.

## 📌 Componentes Estratégicos Implementados

- **Service Control Policies (SCPs):** Definición de "Guardrails" organizacionales inmutables. Configuración de una política restrictiva que impide la desactivación o borrado de entornos de auditoría (`CloudTrail` / `CloudWatch`), blindando la trazabilidad forense ante incidentes.
- **Principio de Mínimo Privilegio (PoLP):** Creación de roles segregados por funciones (Seguridad/Auditoría) utilizando políticas nativas administradas de AWS.
- **Context-Aware IAM (Seguridad Condicional):** Implementación de políticas con restricciones basadas en contexto. El rol de auditoría bloquea explícitamente cualquier acción (`Deny *`) si las peticiones API no provienen de los rangos de direcciones IP públicas autorizados por la organización.

## 🛠️ Beneficios de este Enfoque
1. **Cumplimiento Normativo:** Alineado con normativas internacionales (ISO 27001, NIST) en el control de acceso lógico.
2. **Gobernanza Centralizada:** Permite escalar la seguridad a decenas de subcuentas de AWS sin depender de auditorías manuales.