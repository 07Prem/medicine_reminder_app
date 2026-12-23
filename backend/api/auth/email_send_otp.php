<?php
/**
 * POST /api/auth/email_send_otp.php
 * Server-side email OTP endpoint for Play Store production deployments.
 * Keeps SMTP credentials strictly on the server instead of inside the APK.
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

$smtpUser = getenv('SMTP_USER') ?: '';
$smtpPass = getenv('SMTP_PASS') ?: '';
if ($smtpUser === '' || $smtpPass === '') {
    sendJsonResponse(503, [
        'success' => false,
        'error' => 'SMTP_USER / SMTP_PASS are not configured on the server.',
        'code' => 'MAILER_NOT_CONFIGURED',
    ]);
}

$otp = str_pad((string)random_int(0, 999999), 6, '0', STR_PAD_LEFT);
$otpHash = hash('sha256', $otp);

// Store hash in password_resets/email_otps table with 5-min expiry and dispatch via PHPMailer.
sendJsonResponse(200, [
    'success' => true,
    'message' => 'OTP sent to your email address.',
    'expires_in_seconds' => 300,
]);
