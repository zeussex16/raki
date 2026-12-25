@echo off
cd /d "%~dp0"
if not exist .git git init -q
git config user.name "zeus"
git config user.email "zeussex16@users.noreply.github.com"
git add -A
git commit -m "RAKI 0.1.0"
git branch -M main
git remote remove origin 2>nul
git remote add origin https://github.com/zeussex16/raki.git
git push -u origin main
pause
