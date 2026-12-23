<?php
/**
 * POST /api/auth/x_login.php
 * Verifies an X (Twitter) OAuth2 bearer access token and creates/loads the user.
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
    sendJsonResponse(422, ['success' => false, 'error' => 'Missing X access_token.']);
}

if (getenv('X_OAUTH_CLIENT_ID') === false || getenv('X_OAUTH_CLIENT_ID') === '') {
    sendJsonResponse(503, [
        'success' => false,
        'error' => 'X_OAUTH_CLIENT_ID is not configured on the server.',
        'code' => 'OAUTH_NOT_CONFIGURED',
    ]);
}

$ctx = stream_context_create([
    'http' => [
        'method' => 'GET',
        'header' => "Authorization: Bearer {$accessToken}\r\n",
        'timeout' => 10,
    ],
]);

$response = @file_get_contents('https://api.x.com/2/users/me', false, $ctx);
if ($response === false) {
    sendJsonResponse(401, ['success' => false, 'error' => 'Unable to verify X token.']);
}

$decoded = json_decode($response, true);
$data = $decoded['data'] ?? null;
if (!is_array($data) || empty($data['id'])) {
    sendJsonResponse(401, ['success' => false, 'error' => 'Invalid X access token.']);
}

$providerUid = (string)$data['id'];
$username = trim((string)($data['username'] ?? $providerUid));
$name = trim((string)($data['name'] ?? $username));
$email = strtolower("x_{$providerUid}@x.local");

$stmt = $pdo->prepare(
    'SELECT u.id, u.name, u.email FROM users u INNER JOIN user_auth_providers p ON u.id = p.user_id WHERE p.provider = :provider AND p.provider_uid = :puid LIMIT 1'
);
$stmt->execute([':provider' => 'x', ':puid' => $providerUid]);
$user = $stmt->fetch();

if (!$user) {
    $userId = generateUuidV4();
    $randomHash = password_hash(bin2hex(random_bytes(24)), PASSWORD_DEFAULT);
    $pdo->prepare('INSERT INTO users (id, name, email, password_hash) VALUES (:id, :name, :email, :hash)')
        ->execute([':id' => $userId, ':name' => $name, ':email' => $email, ':hash' => $randomHash]);
    $pdo->prepare(
        'INSERT INTO user_auth_providers (id, user_id, provider, provider_uid) VALUES (:id, :uid, :provider, :puid)'
    )->execute([
        ':id' => generateUuidV4(),
        ':uid' => $userId,
        ':provider' => 'x',
        ':puid' => $providerUid,
    ]);
    $user = ['id' => $userId, 'name' => $name, 'email' => $email];
}

$token = createUserSession($pdo, (string)$user['id']);

sendJsonResponse(200, [
    'success' => true,
    'token' => $token,
    'user' => [
        'id' => $user['id'],
        'name' => $user['name'],
        'email' => $user['email'],
        'provider' => 'x',
    ],
]);
