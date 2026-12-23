<?php
/**
 * POST /api/auth/login.php
 * Authenticates a user with email and password and returns a Bearer token.
 */

declare(strict_types=1);

require_once __DIR__ . '/../../config/db.php';
handleCors('POST, OPTIONS');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJsonResponse(405, ['success' => false, 'error' => 'Method Not Allowed']);
}

$body = readJsonBody();
$email = strtolower(trim((string)($body['email'] ?? '')));
$password = (string)($body['password'] ?? '');

if (!filter_var($email, FILTER_VALIDATE_EMAIL) || $password === '') {
    sendJsonResponse(422, ['success' => false, 'error' => 'Valid email and password are required.']);
}

$stmt = $pdo->prepare('SELECT id, name, email, password_hash FROM users WHERE email = :email LIMIT 1');
$stmt->execute([':email' => $email]);
$user = $stmt->fetch();

if (!$user || !password_verify($password, (string)$user['password_hash'])) {
    sendJsonResponse(401, ['success' => false, 'error' => 'Invalid email or password.']);
}

$token = createUserSession($pdo, (string)$user['id']);

sendJsonResponse(200, [
    'success' => true,
    'token' => $token,
    'user' => [
        'id' => $user['id'],
        'name' => $user['name'],
        'email' => $user['email'],
        'provider' => 'email',
    ],
]);
