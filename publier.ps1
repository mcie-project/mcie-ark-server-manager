# ============================================================================
#  Publication sur GitHub + création de la release ISO (MCIE ARK Server Manager) — Windows
#
#  Double-cliquez sur publier.bat, ou dans PowerShell :
#    .\publier.ps1          envoie le dépôt et crée le tag de version :
#                           GitHub construit alors l'ISO et publie la release.
#    .\publier.ps1 -Force   remplace le contenu actuel du dépôt GitHub par celui-ci
#                           (si le dépôt a été rempli autrement, par ex. par téléversement web)
#
#  Prérequis : Git pour Windows (https://git-scm.com/download/win)
# ============================================================================
param([switch]$Force)
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Set-Location -LiteralPath $PSScriptRoot

$Repo = 'https://github.com/mcie-project/mcie-ark-server-manager.git'

function Stop-WithMessage($msg) {
    Write-Host ""
    Write-Host $msg -ForegroundColor Red
    exit 1
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Stop-WithMessage "Git n'est pas installé. Installez « Git pour Windows » : https://git-scm.com/download/win`npuis relancez ce script."
}
if (-not (Test-Path -LiteralPath (Join-Path $PSScriptRoot '.git'))) {
    Stop-WithMessage "Ce dossier n'est pas un dépôt git (le dossier caché .git est absent).`nDézippez à nouveau l'archive complète, puis relancez."
}

$line = Select-String -LiteralPath (Join-Path $PSScriptRoot 'install.sh') -Pattern '^VERSION="(.*)"' | Select-Object -First 1
if (-not $line) { Stop-WithMessage "Version introuvable dans install.sh." }
$Version = $line.Matches[0].Groups[1].Value
$Tag = "v$Version"

# Évite les erreurs « dubious ownership » quand le dossier vient d'une archive
git config --global --add safe.directory ($PSScriptRoot -replace '\\','/') 2>$null

# Identité git (demandée une seule fois)
if (-not (git config user.name)) {
    $n = Read-Host "Votre nom pour les commits (ex. Serge Martins)"
    git config --global user.name $n
}
if (-not (git config user.email)) {
    $m = Read-Host "Votre adresse e-mail GitHub"
    git config --global user.email $m
}

git remote get-url origin 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) { git remote add origin $Repo }
git branch -M main

Write-Host "==> Envoi de la branche main vers $Repo" -ForegroundColor Cyan
Write-Host "    (une fenêtre de connexion GitHub peut s'ouvrir : connectez-vous avec le compte mcie-project)"
if ($Force) {
    $r = Read-Host "Le contenu actuel du dépôt GitHub sera remplacé. Continuer ? [o/N]"
    if ($r -notmatch '^[oOyY]$') { exit 1 }
    git push --force -u origin main
    if ($LASTEXITCODE -ne 0) { Stop-WithMessage "L'envoi a échoué (connexion GitHub ou droits sur le dépôt)." }
} else {
    git push -u origin main
    if ($LASTEXITCODE -ne 0) {
        Stop-WithMessage "Le dépôt GitHub contient un historique différent (fichiers déposés autrement),`nou la connexion à GitHub a échoué.`nPour remplacer le contenu du dépôt par cette version : publier.bat -Force"
    }
}

Write-Host "==> Release $Tag" -ForegroundColor Cyan
git ls-remote --exit-code --tags origin "refs/tags/$Tag" 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
    Write-Host "Le tag $Tag existe déjà sur GitHub : augmentez VERSION dans install.sh pour une nouvelle release." -ForegroundColor Yellow
    exit 0
}
git tag -f -a $Tag -m "MCIE ARK Server Manager $Version"
git push origin $Tag
if ($LASTEXITCODE -ne 0) { Stop-WithMessage "L'envoi du tag $Tag a échoué." }

Write-Host ""
Write-Host "C'est parti ! GitHub construit l'ISO (15 à 25 minutes) :" -ForegroundColor Green
Write-Host "  suivi   : https://github.com/mcie-project/mcie-ark-server-manager/actions"
Write-Host "  release : https://github.com/mcie-project/mcie-ark-server-manager/releases/tag/$Tag"
Start-Process "https://github.com/mcie-project/mcie-ark-server-manager/actions"
