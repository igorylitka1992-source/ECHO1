#!/usr/bin/env bash
set -e
REPO_NAME="ECHO"
GITHUB_USER="igorylitka1992-source"
DESCRIPTION="Mystic-Tech project by Igor | Conscious Design Experience"

echo "=== ECHO Auto Deploy ==="
read -p "Введите ваш GitHub Personal Access Token (fine-grained): " -s GITHUB_TOKEN
echo
if [ -z "$GITHUB_TOKEN" ]; then
  echo "Token не введён. Выход."
  exit 1
fi

echo "Создаём репозиторий ${GITHUB_USER}/${REPO_NAME} ..."
create_response=$(curl -s -o /dev/null -w "%{http_code}" -X POST "https://api.github.com/user/repos"   -H "Authorization: Bearer ${GITHUB_TOKEN}"   -H "Accept: application/vnd.github+json"   -d "{"name":"${REPO_NAME}", "description":"${DESCRIPTION}", "private":false}" )

if [ "$create_response" != "201" ]; then
  echo "Ошибка создания репозитория (HTTP $create_response). Возможно репозиторий уже существует или токен не имеет прав."
  exit 1
fi

git init
git branch -M main
git add .
git commit -m "ECHO initial commit"

REMOTE_URL="https://${GITHUB_TOKEN}@github.com/${GITHUB_USER}/${REPO_NAME}.git"
git remote add origin "$REMOTE_URL"
git push -u origin main

echo "Включаем GitHub Pages..."
curl -s -X POST "https://api.github.com/repos/${GITHUB_USER}/${REPO_NAME}/pages"   -H "Authorization: Bearer ${GITHUB_TOKEN}"   -H "Accept: application/vnd.github+json"   -d '{"source":{"branch":"main","path":"/"}}' >/dev/null && echo "GitHub Pages включён." || echo "Не удалось включить Pages через API."

echo "Готово. Сайт: https://${GITHUB_USER}.github.io/${REPO_NAME}/"
