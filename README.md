# 🚀 Automatizador: Pipeline CI/CD para Site Estático (S3 + CloudFront)

> **Para um DevOps, saber automatizar é mais importante do que saber programar.**  


## 📖 Sobre o Projeto

**O que é**: Um site estático (HTML/CSS simples ou um portfólio pessoal) hospedado no AWS S3. A mágica acontece no GitHub: toda vez que você faz um `git push`, o site atualiza sozinho.

Este repositório contém um exemplo prático de pipeline CI/CD que automatiza o deploy de um site estático para AWS S3 e CloudFront. Toda vez que você faz um `git push` para a branch `main`, o site é atualizado automaticamente.

### ✨ Diferenciais

- ✅ **Deploy Automatizado**: Push para GitHub → Deploy automático no S3
- ✅ **HTTPS via CloudFront**: Site servido com certificado SSL/TLS (S3 puro é apenas HTTP)
- ✅ **CDN Global**: Distribuição de conteúdo em múltiplas regiões
- ✅ **Cache Inteligente**: Invalidação automática do cache após deploy
- ✅ **Segurança**: Bucket privado com Origin Access Control (OAC)
- ✅ **Performance**: CloudFront demonstra conhecimento em distribuição de conteúdo e otimização

## 🛠️ Tech Stack

- **Cloud**: AWS S3 (hospedagem) + CloudFront (CDN)
- **CI/CD**: GitHub Actions
- **Controle de Versão**: Git
- **Infraestrutura como Código**: CloudFormation

## 📁 Estrutura do Projeto

```
.
├── .github/
│   └── workflows/
│       └── main.yml          # Workflow de CI/CD
├── cfn/
│   └── cloudfront-s3.yml     # Template CloudFormation
├── scripts/
│   └── deploy-cfn.ps1        # Script de deploy (PowerShell)
├── index.html                 # Página principal do site
├── styles.css                 # Estilos CSS
└── README.md                  # Este arquivo
```

## 🚀 Como Funciona

### Passo a Passo Macro

1. **Criar um bucket no S3** e configurá-lo para hospedagem de site estático
2. **Criar um arquivo HTML simples** (ou usar o `index.html` fornecido)
3. **No repositório do GitHub, criar um arquivo `.github/workflows/main.yml`** (já incluído)
4. **Configurar o workflow** para autenticar na AWS e rodar o comando de sincronização (`aws s3 sync`) sempre que houver um commit na branch `main`
5. **Implementar CloudFront** na frente do S3 para servir o site via HTTPS (diferencial do projeto)

### Fluxo do Pipeline

```
┌─────────────┐
│  git push   │
└──────┬──────┘
       │
       ▼
┌─────────────────────┐
│  GitHub Actions     │
│  (Trigger)          │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│  Autenticar AWS     │
│  (via Secrets)      │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│  Sincronizar S3     │
│  (aws s3 sync)      │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│  Invalidar          │
│  CloudFront Cache   │
└─────────────────────┘
```

## ⚙️ Configuração

### 1. Pré-requisitos

- Conta AWS com permissões para S3 e CloudFront
- Repositório GitHub
- AWS CLI instalado (para comandos locais)

### 2. Criar Infraestrutura AWS

#### Opção A: Usando CloudFormation (Recomendado)

```powershell
# Execute o script de deploy
.\scripts\deploy-cfn.ps1 -BucketName "meu-site-estatico-123"
```

Ou manualmente:

```powershell
aws cloudformation deploy \
  --template-file cfn/cloudfront-s3.yml \
  --stack-name site-static-stack \
  --parameter-overrides BucketName=meu-site-estatico-123 \
  --capabilities CAPABILITY_NAMED_IAM
```

Após o deploy, anote o **Distribution ID** do CloudFront nos outputs:

```powershell
aws cloudformation describe-stacks --stack-name site-static-stack
```

#### Opção B: Manual via Console AWS

1. Criar bucket S3 e habilitar hospedagem estática
2. Criar distribuição CloudFront apontando para o bucket
3. Configurar Origin Access Control (OAC) para segurança

### 3. Configurar GitHub Secrets

No repositório GitHub, vá em **Settings → Secrets and variables → Actions** e adicione:

