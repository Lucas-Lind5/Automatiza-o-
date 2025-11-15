param(
    [string]$SiteURL = "",
    [string]$StackName = "site-static-stack"
)

Write-Host "🧪 Testando se a aplicação está rodando..." -ForegroundColor Cyan
Write-Host ""

# Se a URL não foi fornecida, tenta buscar do CloudFormation
if ([string]::IsNullOrEmpty($SiteURL)) {
    Write-Host "⚠️  URL não fornecida. Tentando buscar do CloudFormation stack: $StackName" -ForegroundColor Yellow
    
    try {
        # Tenta buscar a URL do CloudFormation (requer credenciais AWS)
        $outputs = aws cloudformation describe-stacks `
            --stack-name $StackName `
            --query "Stacks[0].Outputs" `
            --output json | ConvertFrom-Json
        
        $siteUrlOutput = $outputs | Where-Object { $_.OutputKey -eq "SiteURL" }
        
        if ($siteUrlOutput) {
            $SiteURL = $siteUrlOutput.OutputValue
            Write-Host "✅ URL encontrada no CloudFormation: $SiteURL" -ForegroundColor Green
        } else {
            Write-Host "❌ Não foi possível encontrar a URL no CloudFormation." -ForegroundColor Red
            Write-Host ""
            Write-Host "💡 Use o parâmetro -SiteURL para fornecer a URL manualmente:" -ForegroundColor Yellow
            Write-Host "   .\scripts\test-site.ps1 -SiteURL 'https://d1234567890abc.cloudfront.net'" -ForegroundColor Yellow
            exit 1
        }
    } catch {
        Write-Host "❌ Erro ao buscar URL do CloudFormation (pode ser que você não tenha credenciais AWS configuradas)." -ForegroundColor Red
        Write-Host ""
        Write-Host "💡 Forneça a URL manualmente usando o parâmetro -SiteURL:" -ForegroundColor Yellow
        Write-Host "   .\scripts\test-site.ps1 -SiteURL 'https://d1234567890abc.cloudfront.net'" -ForegroundColor Yellow
        exit 1
    }
}

# Garante que a URL começa com https://
if (-not $SiteURL.StartsWith("http://") -and -not $SiteURL.StartsWith("https://")) {
    $SiteURL = "https://" + $SiteURL
}

Write-Host ""
Write-Host "🌐 Testando URL: $SiteURL" -ForegroundColor Cyan
Write-Host ""

# Realiza o teste HTTP
try {
    $response = Invoke-WebRequest -Uri $SiteURL -Method Get -UseBasicParsing -TimeoutSec 10 -ErrorAction Stop
    
    Write-Host "✅ Status Code: $($response.StatusCode)" -ForegroundColor Green
    Write-Host "✅ Status Description: $($response.StatusDescription)" -ForegroundColor Green
    Write-Host ""
    
    # Verifica se o conteúdo esperado está presente
    $content = $response.Content
    $hasTitle = $content -match "Automatizador CI/CD"
    $hasHTTPS = $SiteURL.StartsWith("https://")
    
    Write-Host "📄 Verificando conteúdo..." -ForegroundColor Cyan
    
    if ($hasTitle) {
        Write-Host "   ✅ Título da página encontrado" -ForegroundColor Green
    } else {
        Write-Host "   ⚠️  Título esperado não encontrado (pode ser normal se o conteúdo mudou)" -ForegroundColor Yellow
    }
    
    if ($hasHTTPS) {
        Write-Host "   ✅ Site está usando HTTPS" -ForegroundColor Green
    } else {
        Write-Host "   ⚠️  Site não está usando HTTPS" -ForegroundColor Yellow
    }
    
    Write-Host ""
    Write-Host "🎉 TESTE PASSOU! A aplicação está rodando e acessível." -ForegroundColor Green
    Write-Host ""
    Write-Host "📊 Detalhes da resposta:" -ForegroundColor Cyan
    Write-Host "   - Tamanho do conteúdo: $($content.Length) caracteres"
    Write-Host "   - Tipo de conteúdo: $($response.Headers.'Content-Type')"
    Write-Host "   - Servidor: $($response.Headers.Server)"
    
    exit 0
    
} catch {
    $errorMessage = $_.Exception.Message
    
    Write-Host "❌ ERRO: Falha ao acessar o site" -ForegroundColor Red
    Write-Host ""
    Write-Host "Detalhes do erro:" -ForegroundColor Yellow
    Write-Host "   $errorMessage" -ForegroundColor Red
    
    if ($errorMessage -match "timeout") {
        Write-Host ""
        Write-Host "💡 O site pode estar demorando para responder. Tente novamente em alguns instantes." -ForegroundColor Yellow
    } elseif ($errorMessage -match "404") {
        Write-Host ""
        Write-Host "💡 O site retornou 404. Verifique se:" -ForegroundColor Yellow
        Write-Host "   1. O deploy foi concluído com sucesso" -ForegroundColor Yellow
        Write-Host "   2. O arquivo index.html está no bucket S3" -ForegroundColor Yellow
        Write-Host "   3. A distribuição CloudFront está habilitada" -ForegroundColor Yellow
    } elseif ($errorMessage -match "403") {
        Write-Host ""
        Write-Host "💡 O site retornou 403 (Acesso Negado). Verifique as permissões do bucket S3." -ForegroundColor Yellow
    } elseif ($errorMessage -match "SSL|TLS|certificate") {
        Write-Host ""
        Write-Host "💡 Erro de certificado SSL. Verifique se o CloudFront está configurado corretamente." -ForegroundColor Yellow
    }
    
    exit 1
}

