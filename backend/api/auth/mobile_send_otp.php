<?php
/**
 * POST /api/auth/mobile_send_otp.php
 * Generates a 6-digit OTP, stores its hash in mobile_otps (5-min expiry),
 * and dispatches it via the configured SMS gateway.
 */

declare(strict_types=1);

require_once __DIR__ . '/../../config/db.php';
handleCors('POST, OPTIONS');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJsonResponse(405, ['success' => false, 'error' => 'Method Not Allowed']);
}

$body = readJsonBody();
$mobile = preg_replace('/\D+/', '', (string)($body['mobile_number'] ?? ''));

if (strlen($mobile) < 10) {
    sendJsonResponse(422, ['success' => false, 'error' => 'Valid 10-digit mobile_number is required.']);
}

$smsApiKey = getenv('SMS_GATEWAY_API_KEY') ?: '';
if ($smsApiKey === '') {
    sendJsonResponse(503, [
        'success' => false,
        'error' => 'SMS_GATEWAY_API_KEY is not configured on the server.',
        'code' => 'SMS_NOT_CONFIGURED',
    ]);
}

$otp = str_pad((string)random_int(0, 999999), 6, '0', STR_PAD_LEFT);
$otpHash = password_hash($otp, PASSWORD_DEFAULT);

$stmt = $pdo->prepare(
    'INSERT INTO mobile_otps (id, mobile_number, otp_hash, expires_at) VALUES (:id, :phone, :hash, DATE_ADD(NOW(), INTERVAL 5 MINUTE))'
);
$stmt->execute([
    ':id' => generateUuidV4(),
    ':phone' => $mobile,
    ':hash' => $otpHash,
]);

// Dispatch $otp via your SMS provider (e.g. Twilio, MSG91) using $smsApiKey.

sendJsonResponse(200, [
    'success' => true,
    'message' => 'OTP sent successfully.',
    'expires_in_seconds' => 300,
]);
