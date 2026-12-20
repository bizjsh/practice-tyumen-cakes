-- Создание базы данных
CREATE DATABASE IF NOT EXISTS confectionery_tyumen;
USE confectionery_tyumen;

-- 1. Таблица пользователей
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('client', 'admin') DEFAULT 'client'
);

-- 2. Таблица товаров (услуг)
CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL,
    category VARCHAR(50),
    image_url VARCHAR(255)
);

-- 3. Таблица заявок
CREATE TABLE requests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    product_id INT,
    quantity INT DEFAULT 1,
    total_price DECIMAL(10, 2),
    status ENUM('new', 'processing', 'completed') DEFAULT 'new',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- 4. Таблица отзывов
CREATE TABLE reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    product_id INT,
    rating INT CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- Заполнение данными (рынок Тюмени)
INSERT INTO users (name, email, password_hash, role) VALUES
('Иван Петров', 'ivan@example.ru', '$2y$10$dummyhash', 'client'),
('Администратор', 'admin@natalibakes.ru', '$2y$10$adminhash', 'admin');

INSERT INTO products (name, description, price, category, image_url) VALUES
('Бенто-торт "С днем рождения"', 'Мини-торт 400г на 2-3 персоны с индивидуальной надписью', 1200.00, 'bento', '/images/bento1.webp'),
('Торт "Наполеон" классический', 'Нежные коржи с заварным кремом, вес 1.5 кг', 1800.00, 'classic', '/images/napoleon.webp'),
('Набор капкейков (6 шт)', 'Ассорти вкусов: шоколад, ваниль, красный бархат', 900.00, 'desserts', '/images/cupcakes.webp'),
('Свадебный торт "Белая ночь"', 'Многоярусный торт с живыми цветами, от 2 кг', 2500.00, 'wedding', '/images/wedding.webp');

INSERT INTO requests (user_id, product_id, quantity, total_price, status) VALUES
(1, 1, 2, 2400.00, 'new'),
(1, 3, 1, 900.00, 'processing');

INSERT INTO reviews (user_id, product_id, rating, comment) VALUES
(1, 1, 5, 'Очень вкусный бенто, доставили вовремя в Центральный район Тюмени!'),
(1, 2, 4, 'Наполеон отличный, но хотелось бы чуть больше крема.');