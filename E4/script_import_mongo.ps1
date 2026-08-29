
# Importar para MongoDB 
# MUDAR O CAMINHO DO FICHEIRO PARA O LOCAL CORRETO NO SEU COMPUTADOR


# ============================================
# Script para importar Utilizadores para MongoDB
# ============================================


Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Importando Utilizadores para MongoDB" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Cyan


Write-Host "`nIniciando importação..." -ForegroundColor Yellow
& "$env:USERPROFILE\MongoDB\bin\mongoimport.exe" `
  --uri "mongodb://bd048:bd048@appserver.alunos.di.fc.ul.pt:27017/bd048?authSource=bd048" `
  --collection Utilizador `
  --file "C:\Users\Utilizador\Desktop\entrega 4\novo\dados_utilizadores.json" `
  --drop

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "Importação concluída com sucesso!" -ForegroundColor Green
Write-Host "Coleção: Utilizador" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan



# ============================================
# Script para importar Reservas para MongoDB
# ============================================

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Importando Reservas para MongoDB" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Cyan

# Importar para MongoDB (cada linha = 1 documento)
Write-Host "`nIniciando importação..." -ForegroundColor Yellow
& "$env:USERPROFILE\MongoDB\bin\mongoimport.exe" `
  --uri "mongodb://bd048:bd048@appserver.alunos.di.fc.ul.pt:27017/bd048?authSource=bd048" `
  --collection Reserva `
  --file "C:\Users\Utilizador\Desktop\entrega 4\novo\dados_reserva.json" `
  --drop

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "Importação concluída com sucesso!" -ForegroundColor Green
Write-Host "Coleção: Reserva" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan




# ============================================
# Script para importar Recursos para MongoDB
# ============================================


Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Importando Recursos para MongoDB" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Cyan

# Importar para MongoDB (cada linha = 1 documento)
Write-Host "`nIniciando importação..." -ForegroundColor Yellow
& "$env:USERPROFILE\MongoDB\bin\mongoimport.exe" `
  --uri "mongodb://bd048:bd048@appserver.alunos.di.fc.ul.pt:27017/bd048?authSource=bd048" `
  --collection Recurso `
  --file "C:\Users\Utilizador\Desktop\entrega 4\novo\dados_recursos.json" `
  --drop

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "Importação concluída com sucesso!" -ForegroundColor Green
Write-Host "Coleção: Recurso" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan



# ============================================
# Script para importar Emprestimos para MongoDB
# ============================================


Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Importando Empréstimos para MongoDB" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Cyan

# Importar para MongoDB (cada linha = 1 documento)
Write-Host "`nIniciando importação..." -ForegroundColor Yellow
& "$env:USERPROFILE\MongoDB\bin\mongoimport.exe" `
  --uri "mongodb://bd048:bd048@appserver.alunos.di.fc.ul.pt:27017/bd048?authSource=bd048" `
  --collection Emprestimo `
  --file "C:\Users\Utilizador\Desktop\entrega 4\novo\dados_emprestimo.json" `
  --drop

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "Importação concluída com sucesso!" -ForegroundColor Green
Write-Host "Total esperado de documentos: 26.017" -ForegroundColor Cyan
Write-Host "Coleção: Emprestimo" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan