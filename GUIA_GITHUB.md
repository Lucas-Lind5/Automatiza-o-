# 📚 Guia: Como Publicar o Projeto no GitHub

Este guia mostra passo a passo como colocar seu projeto no GitHub e configurar o CI/CD.

## 🚀 Passo a Passo Completo

### 1. Inicializar o Repositório Git Local

Abra o PowerShell na pasta do projeto e execute:

```powershell
# Inicializar repositório Git
git init

# Adicionar todos os arquivos
git add .

# Fazer o primeiro commit
git commit -m "feat: projeto inicial - pipeline CI/CD S3 + CloudFront"
```

### 2. Criar Repositório no GitHub

1. Acesse [github.com](https://github.com) e faça login
2. Clique no botão **"+"** no canto superior direito → **"New repository"**
3. Preencha:
   - **Repository name**: `automatizador-cicd-s3-cloudfront` (ou o nome que preferir)
   - **Description**: "Pipeline CI/CD automatizado para deploy de site estático no AWS S3 e CloudFront"
   - **Visibility**: Escolha **Public** (para portfolio) ou **Private**
   - ⚠️ **NÃO marque** "Add a README file" (já temos um)
   - ⚠️ **NÃO marque** "Add .gitignore" (já temos um)
4. Clique em **"Create repository"**

### 3. Conectar o Repositório Local ao GitHub

Após criar o repositório, o GitHub mostrará comandos. Execute no PowerShell:

```powershell
# Adicionar o repositório remoto (substitua SEU_USUARIO pelo seu username do GitHub)
git remote add origin https://github.com/SEU_USUARIO/automatizador-cicd-s3-cloudfront.git

# Renomear branch para main (se necessário)
git branch -M main

# Fazer o primeiro push
git push -u origin main
```

**💡 Dica**: Se você usar SSH ao invés de HTTPS, o comando será:
```powershell
git remote add origin git@github.com:SEU_USUARIO/automatizador-cicd-s3-cloudfront.git
```

### 4. Configurar GitHub Secrets (Obrigatório para CI/CD)

Para o pipeline funcionar, você precisa configurar os secrets no GitHub:

1. No repositório GitHub, vá em **Settings** → **Secrets and variables** → **Actions**
2. Clique em **"New repository secret"** e adicione cada um:

| Secret Name | Descrição | Como Obter |
|------------|-----------|------------|
| `AWS_ACCESS_KEY_ID` | Chave de acesso AWS | Console AWS → IAM → Users → Security credentials |
| `AWS_SECRET_ACCESS_KEY` | Segredo da chave AWS | Mesmo lugar (mostra apenas uma vez) |
| `AWS_REGION` | Região AWS | Ex: `us-east-1`, `sa-east-1` |
| `S3_BUCKET` | Nome do bucket S3 | Nome do bucket criado |
| `CLOUDFRONT_DISTRIBUTION_ID` | ID da distribuição CloudFront | Outputs do CloudFormation ou Console AWS |

**⚠️ Importante**: 
- Crie um usuário IAM específico para o GitHub Actions
- Use a política IAM recomendada no README.md
- Nunca compartilhe suas credenciais AWS

### 5. Criar Infraestrutura AWS (Se ainda não criou)

Antes de configurar os secrets, você precisa ter a infraestrutura criada:

```powershell
# Execute o script de deploy
.\scripts\deploy-cfn.ps1 -BucketName "meu-site-estatico-123"

# Ou manualmente
aws cloudformation deploy `
  --template-file cfn\cloudfront-s3.yml `
  --stack-name site-static-stack `
  --parameter-overrides BucketName=meu-site-estatico-123 `
  --capabilities CAPABILITY_NAMED_IAM
```

Depois, obtenha os outputs:

```powershell
aws cloudformation describe-stacks --stack-name site-static-stack --query "Stacks[0].Outputs"
```

### 6. Testar o Pipeline

Após configurar tudo:

1. Faça uma pequena alteração no `index.html`
2. Faça commit e push:
   ```powershell
   git add .
   git commit -m "test: testar pipeline CI/CD"
   git push
   ```
3. Vá em **Actions** no GitHub para ver o workflow executando
4. Aguarde o deploy completar
5. Acesse a URL do CloudFront para ver o site atualizado

## 🔐 Criar Usuário IAM para GitHub Actions

### Passo a Passo:

1. **Console AWS** → **IAM** → **Users** → **Create user**
2. Nome: `github-actions-deploy`
3. **Attach policies directly** → Crie uma política customizada:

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

4. **Create access key** → **Command Line Interface (CLI)**
5. Copie o `Access key ID` e `Secret access key` para os GitHub Secrets

## ✅ Checklist Final

- [ ] Repositório Git inicializado localmente
- [ ] Repositório criado no GitHub
- [ ] Código enviado para o GitHub (`git push`)
- [ ] Infraestrutura AWS criada (S3 + CloudFront)
- [ ] Usuário IAM criado com permissões adequadas
- [ ] GitHub Secrets configurados (5 secrets)
- [ ] Pipeline testado e funcionando

## 🆘 Solução de Problemas

### Erro: "fatal: not a git repository"
```powershell
git init
```

### Erro: "remote origin already exists"
```powershell
git remote remove origin
git remote add origin https://github.com/SEU_USUARIO/SEU_REPO.git
```

### Erro: "Permission denied"
- Verifique se você está autenticado no GitHub
- Use `gh auth login` se tiver GitHub CLI instalado
- Ou configure credenciais no Git: `git config --global user.name "Seu Nome"`

### Pipeline falha no GitHub Actions
- Verifique se todos os secrets estão configurados
- Verifique se o bucket S3 existe
- Verifique as permissões do usuário IAM
- Veja os logs em **Actions** → **Workflow run** → **Deploy Site to S3**

## 📚 Recursos Adicionais

- [Documentação GitHub Actions](https://docs.github.com/en/actions)
- [Documentação AWS S3](https://docs.aws.amazon.com/s3/)
- [Documentação AWS CloudFront](https://docs.aws.amazon.com/cloudfront/)

---

**Pronto!** Seu projeto está no GitHub e o pipeline CI/CD está configurado! 🎉

