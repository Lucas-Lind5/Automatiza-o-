# Script para inicializar Git e preparar para GitHub
# Uso: .\scripts\setup-git.ps1

param(
    [string]$GitHubUsername = "",
    [string]$RepositoryName = "automatizador-cicd-s3-cloudfront"
)

Write-Host "🚀 Configurando Git para GitHub..." -ForegroundColor Cyan
Write-Host ""

# Verificar se já é um repositório Git
if (Test-Path .git) {
    Write-Host "⚠️  Repositório Git já inicializado." -ForegroundColor Yellow
    $continue = Read-Host "Deseja continuar mesmo assim? (s/n)"
    if ($continue -ne "s" -and $continue -ne "S") {
        exit 0
    }
} else {
    Write-Host "📦 Inicializando repositório Git..." -ForegroundColor Green
    git init
}

# Verificar se há arquivos para adicionar
Write-Host ""
Write-Host "📝 Adicionando arquivos ao Git..." -ForegroundColor Green
git add .

# Verificar status
$status = git status --short
if ($status) {
    Write-Host ""
    Write-Host "✅ Arquivos prontos para commit:" -ForegroundColor Green
    git status --short
    Write-Host ""
    
    $commitMessage = Read-Host "Digite a mensagem do commit (ou pressione Enter para usar padrão)"
    if ([string]::IsNullOrWhiteSpace($commitMessage)) {
        $commitMessage = "feat: projeto inicial - pipeline CI/CD S3 + CloudFront"
    }
    
    git commit -m $commitMessage
    Write-Host "✅ Commit criado com sucesso!" -ForegroundColor Green
} else {
    Write-Host "ℹ️  Nenhum arquivo novo para adicionar." -ForegroundColor Yellow
}

# Configurar branch main
Write-Host ""
Write-Host "🌿 Configurando branch main..." -ForegroundColor Green
git branch -M main

# Configurar remote
Write-Host ""
if ([string]::IsNullOrWhiteSpace($GitHubUsername)) {
    $GitHubUsername = Read-Host "Digite seu username do GitHub"
}

$remoteUrl = "https://github.com/$GitHubUsername/$RepositoryName.git"

# Verificar se remote já existe
$existingRemote = git remote get-url origin 2>$null
if ($existingRemote) {
    Write-Host "⚠️  Remote 'origin' já existe: $existingRemote" -ForegroundColor Yellow
    $update = Read-Host "Deseja atualizar? (s/n)"
    if ($update -eq "s" -or $update -eq "S") {
        git remote set-url origin $remoteUrl
        Write-Host "✅ Remote atualizado!" -ForegroundColor Green
    }
} else {
    git remote add origin $remoteUrl
    Write-Host "✅ Remote 'origin' adicionado: $remoteUrl" -ForegroundColor Green
}

Write-Host ""
Write-Host "🎉 Configuração Git concluída!" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Próximos passos:" -ForegroundColor Cyan
Write-Host "   1. Crie o repositório no GitHub: https://github.com/new" -ForegroundColor White
Write-Host "   2. Nome do repositório: $RepositoryName" -ForegroundColor White
Write-Host "   3. NÃO marque 'Add a README file' (já temos um)" -ForegroundColor White
Write-Host "   4. Após criar, execute:" -ForegroundColor White
Write-Host "      git push -u origin main" -ForegroundColor Yellow
Write-Host ""
Write-Host "📖 Para mais detalhes, consulte: GUIA_GITHUB.md" -ForegroundColor Cyan

