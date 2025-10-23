# Guía rápida: configurar GitHub para lanzar el workflow de Terraform EKS (backend S3 sin DynamoDB)

Este documento cubre **todo lo necesario en GitHub y AWS** para poder ejecutar el workflow `.github/workflows/terraform-eks.yml` vía **`workflow_dispatch`** (Run workflow). Incluye OIDC (sin access keys), secretos, environments, y permisos mínimos.

---

## 1) Prerrequisitos en tu repo

- Estructura (ejemplo):
  ```
  infra/eks/
    main.tf
    providers.tf
    variables.tf
    outputs.tf
    env/
      pre.tfvars
      pro-a.tfvars
  .github/workflows/terraform-eks.yml
  ```
- El workflow ya debe estar en la rama por defecto (normalmente `main` o `master`).

---

## 2) Configurar OIDC entre GitHub y AWS (sin Access Keys)

> Objetivo: permitir que GitHub asuma un **IAM Role** en tu cuenta AWS usando **OpenID Connect**.

### 2.1 Crear el proveedor OIDC (si no existe)

**Consola AWS** → IAM → *Identity providers* → **Add provider**  
- Provider type: **OpenID Connect**
- Provider URL: `https://token.actions.githubusercontent.com`
- Audience: `sts.amazonaws.com`

> (Si ya aparece `token.actions.githubusercontent.com`, puedes reutilizarlo).

### 2.2 Crear el IAM Role para GitHub Actions (trust OIDC)

**Consola AWS** → IAM → Roles → **Create role**  
- Trusted entity: **Web identity** → Provider: `token.actions.githubusercontent.com`
- Audience: `sts.amazonaws.com`
- Nombre del role (ej.): `GitHubActions-Terraform-EKS`

**Trust policy** (ajústala a tu repo y organización):
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "GitHubOIDCTrust",
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::<ACCOUNT_ID>:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        },
        "StringLike": {
          "token.actions.githubusercontent.com:sub": [
            "repo:<ORG_OR_USER>/<REPO>:ref:refs/heads/*",
            "repo:<ORG_OR_USER>/<REPO>:pull_request",
            "repo:<ORG_OR_USER>/<REPO>:ref:refs/tags/*"
          ]
        }
      }
    }
  ]
}
```

> **Consejo de seguridad**: si sólo ejecutarás desde `main`, puedes estrechar a `ref:refs/heads/main`.

### 2.3 Políticas del Role (permisos)

Para **PoC** puedes adjuntar `AdministratorAccess`. Para **mínimos recomendados**, crea una política que incluya:
- **S3** (lectura/escritura del state): `s3:GetObject`, `s3:PutObject`, `s3:ListBucket`, `s3:DeleteObject` en tu bucket de state.
- **EKS**: `eks:*` mínimo para crear/actualizar clúster y nodegroups.
- **EC2/VPC/IAM/ELB/Autoscaling/CloudWatch/Logs** según tus recursos.

**Ejemplo sólo para state S3:**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    { "Effect": "Allow", "Action": ["s3:ListBucket"], "Resource": "arn:aws:s3:::<TF_BACKEND_BUCKET>" },
    { "Effect": "Allow", "Action": ["s3:GetObject","s3:PutObject","s3:DeleteObject"], "Resource": "arn:aws:s3:::<TF_BACKEND_BUCKET>/<TF_BACKEND_KEY_PREFIX>/*" }
  ]
}
```

---

## 3) Configurar Secrets en GitHub

En tu repo: **Settings → Secrets and variables → Actions → New repository secret**

Crea:

- `AWS_ROLE_ARN` → ARN del role creado.
- `TF_BACKEND_BUCKET` → nombre del bucket S3 del estado.
- `TF_BACKEND_KEY_PREFIX` → prefijo de las keys (ej. `eks`).

> **Variables sensibles** de Terraform (si las hay) puedes pasarlas como **`TF_VAR_*`**.

---

## 4) Ajustar permisos del workflow en GitHub

Repo → **Settings → Actions → General**
- **Workflow permissions**: `Read and write permissions`
- **Allow GitHub Actions to create and approve pull requests**: si lo necesitas

El YAML incluye:
```yaml
permissions:
  id-token: write
  contents: read
  pull-requests: write
```

---

## 5) Crear Environments

Repo → **Settings → Environments**
- `staging`: para `plan`
- `production`: para `apply` y `destroy`

Configura revisores en `production` si deseas aprobación manual.

---

## 6) Confirmar backend S3

Tu workflow genera `backend.hcl` automáticamente con:
```hcl
bucket  = "<TF_BACKEND_BUCKET>"
key     = "<TF_BACKEND_KEY_PREFIX>/<environment>/terraform.tfstate"
region  = "<aws_region>"
encrypt = true
```

No definas otro backend conflictivo en tus `.tf`.

---

## 7) Inputs del workflow

- `action`: `plan` | `apply` | `destroy`
- `environment`: `pre` | `pro-a` | `pro-b`
- `tf_dir`: `infra/eks`
- `aws_region`: `eu-west-1`
- `var_file`: `env/pre.tfvars`

---

## 8) Lanzar el workflow

### Vía interfaz
Actions → Terraform EKS → Run workflow

### Vía CLI
```bash
gh workflow run "Terraform EKS"   -f action=plan   -f environment=pre   -f tf_dir=infra/eks   -f aws_region=eu-west-1   -f var_file=env/pre.tfvars
```

---

## 9) Recomendaciones (sin DynamoDB lock)

- Evita ejecuciones simultáneas en el mismo entorno.
- El YAML ya incluye:
  ```yaml
  concurrency:
    group: tf-${{ inputs.tf_dir }}-${{ inputs.environment }}
    cancel-in-progress: false
  ```

---

## 10) Comentar plan en PR (opcional)

Para que se ejecute al abrir un PR, añade:
```yaml
on:
  pull_request:
    paths:
      - 'infra/eks/**'
      - '.github/workflows/terraform-eks.yml'
  workflow_dispatch:
    inputs: ...
```

---

## 11) Troubleshooting

- **AccessDenied / AssumeRole** → revisa trust policy y permisos OIDC.
- **init no detecta backend** → revisa step `Generar backend.hcl`.
- **S3 AccessDenied** → revisa política del Role.
- **Concurrent apply/destroy** → evita paralelismo.

---

## 12) Checklist final

- [x] Workflow en `.github/workflows/terraform-eks.yml`
- [x] OIDC provider `token.actions.githubusercontent.com`
- [x] IAM Role con trust policy filtrando tu repo
- [x] Policy del Role con permisos S3 + EKS + VPC + IAM
- [x] Secrets configurados (`AWS_ROLE_ARN`, `TF_BACKEND_BUCKET`, `TF_BACKEND_KEY_PREFIX`)
- [x] Environments `staging` / `production`
- [x] `env/<entorno>.tfvars` creado
- [x] Workflow lanzado correctamente

---
