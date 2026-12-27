<?php

namespace Packages\ReportMail;

use App\Controllers\WarehouseInventory\WarehouseInventory;
use App\Models\WarehousesModel\WarehousesModel;
use DateTimeImmutable;
use DateTimeZone;

class WarehouseInventoryReport
{
    private function escape(mixed $value): string
    {
        return htmlspecialchars((string)$value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
    }

    private function number(mixed $value): string
    {
        return $this->escape(numberNormalizer->floatNumberFormat($value));
    }

    public function make(): array
    {
        $now = new DateTimeImmutable('now', new DateTimeZone('Asia/Tehran'));
        $inventory = new WarehouseInventory();
        $attachments = [];
        $warehouses = WarehousesModel::query()->orderBy('id')->get();

        foreach ($warehouses as $warehouse) {
            $rows = $inventory->getInventoryReport((int)$warehouse->id);
            $attachments[] = [
                'type' => 'stringify',
                'name' => $this->fileName($warehouse->ware_house_name, $warehouse->id),
                'mime' => 'text/html',
                'content' => $this->render($warehouse->ware_house_name, $rows, $now)
            ];
        }

        return [
            'subject' => 'گزارش روزانه موجودی انبار - ' . jdate("Y/m/d H:i", $now->getTimestamp()),
            'body' => [
                'تاریخ گزارش' => jdate("Y/m/d H:i", $now->getTimestamp()),
                'تعداد گزارش انبار' => $this->number(count($attachments)),
                'توضیحات' => 'گزارش تفکیکی هر انبار در پیوست قرار دارد.'
            ],
            'attachments' => $attachments
        ];
    }

    private function fileName(string $warehouseName, int $id): string
    {
        $name = preg_replace('/[^\p{L}\p{N} _.-]/u', '_', $warehouseName) ?? 'warehouse';
        return "موجودی-{$name}-{$id}.html";
    }

    private function render(string $warehouseName, array $rows, DateTimeImmutable $now): string
    {
        $fields = [
            'real_entry' => 'ورود واقعی',
            'conversion_entry' => 'ورود تبدیل',
            'total_entry' => 'مجموع ورود',
            'real_exit' => 'خروج واقعی',
            'conversion_exit' => 'خروج تبدیل',
            'total_exit' => 'مجموع خروج',
            'physical_inventory' => 'فیزیکی',
            'total_reserved' => 'رزرو',
            'total_remaining' => 'آزاد'
        ];

        $summary = [];
        $detailRows = '';
        foreach ($rows as $item) {
            $key = $item['product_id'];
            if (!isset($summary[$key])) {
                $summary[$key] = [
                        'serial_number' => $item['serial_number'],
                        'product_label' => $item['product_label'],
                        'base_unit' => $item['base_unit']
                    ] + array_fill_keys(array_keys($fields), 0);
            }

            $ratio = (float)$item['convert_ratio'];
            foreach ($fields as $field => $label) {
                $summary[$key][$field] += $item[$field] * $ratio;
            }

            $packClass = $item['product_child_id'] ? 'child' : 'base';
            $detailRows .= '<tr><td>' . $this->escape($item['serial_number']) . '</td><td>' .
                $this->escape($item['product_label']) . '</td><td><span class="' . $packClass . '">' .
                $this->escape($item['packaging_label']) . '</span></td><td>' . $this->number($ratio) . '</td>';
            foreach ($fields as $field => $label) {
                $detailRows .= '<td>' . $this->number($item[$field]) . '</td>';
            }
            $detailRows .= '</tr>';
        }

        $summaryRows = '';
        foreach ($summary as $item) {
            $summaryRows .= '<tr><td>' . $this->escape($item['serial_number']) . '</td><td>' .
                $this->escape($item['product_label']) . '</td><td><span class="base">' .
                $this->escape($item['base_unit']) . '</span></td>';
            foreach ($fields as $field => $label) {
                $summaryRows .= '<td>' . $this->number($item[$field]) . '</td>';
            }
            $summaryRows .= '</tr>';
        }

        $headers = '';
        foreach ($fields as $label) {
            $headers .= '<th>' . $label . '</th>';
        }
        if ($detailRows === '') {
            $detailRows = '<tr><td colspan="13">ردیف دارای گردش یافت نشد.</td></tr>';
            $summaryRows = '<tr><td colspan="12">ردیفی یافت نشد.</td></tr>';
        }

        $title = $this->escape($warehouseName);
        $date = $this->escape(jdate('Y/m/d H:i', $now->getTimestamp()));
        return <<<HTML
<!DOCTYPE html>
<html lang="fa" dir="rtl">
<head>
<meta charset="UTF-8">
<title>گزارش موجودی {$title}</title>
<style>
body{font-family:Tahoma,Arial,sans-serif;color:#243447;margin:20px;font-size:13px}
h1,h2{color:#163b64} table{border-collapse:collapse;width:100%;margin:12px 0}
th,td{border:1px solid #d5dce5;padding:6px;text-align:center}
th{background:#163b64;color:white} .base,.child{padding:3px 7px;border-radius:4px}
.base{background:#dceaff;color:#174e9e}.child{background:#d8f3e5;color:#196b43}
.guide{background:#f4f6f8;padding:12px;line-height:2}
</style>
</head>
<body>
<h1>گزارش موجودی انبار {$title}</h1>
<p>زمان تهیه گزارش: {$date}</p>
<h2>موجودی به تفکیک بسته‌بندی</h2>
<table><thead><tr><th>کد محصول</th><th>محصول</th><th>بسته‌بندی</th><th>ضریب</th>{$headers}</tr></thead>
<tbody>{$detailRows}</tbody></table>
<h2>خلاصه بر اساس واحد اصلی محصول</h2>
<table><thead><tr><th>کد محصول</th><th>محصول</th><th>واحد اصلی</th>{$headers}</tr></thead>
<tbody>{$summaryRows}</tbody></table>
<div class="guide">
<h2>راهنمای گزارش</h2>
<p>واحد اصلی با ضریب یک و بسته‌بندی فرعی با ضریب تعداد واحد اصلی در هر بسته نمایش داده می‌شود.</p>
<p>ورود واقعی و خروج واقعی، گردش‌های غیرمرتبط با تبدیل بسته‌بندی هستند. ورود و خروج تبدیل، گردش داخلی ناشی از تغییر بسته‌بندی هستند.</p>
<p>مجموع ورود = ورود واقعی + ورود تبدیل. مجموع خروج = خروج واقعی + خروج تبدیل.</p>
<p>موجودی فیزیکی = مجموع ورود − مجموع خروج. موجودی آزاد = موجودی فیزیکی − رزرو.</p>
<p>در خلاصه، مقدار هر ردیف در ضریب آن ضرب می‌شود و فقط برای همان محصول جمع می‌شود. برای سنجش حجم تبدیل، یک سمت ورود یا خروج را بخوانید؛ جمع دو سمت دوباره‌شماری است.</p>
<p>گزارش وضعیت تجمعی زمان تهیه را نشان می‌دهد. ضرایب بر اساس محاسبات فعلی کنترلر موجودی هستند.</p>
</div>
</body></html>
HTML;
    }
}
