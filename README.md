# Бэкенд аптечного приложения (Node.js + SQLite)

Фронтенд (index.html) не меняется — этот сервер дополняет его базой данных и API.

## Установка и запуск

1. Установите Node.js 18+ (nodejs.org).
2. В папке с файлами выполните:
   npm install
3. Запустите сервер:
   npm start
   или со своим кодом админа:
   ADMIN_CODE=мой_код npm start

Сервер поднимется на http://localhost:3000 — база apteka.db создастся сама,
каталог из 56 товаров и остатки со сеются автоматически при первом запуске.

## Что внутри

- server.js — весь API: авторизация (SMS/WhatsApp), заказы, склад, приёмка,
  курьеры, пользователи, статистика, уведомления.
- apteka.db — база SQLite (создаётся при первом запуске).
- package.json — зависимости.

## Безопасность

- Код админа (по умолчанию 1234) хранится только как SHA-256 — в исходнике его нет.
  Смените через переменную окружения ADMIN_CODE.
- Смена статусов, склада, приёмка и списки пользователей доступны только с
  админ-токеном (заголовок Authorization: Bearer <token>).
- Код подтверждения живёт 5 минут, повторная отправка — не чаще раза в 60 секунд.
- Пароли нигде не хранятся: вход только по номеру телефона и коду.

## Основные эндпоинты

Пользователь:
- POST /api/auth/send-code    {phone, channel: sms|whatsapp}
- POST /api/auth/verify       {phone, code} -> токен
- POST /api/auth/finish       {token, name, age}
- GET  /api/products          каталог + остатки
- POST /api/orders            оформление заказа (проверка склада и минималки)
- GET  /api/orders            история заказов
- POST /api/orders/:id/cancel отмена до доставки
- POST /api/orders/:id/rating оценка доставки
- GET  /api/notifs            уведомления

Админ (заголовок Authorization: Bearer <token>):
- POST /api/admin/login              {code}
- GET/PATCH /api/admin/orders, /api/admin/orders/:id
- GET/POST/DELETE /api/admin/couriers
- GET/PATCH /api/admin/stock, POST /api/admin/receptions
- GET /api/admin/users, GET /api/admin/stats

## SMS и WhatsApp

Функции sendSms и sendWhatsapp в server.js — заглушки: код печатается в консоль
сервера. Чтобы отправлять реальные сообщения, подключите провайдера (Meta Cloud
API для WhatsApp или любой SMS-шлюз) внутри этих двух функций — больше ничего
менять не нужно.

## Подключение фронтенда (следующий шаг)

Пока index.html работает на localStorage. Когда будете готовы перевести его на
сервер, нужен небольшой слой fetch-запросов к этим эндпоинтам — структуру данных
сервер вернул ровно ту же, что уже хранится во фронтенде (orders, stock,
receptions, couriers, users, notifs), поэтому переход будет без переделки экранов.
