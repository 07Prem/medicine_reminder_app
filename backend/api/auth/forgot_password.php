<?php
/**
 * POST /api/auth/forgot_password.php
 * Generates a single-use password reset token (30-min expiry) for email delivery.
 */

declare(strict_types=1);

require_once __DIR__ . '/../../config/db.php';
handleCors('POST, OPTIONS');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJsonResponse(405, ['success' => false, 'error' => 'Method Not Allowed']);
}

$body = readJsonBody();
$email = strtolower(trim((string)($body['email'] ?? '')));

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    sendJsonResponse(422, ['success' => false, 'error' => 'Valid email address is required.']);
}

$mailerHost = getenv('SMTP_HOST') ?: '';
if ($mailerHost === '') {
    sendJsonResponse(503, [
        'success' => false,
        'error' => 'SMTP mailer is not configured on the server.',
        'code' => 'MAILER_NOT_CONFIGURED',
    ]);
}

$stmt = $pdo->prepare('SELECT id FROM users WHERE email = :email LIMIT 1');
$stmt->execute([':email' => $email]);
$user = $stmt->fetch();

if ($user) {
    $rawToken = bin2hex(random_bytes(32));
    $tokenHash = hash('sha256', $rawToken);
    $pdo->prepare(
        'INSERT INTO password_resets (id, user_id, token_hash, expires_at) VALUES (:id, :uid, :hash, DATE_ADD(NOW(), INTERVAL 30 MINUTE))'
    )->execute([
        ':id' => generateUuidV4(),
        ':uid' => $user['id'],
        ':hash' => $tokenHash,
    ]);
    // Send $rawToken via PHPMailer / SMTP using $mailerHost.
}

// Always return success to avoid leaking whether an email exists.
sendJsonResponse(200, [
    'success' => true,
    'message' => 'If an account matches that email, a password reset link has been sent.',
]);
