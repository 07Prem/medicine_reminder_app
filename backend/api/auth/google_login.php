<?php
/**
 * POST /api/auth/google_login.php
 * Verifies a Google ID token via Google's tokeninfo endpoint and creates/loads the user.
 */

declare(strict_types=1);

require_once __DIR__ . '/../../config/db.php';
handleCors('POST, OPTIONS');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJsonResponse(405, ['success' => false, 'error' => 'Method Not Allowed']);
}

$body = readJsonBody();
$idToken = trim((string)($body['id_token'] ?? ''));

if ($idToken === '') {
    sendJsonResponse(422, ['success' => false, 'error' => 'Missing Google id_token.']);
}

$clientId = getenv('GOOGLE_OAUTH_CLIENT_ID') ?: '';
if ($clientId === '') {
    sendJsonResponse(503, [
        'success' => false,
        'error' => 'GOOGLE_OAUTH_CLIENT_ID is not configured on the server.',
        'code' => 'OAUTH_NOT_CONFIGURED',
    ]);
}

$verifyUrl = 'https://oauth2.googleapis.com/tokeninfo?id_token=' . urlencode($idToken);
$response = @file_get_contents($verifyUrl);
if ($response === false) {
    sendJsonResponse(401, ['success' => false, 'error' => 'Unable to verify Google token.']);
}

$payload = json_decode($response, true);
if (!is_array($payload) || ($payload['aud'] ?? '') !== $clientId || empty($payload['email'])) {
    sendJsonResponse(401, ['success' => false, 'error' => 'Invalid Google ID token.']);
}

$providerUid = (string)$payload['sub'];
$email = strtolower((string)$payload['email']);
$name = trim((string)($payload['name'] ?? explode('@', $email)[0]));

$stmt = $pdo->prepare('SELECT id, name, email FROM users WHERE email = :email LIMIT 1');
$stmt->execute([':email' => $email]);
$user = $stmt->fetch();

if (!$user) {
    $userId = generateUuidV4();
    $randomHash = password_hash(bin2hex(random_bytes(24)), PASSWORD_DEFAULT);
    $pdo->prepare('INSERT INTO users (id, name, email, password_hash) VALUES (:id, :name, :email, :hash)')
        ->execute([':id' => $userId, ':name' => $name, ':email' => $email, ':hash' => $randomHash]);
    $user = ['id' => $userId, 'name' => $name, 'email' => $email];
}

$pdo->prepare(
    'INSERT IGNORE INTO user_auth_providers (id, user_id, provider, provider_uid) VALUES (:id, :uid, :provider, :puid)'
)->execute([
    ':id' => generateUuidV4(),
    ':uid' => $user['id'],
    ':provider' => 'google',
    ':puid' => $providerUid,
]);

$token = createUserSession($pdo, (string)$user['id']);

sendJsonResponse(200, [
    'success' => true,
    'token' => $token,
    'user' => [
        'id' => $user['id'],
        'name' => $user['name'],
        'email' => $user['email'],
        'provider' => 'google',
    ],
]);
