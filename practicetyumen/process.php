<?php
// process.php
$host = '127.0.0.1';
$db   = 'confectionery_tyumen';
$user = 'root'; // Замените на вашего пользователя БД
$pass = '';     // Замените на ваш пароль
$charset = 'utf8mb4';

$dsn = "mysql:host=$host;dbname=$db;charset=$charset";
$options = [
    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    PDO::ATTR_EMULATE_PREPARES   => false, // Отключаем эмуляцию для реальной защиты
];

try {
    $pdo = new PDO($dsn, $user, $pass, $options);
} catch (\PDOException $e) {
    die("Ошибка подключения к БД: " . $e->getMessage());
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // Валидация и очистка данных
    $name = trim($_POST['name'] ?? '');
    $phone = trim($_POST['phone'] ?? '');
    $product_id = (int)($_POST['product_id'] ?? 0);

    if (empty($name) || empty($phone) || $product_id <= 0) {
        die("Ошибка: заполните все поля корректно.");
    }

    // Получаем цену товара из БД для расчета итоговой суммы
    $stmt = $pdo->prepare("SELECT price FROM products WHERE id = :id");
    $stmt->execute(['id' => $product_id]);
    $product = $stmt->fetch();

    if (!$product) {
        die("Ошибка: товар не найден.");
    }

    $total_price = $product['price'];
    $status = 'new';

    // Защищенный подготовленный запрос (защита от SQL-инъекций)
    $sql = "INSERT INTO requests (user_id, product_id, quantity, total_price, status) 
            VALUES (NULL, :product_id, 1, :total_price, :status)";
    $stmt = $pdo->prepare($sql);
    
    try {
        $stmt->execute([
            'product_id' => $product_id,
            'total_price' => $total_price,
            'status' => $status
        ]);
        echo "<h2>Спасибо, " . htmlspecialchars($name) . "!</h2><p>Ваша заявка успешно отправлена. Мы свяжемся с вами по номеру " . htmlspecialchars($phone) . ".</p>";
        echo "<a href='index.html'>Вернуться на главную</a>";
    } catch (\PDOException $e) {
        die("Ошибка при сохранении заявки: " . $e->getMessage());
    }
} else {
    header("Location: index.html");
    exit;
}
?>