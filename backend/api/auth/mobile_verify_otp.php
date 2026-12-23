<?php
/**
 * POST /api/auth/mobile_verify_otp.php
 * Verifies a 6-digit OTP and issues a Bearer session token.
 */

declare(strict_types=1);

require_once __DIR__ . '/../../config/db.php';
handleCors('POST, OPTIONS');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJsonResponse(405, ['success' => false, 'error' => 'Method Not Allowed']);
}

$body = readJsonBody();
$mobile = preg_replace('/\D+/', '', (string)($body['mobile_number'] ?? ''));
$otp = trim((string)($body['otp'] ?? ''));

if (strlen($mobile) < 10 || strlen($otp) !== 6) {
    sendJsonResponse(422, ['success' => false, 'error' => 'Valid mobile_number and 6-digit otp are required.']);
}

$stmt = $pdo->prepare(
    'SELECT id, otp_hash FROM mobile_otps WHERE mobile_number = :phone AND verified = 0 AND expires_at > NOW() ORDER BY created_at DESC LIMIT 1'
);
$stmt->execute([':phone' => $mobile]);
$record = $stmt->fetch();

if (!$record || !password_verify($otp, (string)$record['otp_hash'])) {
    sendJsonResponse(401, ['success' => false, 'error' => 'Invalid or expired OTP.']);
}

$pdo->prepare('UPDATE mobile_otps SET verified = 1 WHERE id = :id')->execute([':id' => $record['id']]);

$userStmt = $pdo->prepare('SELECT id, name, email, phone FROM users WHERE phone = :phone LIMIT 1');
$userStmt->execute([':phone' => $mobile]);
$user = $userStmt->fetch();

if (!$user) {
    $userId = generateUuidV4();
    $name = 'User ' . substr($mobile, -4);
    $email = "mobile_{$mobile}@phone.local";
    $randomHash = password_hash(bin2hex(random_bytes(24)), PASSWORD_DEFAULT);
    $pdo->prepare('INSERT INTO users (id, name, email, password_hash, phone) VALUES (:id, :name, :email, :hash, :phone)')
        ->execute([':id' => $userId, ':name' => $name, ':email' => $email, ':hash' => $randomHash, ':phone' => $mobile]);
    $pdo->prepare(
        'INSERT IGNORE INTO user_auth_providers (id, user_id, provider, provider_uid) VALUES (:id, :uid, :provider, :puid)'
    )->execute([
        ':id' => generateUuidV4(),
        ':uid' => $userId,
        ':provider' => 'mobile',
        ':puid' => $mobile,
    ]);
    $user = ['id' => $userId, 'name' => $name, 'email' => $email, 'phone' => $mobile];
}

$token = createUserSession($pdo, (string)$user['id']);

sendJsonResponse(200, [
    'success' => true,
    'token' => $token,
    'user' => [
        'id' => $user['id'],
        'name' => $user['name'],
        'email' => $user['email'],
        'phone' => $user['phone'],
        'provider' => 'mobile',
    ],
]);
