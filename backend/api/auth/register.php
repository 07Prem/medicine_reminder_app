<?php
/**
 * POST /api/auth/register.php
 * Creates a new user account with a bcrypt/Argon2 password hash.
 */

declare(strict_types=1);

require_once __DIR__ . '/../../config/db.php';
handleCors('POST, OPTIONS');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJsonResponse(405, ['success' => false, 'error' => 'Method Not Allowed']);
}

$body = readJsonBody();
$name = trim((string)($body['name'] ?? ''));
$email = strtolower(trim((string)($body['email'] ?? '')));
$password = (string)($body['password'] ?? '');

if ($name === '' || !filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($password) < 6) {
    sendJsonResponse(422, [
        'success' => false,
        'error' => 'Valid name, email, and password (min 6 characters) are required.'
    ]);
}

$check = $pdo->prepare('SELECT id FROM users WHERE email = :email LIMIT 1');
$check->execute([':email' => $email]);
if ($check->fetch()) {
    sendJsonResponse(409, ['success' => false, 'error' => 'An account with this email already exists.']);
}

$userId = generateUuidV4();
$hash = password_hash($password, PASSWORD_DEFAULT);

$stmt = $pdo->prepare(
    'INSERT INTO users (id, name, email, password_hash) VALUES (:id, :name, :email, :password_hash)'
);
$stmt->execute([
    ':id' => $userId,
    ':name' => $name,
    ':email' => $email,
    ':password_hash' => $hash,
]);

$token = createUserSession($pdo, $userId);

sendJsonResponse(201, [
    'success' => true,
    'token' => $token,
    'user' => [
        'id' => $userId,
        'name' => $name,
        'email' => $email,
        'provider' => 'email',
    ],
]);
