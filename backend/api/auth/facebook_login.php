<?php
/**
 * POST /api/auth/facebook_login.php
 * Verifies a Facebook access token via Graph API and creates/loads the user.
 */

declare(strict_types=1);

require_once __DIR__ . '/../../config/db.php';
handleCors('POST, OPTIONS');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJsonResponse(405, ['success' => false, 'error' => 'Method Not Allowed']);
}

$body = readJsonBody();
$accessToken = trim((string)($body['access_token'] ?? ''));

if ($accessToken === '') {
    sendJsonResponse(422, ['success' => false, 'error' => 'Missing Facebook access_token.']);
}

$appSecret = getenv('FACEBOOK_APP_SECRET') ?: '';
if ($appSecret === '') {
    sendJsonResponse(503, [
        'success' => false,
        'error' => 'FACEBOOK_APP_SECRET is not configured on the server.',
        'code' => 'OAUTH_NOT_CONFIGURED',
    ]);
}

$proof = hash_hmac('sha256', $accessToken, $appSecret);
$url = 'https://graph.facebook.com/me?fields=id,name,email&access_token='
    . urlencode($accessToken)
    . '&appsecret_proof=' . urlencode($proof);

$response = @file_get_contents($url);
if ($response === false) {
    sendJsonResponse(401, ['success' => false, 'error' => 'Unable to verify Facebook token.']);
}

$profile = json_decode($response, true);
if (!is_array($profile) || empty($profile['id'])) {
    sendJsonResponse(401, ['success' => false, 'error' => 'Invalid Facebook access token.']);
}

$providerUid = (string)$profile['id'];
$email = strtolower((string)($profile['email'] ?? "fb_{$providerUid}@facebook.local"));
$name = trim((string)($profile['name'] ?? 'Facebook User'));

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
    ':provider' => 'facebook',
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
        'provider' => 'facebook',
    ],
]);
