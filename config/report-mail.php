<?php

use Packages\ReportMail\WarehouseInventoryReport;

return [
    'warehouse_inventory' => [
        'enabled' => true,
        'time' => ['00:00', '17:00'],
        'timezone' => 'Asia/Tehran',
        'receiver' => $_ENV['MAIL_CEO_MAIL_ADDRESS'] ?? '',
        'cc' => [
            $_ENV['MAIL_DEV_MAIL_ADDRESS_1']
        ],
        'report' => WarehouseInventoryReport::class,
    ],
];
