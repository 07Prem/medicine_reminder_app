<?php
/**
 * Database Connection Configuration
 * Uses PDO with Prepared Statements for MySQL
 */

declare(strict_types=1);

$dbHost = getenv('DB_HOST') ?: 'localhost';
$dbPort = getenv('DB_PORT') ?: '3306';
$dbName = getenv('DB_NAME') ?: 'medicine_reminder_db';
$dbUser = getenv('DB_USER') ?: 'root';
$dbPass = getenv('DB_PASS') ?: '';

$dsn = "mysql:host={$dbHost};port={$dbPort};dbname={$dbName};charset=utf8mb4";

$options = [
    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    PDO::ATTR_EMULATE_PREPARES   => false,
];

try {
    $pdo = new PDO($dsn, $dbUser, $dbPass, $options);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error'   => 'Database connection failed: ' . $e->getMessage()
    ]);
    exit();
}

/**
 * Helper function to send standard JSON responses
 */
function sendJsonResponse(int $statusCode, array $data): void {
    http_response_code($statusCode);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    exit();
}

/**
 * Bearer Token authentication check against user_sessions table.
 * Returns the authenticated user_id or null.
 */
function authenticateUser(PDO $pdo): ?string {
    $headers = function_exists('getallheaders') ? getallheaders() : [];
    $authHeader = $headers['Authorization'] ?? $headers['authorization'] ?? ($_SERVER['HTTP_AUTHORIZATION'] ?? '');

    if (empty($authHeader) || !str_starts_with($authHeader, 'Bearer ')) {
        return null;
    }

    $token = trim(substr($authHeader, 7));
    if (empty($token)) {
        return null;
    }

    $tokenHash = hash('sha256', $token);
    $stmt = $pdo->prepare(
        'SELECT user_id FROM user_sessions WHERE token_hash = :hash AND expires_at > NOW() LIMIT 1'
    );
    $stmt->execute([':hash' => $tokenHash]);
    $row = $stmt->fetch();

    return $row ? (string)$row['user_id'] : null;
}

/**
 * Generates a UUID v4 identifier.
 */
function generateUuidV4(): string {
    $data = random_bytes(16);
    $data[6] = chr((ord($data[6]) & 0x0f) | 0x40);
    $data[8] = chr((ord($data[8]) & 0x3f) | 0x80);
    return vsprintf('%s%s-%s-%s-%s-%s%s%s', str_split(bin2hex($data), 4));
}

/**
 * Issues and persists a Bearer session token valid for 30 days.
 */
function createUserSession(PDO $pdo, string $userId): string {
    $token = bin2hex(random_bytes(32));
    $tokenHash = hash('sha256', $token);
    $stmt = $pdo->prepare(
        'INSERT INTO user_sessions (token_hash, user_id, expires_at) VALUES (:hash, :user_id, DATE_ADD(NOW(), INTERVAL 30 DAY))'
    );
    $stmt->execute([
        ':hash' => $tokenHash,
        ':user_id' => $userId,
    ]);
    return $token;
}

/**
 * Standard CORS preflight handler for JSON API endpoints.
 */
function handleCors(string $methods = 'POST, OPTIONS'): void {
    header('Access-Control-Allow-Origin: *');
    header("Access-Control-Allow-Methods: {$methods}");
    header('Access-Control-Allow-Headers: Content-Type, Authorization');
    if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
        http_response_code(200);
        exit();
    }
}

/**
 * Reads and decodes a JSON request body.
 */
function readJsonBody(): array {
    $raw = file_get_contents('php://input');
    $decoded = json_decode($raw ?: '', true);
    return is_array($decoded) ? $decoded : [];
}
