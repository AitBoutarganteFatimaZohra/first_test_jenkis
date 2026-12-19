# Verifie que les outils du TP sont presents et que Jenkins repond.
function Test-Tool($name, $cmd) {
    if (Get-Command $cmd -ErrorAction SilentlyContinue) {
        Write-Host "[OK]       $name" -ForegroundColor Green
    } else {
        Write-Host "[MANQUANT] $name" -ForegroundColor Red
    }
}

Write-Host "== Outils =="
Test-Tool "Java"   "java"
Test-Tool "Git"    "git"
Test-Tool "Docker" "docker"
Test-Tool "ngrok"  "ngrok"
Test-Tool "Maven (facultatif en local, Jenkins l'installe)" "mvn"

Write-Host ""
Write-Host "== Docker =="
docker info *> $null
if ($LASTEXITCODE -eq 0) {
    Write-Host "[OK]       Docker Desktop repond" -ForegroundColor Green
} else {
    Write-Host "[ERREUR]   Docker Desktop n'est pas demarre" -ForegroundColor Red
}

Write-Host ""
Write-Host "== Jenkins =="
try {
    $r = Invoke-WebRequest -Uri "http://localhost:8080/login" -UseBasicParsing -TimeoutSec 5
    Write-Host "[OK]       Jenkins repond sur http://localhost:8080 (HTTP $($r.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "[ERREUR]   Jenkins ne repond pas sur http://localhost:8080" -ForegroundColor Red
}