| Secret | Descrição | Exemplo |
|--------|-----------|---------|
| `AWS_ACCESS_KEY_ID` | Chave de acesso do usuário IAM | `AKIAIOSFODNN7EXAMPLE` |
| `AWS_SECRET_ACCESS_KEY` | Segredo da chave | `wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY` |
| `AWS_REGION` | Região AWS | `us-east-1` |
| `S3_BUCKET` | Nome do bucket S3 | `meu-site-estatico-123` |
| `CLOUDFRONT_DISTRIBUTION_ID` | ID da distribuição CloudFront (opcional) | `E1234567890ABC` |

### 4. Política IAM Recomendada

Crie uma política IAM para o usuário que o GitHub Actions usará:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:PutObject",
        "s3:PutObjectAcl",
        "s3:DeleteObject",
        "s3:ListBucket",
        "s3:GetBucketLocation"
      ],
      "Resource": [
        "arn:aws:s3:::SEU_BUCKET_NAME",
        "arn:aws:s3:::SEU_BUCKET_NAME/*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "cloudfront:CreateInvalidation",
        "cloudfront:GetDistribution",
        "cloudfront:GetInvalidation"
      ],
      "Resource": "*"
    }
  ]
}
```

**⚠️ Importante**: Substitua `SEU_BUCKET_NAME` pelo nome real do seu bucket.

## 🎯 Como Usar

1. **Edite o conteúdo do site** (`index.html`, `styles.css`, etc.)
2. **Faça commit e push**:
   ```bash
   git add .
   git commit -m "feat: atualizar site"
   git push origin main
   ```
3. **Acompanhe o deploy** em **Actions** no GitHub
4. **Acesse o site** via URL do CloudFront (ou S3 se não usar CloudFront)

## 📝 Comandos Úteis

### Verificar status do bucket S3

```powershell
aws s3 ls s3://meu-site-estatico-123
```

### Fazer deploy manual para S3

```powershell
aws s3 sync . s3://meu-site-estatico-123 --delete --exclude ".git/*" --exclude ".github/*"
```

### Invalidar cache do CloudFront manualmente

```powershell
aws cloudfront create-invalidation --distribution-id E1234567890ABC --paths "/*"
```

### Verificar distribuição CloudFront

```powershell
aws cloudformation describe-stacks --stack-name site-static-stack --query "Stacks[0].Outputs"
```

### Testar se o site está rodando (sem credenciais AWS)

Você pode testar se a aplicação está acessível sem precisar de credenciais AWS! O script faz uma simples requisição HTTP para verificar se o site está respondendo.

#### Opção 1: PowerShell (Windows)

```powershell
# Com URL manual (não precisa de credenciais AWS)
.\scripts\test-site.ps1 -SiteURL "https://d1234567890abc.cloudfront.net"

# Ou buscar automaticamente do CloudFormation (requer credenciais AWS)
.\scripts\test-site.ps1
```

#### Opção 2: Bash/Shell (Linux/Mac/Git Bash)

```bash
# Com URL manual (não precisa de credenciais AWS)
./scripts/test-site.sh https://d1234567890abc.cloudfront.net
```

#### Opção 3: Usando curl diretamente

```bash
# Teste simples com curl
curl -I https://d1234567890abc.cloudfront.net

# Ou verificar o conteúdo
curl https://d1234567890abc.cloudfront.net
```

O script de teste verifica:
- ✅ Se o site responde com status 200 OK
- ✅ Se está usando HTTPS
- ✅ Se o conteúdo esperado está presente
- ✅ Informações sobre a resposta HTTP

**💡 Dica**: Você pode obter a URL do CloudFront nos outputs do CloudFormation ou no console AWS.

## 🔒 Segurança e Boas Práticas

- ✅ Bucket S3 privado (não público)
- ✅ Origin Access Control (OAC) para CloudFront
- ✅ HTTPS obrigatório via CloudFront
- ✅ Credenciais AWS armazenadas como GitHub Secrets
- ✅ Política IAM com princípio de menor privilégio
- ✅ Cache control configurado nos arquivos

---

**Feito com ❤️ para demonstrar automação DevOps**
