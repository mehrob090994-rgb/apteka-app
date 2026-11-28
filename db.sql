-- ============================================
-- База данных аптечного склада (SQLite)
-- Полный скрипт: структура + данные + запросы
-- ============================================

-- 1. Таблица препаратов
CREATE TABLE IF NOT EXISTS drugs (
    id INTEGER PRIMARY KEY,
    sku TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    img TEXT,
    price REAL NOT NULL,
    subst TEXT,
    form TEXT,
    dosage TEXT,
    expiry_date TEXT NOT NULL,  -- формат YYYY-MM-DD
    country TEXT,
    analogs TEXT,
    dispensation_type TEXT,
    storage_conditions TEXT,
    stock INTEGER NOT NULL
);

-- 2. View с вычисляемым полем is_expired
-- (через view, а не генерируемый столбец — date('now') недетерминирован)
CREATE VIEW IF NOT EXISTS drugs_view AS
SELECT *,
    CASE WHEN date(expiry_date) < date('now') THEN 1 ELSE 0 END AS is_expired
FROM drugs;

-- 3. Данные
INSERT INTO drugs (id, sku, name, img, price, subst, form, dosage, expiry_date, country, analogs, dispensation_type, storage_conditions, stock) VALUES
(1, 'NURO-400-TAB', 'Нурофен Экспресс 400 мг', 'img/nurofen.jpg', 32, 'ибупрофен', 'таблетки', '400 мг', '2027-03-31', 'Великобритания', 'Ибупрофен', 'без рецепта', 'Хранить при температуре до 25 °C', 18),
(2, 'PARA-500-TAB', 'Парацетамол 500 мг', 'img/paracetamol.jpg', 18, 'парацетамол', 'таблетки', '500 мг', '2026-12-15', 'Россия', 'Эффералган', 'без рецепта', 'Хранить в сухом месте', 25),
(3, 'AMX-500-CAP', 'Амоксициллин 500 мг', 'img/amoxicillin.jpg', 45, 'амоксициллин', 'капсулы', '500 мг', '2026-10-31', 'Россия', 'Флемоксин Солютаб', 'по рецепту', 'Хранить при 15–25 °C', 3),
(4, 'OMEZ-20-CAP', 'Омез 20 мг', 'img/omez.jpg', 29, 'омепразол', 'капсулы', '20 мг', '2027-01-20', 'Индия', 'Омепразол', 'без рецепта', 'Хранить вдали от света', 12),
(5, 'ACT-CARB-TAB', 'Активированный уголь', 'img/carb.jpg', 12, 'уголь активированный', 'таблетки', '250 мг', '2028-05-10', 'Россия', 'Карболен', 'без рецепта', 'Хранить в сухом месте', 40),
(6, 'VITA-C-TAB', 'Витамин C 1000 мг', 'img/vitc.jpg', 22, 'аскорбиновая кислота', 'таблетки', '1000 мг', '2027-09-01', 'Китай', 'Аскорутин', 'без рецепта', 'Хранить при t до 25 °C', 20),
(7, 'LOP-2-TAB', 'Лоперамид 2 мг', 'img/loperamide.jpg', 16, 'лоперамид', 'таблетки', '2 мг', '2026-11-10', 'Индия', 'Имодиум', 'без рецепта', 'Хранить при 15–25 °C', 8),
(8, 'ZYRTEC-10-TAB', 'Зиртек 10 мг', 'img/zyrtek.jpg', 38, 'цетиризин', 'таблетки', '10 мг', '2027-02-28', 'Италия', 'Цетрин', 'без рецепта', 'Хранить до 25 °C', 5),
(9, 'INS-GLAR-PEN', 'Инсулин гларгин шприц-ручка', 'img/insulin.jpg', 950, 'инсулин гларгин', 'раствор для инъекций', '100 ЕД/мл', '2026-08-30', 'Франция', 'Лантус', 'по рецепту', 'Хранить при 2–8 °C (в холодильнике)', 2),
(10, 'BETA-5-TAB', 'Бетагистин 8 мг', 'img/betahistine.jpg', 27, 'бетагистин', 'таблетки', '8 мг', '2027-04-15', 'Польша', 'Вестибо', 'без рецепта', 'Хранить при 15–25 °C', 15);

-- 4. Готовые запросы
-- Просроченные препараты
SELECT name, expiry_date FROM drugs_view WHERE is_expired = 1;

-- Рецептурные
SELECT name FROM drugs_view WHERE dispensation_type = 'по рецепту';

-- Заканчивается на складе (менее 10 шт.)
SELECT name, stock FROM drugs_view WHERE stock < 10 AND is_expired = 0 ORDER BY stock;

-- Средняя цена по странам
SELECT country, AVG(price) AS avg_price FROM drugs_view GROUP BY country;
