param(
  [string]$BucketName = "meu-site-estatico-exemplo-$(Get-Random)"
)

Write-Host "Deploying CloudFormation stack for bucket: $BucketName"

aws cloudformation deploy --template-file cfn\cloudfront-s3.yml --stack-name site-static-stack --capabilities CAPABILITY_NAMED_IAM --parameter-overrides BucketName=$BucketName

if ($LASTEXITCODE -eq 0) {
  Write-Host "Deploy concluído. Verifique a saída no console AWS ou execute: aws cloudformation describe-stacks --stack-name site-static-stack"
} else {
  Write-Host "Deploy falhou. Verifique a saída acima para erros." -ForegroundColor Red
}
