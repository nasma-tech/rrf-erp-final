<?php

use Packages\MailService\MailService;
use Packages\MailService\MailTemplate;
use Packages\ReportMail\ReportMailScheduler;

if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}

$root = dirname(__DIR__);

require_once $root . '/vendor/autoload.php';

$dotenv = Dotenv\Dotenv::createImmutable($root);
$dotenv->load();

$bootstrap = $_ENV['APP_BOOTSTRAP'] ?? getenv('APP_BOOTSTRAP');

if (!$bootstrap || !is_file($bootstrap)) {
    fwrite(STDERR, "Set APP_BOOTSTRAP to the application bootstrap file.\n");
    exit(1);
}

require_once $bootstrap;

require_once __DIR__ . '/../packages/ReportMail/ReportMailScheduler.php';
require_once __DIR__ . '/../packages/ReportMail/WarehouseInventoryReport.php';

try {
    $jobs = require __DIR__ . '/../config/report-mail.php';
    $stateDirectory = $_ENV['REPORT_MAIL_STATE_DIR'] ?? getenv('REPORT_MAIL_STATE_DIR');
    if (!$stateDirectory) {
        throw new RuntimeException('Set REPORT_MAIL_STATE_DIR to a persistent writable directory.');
    }

    $scheduler = new ReportMailScheduler(new MailService(), new MailTemplate(), $stateDirectory);
    $results = $scheduler->run($jobs);
    echo json_encode($results, JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR) . PHP_EOL;

    foreach ($results as $result) {
        if (str_starts_with($result, 'error:')) {
            exit(1);
        }
    }
} catch (Throwable $exception) {
    fwrite(STDERR, $exception->getMessage() . PHP_EOL);
    exit(1);
}
