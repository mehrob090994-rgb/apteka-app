cd "C:\Users\HP\Desktop\projekt 1"

# --- 1. GitHub ---
git add -A
git commit -m "Обновление сайта и админки" --quiet
git push
Write-Host "GitHub: обновлён" -ForegroundColor Green

# --- 2. Хостинг reg.ru ---
& "C:\Users\HP\AppData\Local\Programs\WinSCP\WinSCP.com" /script=deploy.txt
Write-Host "Хостинг: обновлён" -ForegroundColor Green

