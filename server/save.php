<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
require __DIR__ . '/config.php';

function respond(int $code, array $data): void
{
    http_response_code($code);
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    respond(405, ['ok' => false, 'message' => 'Метод не поддерживается']);
}

$raw = file_get_contents('php://input');
$data = json_decode((string) $raw, true);
if (!is_array($data)) {
    $data = $_POST;
}

$fullName = preg_replace('/\s+/u', ' ', trim((string) ($data['full_name'] ?? '')));
$phone    = trim((string) ($data['phone'] ?? ''));
$email    = trim((string) ($data['email'] ?? ''));
$courseId = (int) ($data['course_id'] ?? 0);
$consent  = filter_var($data['consent'] ?? false, FILTER_VALIDATE_BOOLEAN);

$errors = [];

if ($fullName === '') {
    $errors['full_name'] = 'Введите ФИО';
} elseif (!preg_match('/^[А-Яа-яЁё]+(?: [А-Яа-яЁё]+)*$/u', $fullName)) {
    $errors['full_name'] = 'Только кириллица и пробелы';
}

if ($phone === '') {
    $errors['phone'] = 'Введите телефон';
} elseif (!preg_match('/^\+7\(\d{3}\)-\d{3}-\d{2}-\d{2}$/', $phone)) {
    $errors['phone'] = 'Формат: +7(XXX)-XXX-XX-XX';
}

if ($email === '') {
    $errors['email'] = 'Введите адрес электронной почты';
} elseif (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    $errors['email'] = 'Введите корректный e-mail, например name@example.ru';
}

if (!$consent) {
    $errors['consent'] = 'Необходимо согласие на обработку персональных данных';
}

try {
    $pdo = db();

    $stmt = $pdo->prepare('SELECT COUNT(*) FROM courses WHERE id = ?');
    $stmt->execute([$courseId]);
    if ($courseId <= 0 || (int) $stmt->fetchColumn() === 0) {
        $errors['course_id'] = 'Выберите курс';
    }

    if ($errors) {
        respond(422, ['ok' => false, 'errors' => $errors]);
    }

    $stmt = $pdo->prepare(
        'INSERT INTO applications (full_name, phone, email, course_id, consent) VALUES (?, ?, ?, ?, ?)'
    );
    $stmt->execute([$fullName, $phone, $email, $courseId, 1]);

    respond(201, ['ok' => true, 'id' => (int) $pdo->lastInsertId()]);
} catch (Throwable $e) {
    error_log('save.php: ' . $e->getMessage());
    respond(500, ['ok' => false, 'message' => 'Ошибка сервера при сохранении заявки']);
}
