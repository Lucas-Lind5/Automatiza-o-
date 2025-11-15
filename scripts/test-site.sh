#!/bin/bash

# Script simples para testar se o site está rodando
# Uso: ./test-site.sh https://d1234567890abc.cloudfront.net

SITE_URL="${1:-}"

if [ -z "$SITE_URL" ]; then
    echo "❌ Erro: URL do site não fornecida"
    echo ""
    echo "Uso: ./test-site.sh <URL_DO_SITE>"
    echo "Exemplo: ./test-site.sh https://d1234567890abc.cloudfront.net"
    exit 1
fi

# Garante que a URL começa com https://
if [[ ! "$SITE_URL" =~ ^https?:// ]]; then
    SITE_URL="https://$SITE_URL"
fi

echo "🧪 Testando se a aplicação está rodando..."
echo ""
echo "🌐 URL: $SITE_URL"
echo ""

# Realiza o teste HTTP
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 "$SITE_URL")

if [ "$HTTP_CODE" -eq 200 ]; then
    echo "✅ Status Code: 200 OK"
    echo ""
    
    # Verifica se o conteúdo esperado está presente
    CONTENT=$(curl -s --max-time 10 "$SITE_URL")
    
    if echo "$CONTENT" | grep -q "Automatizador CI/CD"; then
        echo "✅ Conteúdo esperado encontrado"
    else
        echo "⚠️  Conteúdo esperado não encontrado (pode ser normal se o conteúdo mudou)"
    fi
    
    if [[ "$SITE_URL" =~ ^https:// ]]; then
        echo "✅ Site está usando HTTPS"
    fi
    
    echo ""
    echo "🎉 TESTE PASSOU! A aplicação está rodando e acessível."
    exit 0
else
    echo "❌ ERRO: Status Code $HTTP_CODE"
    echo ""
    
    case $HTTP_CODE in
        404)
            echo "💡 O site retornou 404. Verifique se:"
            echo "   1. O deploy foi concluído com sucesso"
            echo "   2. O arquivo index.html está no bucket S3"
            echo "   3. A distribuição CloudFront está habilitada"
            ;;
        403)
            echo "💡 O site retornou 403 (Acesso Negado). Verifique as permissões do bucket S3."
            ;;
        000)
            echo "💡 Não foi possível conectar ao site. Verifique:"
            echo "   1. Se a URL está correta"
            echo "   2. Se o CloudFront está ativo"
            echo "   3. Sua conexão com a internet"
            ;;
        *)
            echo "💡 Erro HTTP $HTTP_CODE. Verifique a configuração do site."
            ;;
    esac
    
    exit 1
fi

