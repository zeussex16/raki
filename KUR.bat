@echo off
where winget >nul 2>nul || (echo winget bulunamadi. Microsoft Store'dan "App Installer" kur. & pause & exit /b 1)
set A=-e --source winget --accept-package-agreements --accept-source-agreements
winget install --id Git.Git %A%
winget install --id Rustlang.Rustup %A%
winget install --id OpenJS.NodeJS.LTS %A%
winget install --id Microsoft.VisualStudio.2022.BuildTools %A% --override "--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
echo.
echo Bitti. Yukarida hata yoksa bu pencereyi kapat ve RAKI-DERLE.bat calistir.
pause
