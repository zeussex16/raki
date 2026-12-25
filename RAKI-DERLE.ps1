# RAKI'yi derler ve dist\raki-win64 klasörünü (raki.exe + raki-launcher.exe) oluşturur.
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

foreach ($tool in 'git', 'cargo', 'node') {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) { throw "Eksik program: $tool (kur, pencereyi kapatıp tekrar aç)" }
}

# Node 25 ve sonrasında corepack gelmez; pnpm yoksa npm ile kurulur.
if (-not (Get-Command pnpm -ErrorAction SilentlyContinue) -and -not (Get-Command corepack -ErrorAction SilentlyContinue)) {
    Write-Host 'pnpm kuruluyor...'
    & npm.cmd install -g pnpm@10
    if ($LASTEXITCODE -ne 0) { throw 'pnpm kurulamadı.' }
    $env:Path += ";$(& npm.cmd prefix -g)"
}

# build-release.ps1 bir git commit'i ister; GitHub zip'inde .git yoktur.
if (-not (Test-Path '.git')) {
    git init -q
    git -c core.autocrlf=false add -A
    git -c user.name=zeus -c user.email=zeus@localhost commit -q -m 'RAKI yerel derleme'
    if ($LASTEXITCODE -ne 0) { throw 'git commit başarısız.' }
}

function Build { & .\scripts\build-release.ps1 -SkipInstaller -AllowDirty }

try { Build }
catch {
    # Farklı DXC sürümü shader parmak izini değiştirir; yalnızca bu hatada güncelleyip bir kez daha dener.
    if ($_.Exception.Message -notmatch 'compiled shader-replace \(([0-9a-f]{64})\)') { throw }
    $hash = $Matches[1]
    Write-Warning "Shader parmak izi güncelleniyor ($hash), tekrar derleniyor..."
    $file = Join-Path $PSScriptRoot 'launcher\src-tauri\src\pcsetup.rs'
    $text = [IO.File]::ReadAllText($file)
    $text = $text -replace '(const SHADER_PACK_SHA256:\s*&str\s*=\s*")[0-9a-f]{64}', ('${1}' + $hash)
    [IO.File]::WriteAllText($file, $text)
    Build
}
Write-Host "`nHazır: $PSScriptRoot\dist\raki-win64" -ForegroundColor Green
