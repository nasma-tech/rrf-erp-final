<?php

$e = static function ($value): string {
    return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
};

$destinationText = implode(' / ', array_filter([
        $Destination['state'] ?? '',
        $Destination['city'] ?? '',
        $Destination['street'] ?? '',
]));

$documentDate = jdate('Y/m/d', $outbandDate);

$carPlate = '';

if (!empty($carInfoData)) {

    $carPlate = $fa($carInfoData['two_left_digit_plate'] ?? '') . ' ' .
            ($carInfoData['license_plate_letter'] ?? '') . ' ' .
            $fa($carInfoData['three_digit_plate'] ?? '') . ' - ' .
            $fa($carInfoData['two_right_digit_plate'] ?? '');

}

?>

<!DOCTYPE html>
<html lang="fa" dir="rtl">

<head>
    <meta charset="UTF-8">

    <style>
        body {
            font-family: xbriyaz;
            font-size: 11pt;
            color: #1a2b4a;
            direction: rtl;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        .header-table {
            margin-bottom: 8px;
        }

        .header-table td {
            vertical-align: middle;
        }

        .header-code {
            width: 25%;
            text-align: right;
            font-size: 9pt;
            line-height: 2;
        }

        .header-title {
            width: 55%;
            text-align: center;
        }

        .title-cell {
            background: #c9d9ea;
            border: 1px solid #2f4f7f;
            border-radius: 6px;
            text-align: center;
            font-size: 15pt;
            font-weight: bold;
            padding: 12px;
        }

        .header-logo {
            width: 20%;
            text-align: left;
        }

        .divider {
            border-bottom: 2px solid #2f4f7f;
            margin: 8px 0;
        }

        .box {
            border: 1px solid #2f4f7f;
            border-radius: 6px;
            margin-bottom: 8px;
            overflow: hidden;
        }

        .box-title {
            background: #c9d9ea;
            font-weight: bold;
            padding: 6px 10px;
            border-bottom: 1px solid #2f4f7f;
        }

        .field {
            padding: 10px;
            line-height: 2;
        }

        .line {
            border-bottom: 1px solid #7f9cc4;
            height: 15px;
        }

        .items th {
            background: #dfe8f3;
            border: 1px solid #2f4f7f;
            padding: 7px 6px;
            text-align: center;
            font-weight: bold;
        }

        .items td {
            border: 1px solid #7f9cc4;
            padding: 7px 6px;
            min-height: 24px;
            text-align: center;
        }

        .items .product-title {
            text-align: right;
        }

        .items .description {
            text-align: right;
        }

        .total-box {
            border: 1px solid #2f4f7f;
            border-radius: 6px;
            background: #dfe8f3;
            padding: 8px;
            margin-bottom: 8px;
        }

        .total-val {
            padding: 5px;
            text-align: right;
            line-height: 2;
        }

        .dots {
            border-bottom: 1px dotted #7f9cc4;
            height: 22px;
        }

        .signature-cell {
            height: 75px;
            padding: 10px;
            vertical-align: top;
        }

        .plate-box {
            border: 1px solid #2f4f7f;
            background: #f5f8fc;
            padding: 12px;
            border-radius: 5px;
            text-align: center;
            font-weight: bold;
            font-size: 16pt;
            direction: rtl;
        }

        .plate-label {
            font-size: 9pt;
            font-weight: normal;
            color: #526784;
            margin-bottom: 5px;
        }

        .empty-row {
            padding: 15px;
            text-align: center;
            color: #777;
        }

        .customer-info {
            line-height: 2.2;
        }
        /* جلوگیری از شکسته شدن بخش‌های کوچک */
        .total-box {
            page-break-inside: avoid;
        }

        /* عنوان هر بخش از محتوای آن جدا نشود */
        .box-title {
            page-break-after: avoid;
        }

        /* ردیف محصولات نصف نشود */
        .items tr {
            page-break-inside: avoid;
        }

        /* تکرار عنوان جدول محصولات در صفحه بعد */
        .items thead {
            display: table-header-group;
        }

        /* بخش امضا کاملاً یکپارچه باقی بماند */
        .signature-box {
            page-break-inside: avoid !important;
        }

        .signature-box table {
            page-break-inside: avoid !important;
        }

        .signature-box tr,
        .signature-box td {
            page-break-inside: avoid !important;
        }

        /* ارتفاع کافی برای امضا */
        .signature-box .signature-cell {
            height: 85px;
            vertical-align: top;
        }
    </style>
</head>

<body>

<!-- سربرگ -->

<table class="header-table">
    <tr>

        <td class="header-code">
            <strong>
                <?= $e($documentCode) ?>
            </strong>

            <br>

            تاریخ:
            <?= $fa($documentDate) ?>
        </td>

        <td class="header-title">
            <div class="title-cell">

                <?php if ($userType === 'warehouseKeeper'): ?>

                    حواله خروج از انبار

                <?php else: ?>

                    پکینگ لیست

                <?php endif; ?>

            </div>
        </td>

        <td class="header-logo">
            <img src="<?php echo $brandLogoPath; ?>"
                 alt="<?php echo htmlspecialchars($brandName); ?>" style="width: 100px; height: auto; max-height: 55px;">
        </td>

    </tr>
</table>

<div class="divider"></div>


<!-- مشخصات مشتری -->

<div class="box">

    <div class="box-title">
        مشخصات گیرنده / مشتری
    </div>

    <table>

        <tr>

            <td
                    style="width:50%; border-left:1px solid #2f4f7f"
                    class="field customer-info"
            >

                نام مشتری:

                <?= $e($customerName) ?>

                <div class="line"></div>

                <br>

                شماره فاکتور:

                <?= $fa($invoiceNumber) ?>

                <div class="line"></div>

            </td>

            <td
                    class="field"
                    style="width:50%;"
            >

                <?php if ($type === '1'): ?>

                    قیمت کل فاکتور جهت ارزیابی بیمه:

                    <br>

                    <strong>
                        <?= $fa(number_format($allSum)) ?> ریال
                    </strong>

                    <div class="line"></div>

                <?php endif; ?>

            </td>

        </tr>

    </table>

</div>


<!-- مشخصات بارنامه -->

<div class="box">

    <div class="box-title">
        مشخصات بارنامه و وسیله حمل
    </div>

    <table>

        <tr>

            <td
                    style="width:50%; border-left:1px solid #2f4f7f"
                    class="field"
            >

                نام و نام خانوادگی راننده:

                <strong>
                    <?= $e($DriverName) ?>
                </strong>

                <div class="line"></div>

                <br>

                کد ملی راننده:

                <?= $fa($driver_national_code) ?>

                <div class="line"></div>

                <br>

                شماره تماس راننده:

                <?= $fa($DriverNumber) ?>

                <div class="line"></div>

            </td>

            <td
                    class="field"
                    style="width:50%;"
            >

                <div class="plate-label">
                    شماره پلاک خودرو
                </div>

                <div class="plate-box">
                    <?= $e($carPlate) ?>
                </div>

                <br>

                مقصد:

                <strong>
                    <?= $e($destinationText) ?>
                </strong>

                <div class="line"></div>

                <br>

                نشانی مقصد:

                <?= nl2br($e($Destination['address'] ?? '')) ?>

                <div class="line"></div>

            </td>

        </tr>

    </table>

</div>


<!-- مشخصات اقلام -->

<div class="box">

    <div class="box-title">
        مشخصات اقلام
    </div>

    <table class="items">

        <thead>

        <tr>

            <th style="width:8%">
                ردیف
            </th>

            <th>
                شرح کالا
            </th>

            <th style="width:16%">
                مقدار
            </th>

            <th style="width:13%">
                واحد
            </th>

            <th style="width:22%">
                توضیحات
            </th>

        </tr>

        </thead>

        <tbody>

        <?php if (!empty($products)): ?>

            <?php foreach ($products as $index => $item): ?>

                <tr>

                    <td>
                        <?= $fa($index + 1) ?>
                    </td>

                    <td class="product-title">
                        <?= $e($item['title']) ?>
                    </td>

                    <td>
                        <?= $fa($formatAmount($item['allocation_amount'])) ?>
                    </td>

                    <td>
                        <?= $e($item['unite_name']) ?>
                    </td>

                    <td class="description">
                        &nbsp;
                    </td>

                </tr>

            <?php endforeach; ?>

        <?php else: ?>

            <tr>
                <td colspan="5" class="empty-row">
                    کالایی برای این پارت ثبت نشده است.
                </td>
            </tr>

        <?php endif; ?>

        </tbody>

    </table>

</div>


<!-- جمع مقادیر -->

<div class="total-box">

    <strong>
        جمع مقدار خروجی به تفکیک واحد:
    </strong>

    <table>

        <?php foreach ($totalsByUnit as $unit => $amount): ?>

            <tr>

                <td style="width:25%">

                    <?= $e($unit) ?>

                </td>

                <td style="width:75%">

                    <div class="total-val">
                        <?= $fa($formatAmount($amount)) ?>
                        <?= $e($unit) ?>
                    </div>
                </td>
            </tr>
        <?php endforeach; ?>
    </table>
</div>
<!-- توضیحات -->
<div class="box">
    <div class="box-title">
        توضیحات
    </div>
    <div style="padding:6px 10px">
        <div class="dots"></div>
        <div class="dots"></div>
        <div class="dots"></div>
    </div>
</div>

<!-- تایید و امضا -->

<div class="box signature-box">

    <div class="box-title">
        تایید و امضا
    </div>

    <table>

        <tr>

            <td
                    style="width:50%; border-left:1px solid #2f4f7f"
                    class="signature-cell"
            >
                امضای انباردار:

            </td>

            <td
                    style="width:50%"
                    class="signature-cell"
            >
                امضای مسئول حمل:

            </td>

        </tr>

    </table>

</div>

</body>
</html>