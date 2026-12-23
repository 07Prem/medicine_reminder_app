<?php
/**
 * POST /api/medicines/bulk-create
 * Bulk creates multiple confirmed medicines in MySQL within a single database transaction
 */

declare(strict_types=1);

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require_once __DIR__ . '/../../config/db.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJsonResponse(405, ['success' => false, 'error' => 'Method Not Allowed']);
}

// 1. Authentication Check
$userId = authenticateUser($pdo);
if (!$userId) {
    sendJsonResponse(401, ['success' => false, 'error' => 'Unauthorized. Valid authentication token required.']);
}

// 2. Parse JSON body
$rawBody = file_get_contents('php://input');
$body = json_decode($rawBody, true);

if (!isset($body['medicines']) || !is_array($body['medicines']) || empty($body['medicines'])) {
    sendJsonResponse(400, ['success' => false, 'error' => 'Invalid payload. "medicines" array is required.']);
}

$medicines = $body['medicines'];
$insertedIds = [];

try {
    $pdo->beginTransaction();

    $sql = "INSERT INTO `medicines` (
        `id`, `user_id`, `name`, `generic_name`, `dosage`, `type`, `frequency`,
        `reminder_times`, `start_date`, `end_date`, `notes`, `instructions`,
        `quantity`, `is_active`, `image_path`
    ) VALUES (
        :id, :user_id, :name, :generic_name, :dosage, :type, :frequency,
        :reminder_times, :start_date, :end_date, :notes, :instructions,
        :quantity, :is_active, :image_path
    )";

    $stmt = $pdo->prepare($sql);

    foreach ($medicines as $med) {
        $id            = $med['id'] ?? uniqid('med_', true);
        $name          = trim($med['name'] ?? '');
        $genericName   = trim($med['generic_name'] ?? '');
        $dosage        = trim($med['dosage'] ?? '');
        $type          = trim($med['type'] ?? 'Tablet');
        $frequency     = trim($med['frequency'] ?? 'Once a day');
        $reminderTimes = is_array($med['reminder_times']) ? implode(',', $med['reminder_times']) : ($med['reminder_times'] ?? '08:00');
        $startDate     = $med['start_date'] ?? date('Y-m-d');
        $endDate       = $med['end_date'] ?? date('Y-m-d', strtotime('+7 days'));
        $notes         = $med['notes'] ?? null;
        $instructions  = $med['instructions'] ?? null;
        $quantity      = isset($med['quantity']) ? (int)$med['quantity'] : null;
        $isActive      = isset($med['is_active']) ? (int)$med['is_active'] : 1;
        $imagePath     = $med['image_path'] ?? null;

        if (empty($name) || empty($dosage) || empty($frequency)) {
            $pdo->rollBack();
            sendJsonResponse(422, [
                'success' => false,
                'error'   => "Validation error for medicine '{$name}': name, dosage, and frequency are mandatory."
            ]);
        }

        $stmt->execute([
            ':id'             => $id,
            ':user_id'        => $userId,
            ':name'           => $name,
            ':generic_name'   => $genericName ?: null,
            ':dosage'         => $dosage,
            ':type'           => $type,
            ':frequency'      => $frequency,
            ':reminder_times' => $reminderTimes,
            ':start_date'     => $startDate,
            ':end_date'       => $endDate,
            ':notes'          => $notes,
            ':instructions'   => $instructions,
            ':quantity'       => $quantity,
            ':is_active'      => $isActive,
            ':image_path'     => $imagePath,
        ]);

        $insertedIds[] = $id;
    }

    $pdo->commit();

    sendJsonResponse(201, [
        'success'      => true,
        'message'      => count($insertedIds) . ' medicines successfully saved.',
        'inserted_ids' => $insertedIds
    ]);
} catch (Exception $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    sendJsonResponse(500, [
        'success' => false,
        'error'   => 'Database transaction error: ' . $e->getMessage()
    ]);
}
