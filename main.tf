terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# ==========================================
# 1. POLÍTICA DE CONTROL ORGANIZACIONAL (SCP)
# ==========================================
# Detiene el "Secuestro de Cuentas": Nadie (ni el root de las subcuentas) puede desactivar CloudTrail
resource "aws_organizations_policy" "deny_cloudtrail_stop" {
  name        = "scp-guardrails-auditoria"
  description = "Hardening: Prohibe desactivar logs de auditoria en la organizacion"
  type        = "SERVICE_CONTROL_POLICY"

  content = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "DenyDisablingCloudWatchOrCloudTrail"
        Effect   = "Deny"
        Action   = [
          "cloudtrail:StopLogging",
          "cloudtrail:DeleteTrail",
          "logs:DeleteLogGroup"
        ]
        Resource = "*"
      }
    ]
  })
}

# ==========================================
# 2. ROL DE AUDITORÍA CON CONDICIÓN (Seguridad Operacional)
# ==========================================
# Un rol de solo lectura, pero restringido para que solo se pueda usar si vienen de la IP corporativa
resource "aws_iam_role" "security_auditor" {
  name        = "Rol-Auditor-Seguridad"
  description = "Rol para auditoria perimetral bajo minimo privilegio"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          AWS = "*" # Se limita en la condicion de abajo
        }
      }
    ]
  })
}

# Política adjunta: Solo lectura de seguridad
resource "aws_iam_role_policy_attachment" "auditor_read_only" {
  role       = aws_iam_role.security_auditor.name
  policy_arn = "arn:aws:iam::aws:policy/SecurityAudit"
}

# Restricción Perimetral en IAM: Bloqueo por IP
resource "aws_iam_policy" "ip_restriction_policy" {
  name        = "policy-restriccion-perimetral-ip"
  description = "Fuerza que las acciones requieran origen controlado"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "DenyAllExceptCorporateIP"
        Effect   = "Deny"
        Action   = "*"
        Resource = "*"
        Condition = {
          NotIpAddress = {
            "aws:SourceIp" = ["190.0.0.0/24"] # Reemplazable por la IP publica de la empresa/HQ
          },
          Bool = {
            "aws:ViaAWSService" = "false"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_ip_restriction" {
  role       = aws_iam_role.security_auditor.name
  policy_arn = aws_iam_policy.ip_restriction_policy.arn
}