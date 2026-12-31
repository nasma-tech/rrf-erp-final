<?php

namespace App\Controllers\ProformaInvoice;

use App\Controllers\ExitWarehouse\ExitWarehouse;
use App\Controllers\PackagingConversion\PackagingConversion;
use App\Controllers\ProductPart\ProductPart;
use App\Controllers\salesTeam\salesTeam;
use App\Controllers\scheme\ControllerScheme;
use App\Controllers\WarehouseInventory\WarehouseInventory;
use App\Models\AddendumSaleContractsModel\AddendumSaleContractsModel;
use App\Models\AddressAnnouncementModel\AddressAnnouncementModel;
use App\Models\BankAccountModel\BankAccountModel;
use App\Models\BankModel\BankModel;
use App\Models\brandsModel\brandsModel;
use App\Models\CargoExitCarInfoModel\CargoExitCarInfoModel;
use App\Models\CargoExitModel\CargoExitModel;
use App\Models\ChargesDeductionsModel\ChargesDeductionsModel;
use App\Models\CityModel\CityModel;
use App\Models\CompaniesModel\CompaniesModel;
use App\Models\CountryModel\CountryModel;
use App\Models\marketersModel\marketersModel;
use App\Models\PackagingConversionModel\PackagingConversionModel;
use App\Models\PaymentAllocationModel\PaymentAllocationModel;
use App\Models\PriceSuggestionModel\PriceSuggestionModel;
use App\Models\ProductChildModel\ProductChildModel;
use App\Models\ProductExitPartsModel\ProductExitPartsModel;
use App\Models\ProductModel\ProductModel;
use App\Models\ProformaInvoiceApproveLogModel\ProformaInvoiceApproveLogModel;
use App\Models\ProformaInvoiceDetailsModel\ProformaInvoiceDetailsModel;
use App\Models\ProformaInvoiceLogModel\ProformaInvoiceLogModel;
use App\Models\ProformaInvoiceModel\ProformaInvoiceModel;
use App\Models\ProformaInvoiceProductsModel\ProformaInvoiceProductsModel;
use App\Models\ProformaInvoiceSettingsModel\ProformaInvoiceSettingsModel;
use App\Models\SalesTeamModel\SalesTeamModel;
use App\Models\StateModel\StateModel;
use App\Models\WarehousesModel\WarehousesModel;
use Matrix\Exception;
use Mpdf\MpdfException;
use Packages\Helpers\SaleProcessHelper;
use Packages\Http\Response;
use Packages\View\handleHttpErrorView;
use const Dom\VALIDATION_ERR;

class ProformaInvoice extends ControllerScheme
{
    const string singleName = 'پیشفاکتور';
    const string pluralName = 'پیشفاکتورها';
    protected string $defaultModel = ProformaInvoiceModel::class;
    public array $whiteListRole = [0, 2, 9, 12];

    public function main(): void
    {
        $query = ProformaInvoiceModel::query();
        $query = dataVisibility()->apply(
            $query,
            'ProformaInvoice',
            'user_id'
        );
        $proformaInvoices = $query
            ->withCount('paymentAllocation')
            ->get();
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            'vendors/js/tables/datatable/datatables.min',
            'vendors/js/tables/datatable/dataTables.bootstrap4.min',
            'vendors/js/tables/datatable/dataTables.buttons.min',
            'vendors/js/tables/datatable/buttons.html5.min',
            'vendors/js/tables/datatable/buttons.print.min',
            'vendors/js/tables/datatable/buttons.bootstrap.min',
            'vendors/js/tables/datatable/jszip.min',
            'vendors/js/tables/datatable/pdfmake.min',
            'vendors/js/tables/datatable/vfs_fonts',
            'vendors/js/tables/datatable/buttons.colVis.min',

        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                'list' => $proformaInvoices,
            ])->display('ProformaInvoice/ProformaInvoice.tpl');
    }

    public function createProformaInvoice($priceSuggestionId): void
    {
        $getPriceSuggestionData = PriceSuggestionModel::query()->find($priceSuggestionId);
        $invoiceSetting = ProformaInvoiceSettingsModel::query()
            ->where('brand_id', $getPriceSuggestionData->brand_id)
            ->first();
        $decodeInvoiceSetting = ((isset($invoiceSetting->charges_deductions_order)) ? json_decode($invoiceSetting->charges_deductions_order, true) : []);
        $result = [];
        foreach ($decodeInvoiceSetting as $item) {
            $chargesDeductions = ChargesDeductionsModel::query()->find($item['charges_deduction_id']);
            $result[] = [
                'charges_deduction_id' => $item['charges_deduction_id'],
                'title' => $chargesDeductions->title,
                'identifier' => $chargesDeductions->identifier,
                'coefficient' => $chargesDeductions->coefficient,
                'netSumMerge' => $item['netSumMerge'],
            ];
        }

        $saleTeam = new salesTeam();
        $userSalesTeam = array_keys($saleTeam->getUserSaleTeams(userObject()->userId));
        $saleTeam = SalesTeamModel::query();
        if (userObject()->roleId != 0) {
            $saleTeam = $saleTeam->whereIn('id', $userSalesTeam)->get();
        } else {
            $saleTeam = $saleTeam->get();
        }
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            'js/ProformaInvoice/add|edit-ProformaInvoice',
            'js/ProformaInvoice/one',
            'js/ProformaInvoice/two',
            'js/ProformaInvoice/three',
        ], [
            'css/ProformaInvoice/addOreditProformaInvoice/addOrEditProformaInvoice',
            'css/ProformaInvoice/addOreditProformaInvoice/one',
            'css/ProformaInvoice/addOreditProformaInvoice/two',
            'css/ProformaInvoice/addOreditProformaInvoice/three',
            'css/ProformaInvoice/addOreditProformaInvoice/four',
            'css/ProformaInvoice/add|edit-ProformaInvoice'
        ],
            [
                'priceSuggestionData' => $getPriceSuggestionData,
                'invoiceSetting' => $invoiceSetting,
                'brands' => brandsModel::query()->get(),
                'country' => CountryModel::query()->get(),
                'state' => StateModel::query()->where('country_id', $getPriceSuggestionData->country_id)->get(),
                'cities' => CityModel::query()->where('state_id', $getPriceSuggestionData->state_id)->get(),
                'salesTeam' => $saleTeam,
                'marketers' => marketersModel::query()->get(),
                'products' => ProductModel::query()->get(),
                'invoiceSettings' => $result,
            ]
        )->display('ProformaInvoice/add|edit-ProformaInvoice.tpl');
    }

    public function editIndex($id): void
    {
        $saleTeam = new salesTeam();
        $userSalesTeam = array_keys($saleTeam->getUserSaleTeams(userObject()->userId));
        $saleTeam = SalesTeamModel::query();
        if (userObject()->roleId != 0) {
            $saleTeam = $saleTeam->whereIn('id', $userSalesTeam)->get();
        } else {
            $saleTeam = $saleTeam->get();
        }
        $getData = ProformaInvoiceModel::query()->find($id);
        $getPriceSuggestionData = PriceSuggestionModel::query()->find($getData->price_suggestion_id);
        $invoiceSetting = ProformaInvoiceSettingsModel::query()->where('brand_id', $getData->brand_id)->first();
        $decodeInvoiceSetting = json_decode($invoiceSetting->charges_deductions_order, true);
        $result = [];
        foreach ($decodeInvoiceSetting as $item) {
            $chargesDeductions = ChargesDeductionsModel::query()->find($item['charges_deduction_id']);
            $result[] = [
                'charges_deduction_id' => $item['charges_deduction_id'],
                'title' => $chargesDeductions?->title,
                'identifier' => $chargesDeductions?->identifier,
                'coefficient' => $chargesDeductions?->coefficient,
                'netSumMerge' => $item['netSumMerge'],
            ];
        }
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->setModel($getData);
        view->ui([
            'js/ProformaInvoice/add|edit-ProformaInvoice',
            'js/ProformaInvoice/one',
            'js/ProformaInvoice/two',
            'js/ProformaInvoice/three',
        ], [
            'css/ProformaInvoice/addOreditProformaInvoice/addOrEditProformaInvoice',
            'css/ProformaInvoice/addOreditProformaInvoice/one',
            'css/ProformaInvoice/addOreditProformaInvoice/two',
            'css/ProformaInvoice/addOreditProformaInvoice/three',
            'css/ProformaInvoice/addOreditProformaInvoice/four',
            'css/ProformaInvoice/add|edit-ProformaInvoice'
        ], [
            'priceSuggestionData' => $getPriceSuggestionData,
            'brands' => brandsModel::query()->get(),
            'country' => CountryModel::query()->get(),
            'state' => StateModel::query()->where('country_id', $getData->country_id)->get(),
            'cities' => CityModel::query()->where('state_id', $getData->state_id)->get(),
            'invoiceProduct' => ProformaInvoiceProductsModel::query()->where('proforma_invoice_id', $id)->get(),
            'invoiceDetail' => ProformaInvoiceDetailsModel::query()->where('proforma_invoice_id', $id)->first(),
            'products' => ProductModel::query()->get(),
            'salesTeam' => $saleTeam,
            'invoiceSettings' => $result,
            'customerCompany' => CompaniesModel::query()->find($getData->company_id),
            'marketers' => marketersModel::query()->get(),
        ])->display('ProformaInvoice/add|edit-ProformaInvoice.tpl');
    }

    private function generateInvoiceNumber($id): string
    {
        $today = date('Y-m-d 00:00:00');
        $count = ProformaInvoiceModel::query()->where('created_at', '>=', $today)->count();
        return 'PI-' . jdate("Ymd") . $count . '-' . $id;
    }

    public function checkDiscount(int $saleTeamId, int $sumDiscount, int $sumInvoice): ?int
    {
        if ($sumDiscount <= 0 || $sumInvoice <= 0) {
            return null;
        }
        $saleTeam = SalesTeamModel::query()->find($saleTeamId);
        if (!$saleTeam) {
            return null;
        }
        $percentDiscount = ($sumDiscount / $sumInvoice) * 100;
        $policies = json_decode($saleTeam->discount_policy, true);
        if (empty($policies)) {
            return null;
        }
        $matchedPolicy = collect($policies)->first(function ($policy) use ($percentDiscount) {
            return $percentDiscount >= $policy['from']
                && $percentDiscount < $policy['to'];
        });
        return isset($matchedPolicy['user'])
            ? (int)$matchedPolicy['user']
            : null;
    }

    public function add(): void
    {
        csrf->csrfValidate();

        $data = $this->requestArray();

        $this->checkRequired([
            'productList' => 'محصولات انتخاب نشده اند'
        ], $data);

        $addProformaInvoice = $this->addMethod(
            priceSuggestionId: $data['price_suggestion_id'],
            contactId: $data['contact_id'],
            contactProjectFollowupId: $data['contact_project_followup_id'],
            deliveryDate: $data['delivery_date'],
            brandId: $data['brand_id'],
            countryId: $data['country_id'],
            stateId: $data['state_id'],
            cityId: $data['city_id'],
            dayValidity: $data['day_validity'],
            productList: $data['productList'],
            paymentTerms: $data['payment_terms'],
            bottomInvoiceText: $data['bottom_invoice_text'],
            sampleInvoice: $data['sample_invoice'] ?? 0,
            needFactor: $data['need_factor'] ?? 0,
            companyId: !empty($data['customer_company_id']) ? $data['customer_company_id'] : null,
            saleTeamId: $data['sale_team_id'] ?? null,
            marketerId: $data['marketer_id'] ?? null,
            marketerCommission: $data['marketer_commission'] ?? null,
            chargesDeductionCheckBox: $data['chargesDeductionCheckBox'] ?? []
        );

        if ($addProformaInvoice) {
            $this->successCallBack(
                '/ProformaInvoice/main',
                "پیشفاکتور با شماره {$addProformaInvoice->invoice_number} با موفقیت ثبت شد."
            );
        } else {
            $this->failedCallBack(
                "/ProformaInvoice/createProformaInvoice/{$data['price_suggestion_id']}",
                'خطا در ثبت اطلاعات پیشفاکتور'
            );
        }
    }

    public function addMethod(
        int|string            $priceSuggestionId,
        int|string            $contactId,
        int|string            $contactProjectFollowupId,
        int|string|null       $deliveryDate,
        int|string            $brandId,
        int|string            $countryId,
        int|string            $stateId,
        int|string            $cityId,
        int|string|null       $dayValidity,
        array                 $productList,
        string|null           $paymentTerms,
        string|null           $bottomInvoiceText,
        int|string            $sampleInvoice = 0,
        int|string            $needFactor = 0,
        int|string|null       $companyId = null,
        int|string|null       $saleTeamId = null,
        int|string|null       $marketerId = null,
        int|float|string|null $marketerCommission = null,
        array                 $chargesDeductionCheckBox = [],
        int|string|null       $userId = null,
    ): ProformaInvoiceModel|false
    {
        if (is_null($userId)) {
            $userId = userObject()->userId;
        }

        $makeProformaInvoiceData = [
            'sample_invoice' => $sampleInvoice,
            'need_factor' => $needFactor,
            'price_suggestion_id' => $priceSuggestionId,
            'contact_id' => $contactId,
            'company_id' => $companyId,
            'contact_project_followup_id' => $contactProjectFollowupId,
            'delivery_date' => $deliveryDate,
            'brand_id' => $brandId,
            'sale_team_id' => $saleTeamId,
            'country_id' => $countryId,
            'state_id' => $stateId,
            'city_id' => $cityId,
            'marketer_id' => $marketerId,
            'marketer_commission' => $marketerCommission,
            'day_validity' => $dayValidity,
            'day_validity_timestamp' => time() + ($dayValidity * 86400),
            'user_id' => $userId,
        ];

        $addProformaInvoice = ProformaInvoiceModel::query()->create($makeProformaInvoiceData);

        if (!$addProformaInvoice) {
            return false;
        }

        $addProformaInvoice->update([
            'invoice_number' => $this->generateInvoiceNumber($addProformaInvoice->id)
        ]);

        $brandId = $addProformaInvoice->brand_id;

        $proformaInvoiceSettings = ProformaInvoiceSettingsModel::query()
            ->where('brand_id', $brandId)
            ->first();

        $decodeChargesDeductions = json_decode(
            $proformaInvoiceSettings->charges_deductions_order ?? "[]",
            true
        );

        $makeChargesDeductions = [];

        foreach ($decodeChargesDeductions as $item) {

            $chargesDeductionsInfo = ChargesDeductionsModel::query()
                ->find($item['charges_deduction_id']);

            if (
                $chargesDeductionsInfo &&
                in_array(
                    $chargesDeductionsInfo->identifier,
                    $chargesDeductionCheckBox
                )
            ) {
                $makeChargesDeductions[] = [
                    'netSumMerge' => $item['netSumMerge'] ?? false,
                    'charges_deduction_id' => $item['charges_deduction_id'],
                    'title' => $chargesDeductionsInfo->title,
                    'coefficient' => $chargesDeductionsInfo->coefficient,
                    'identifier' => $chargesDeductionsInfo->identifier,
                ];
            }
        }

        $invoice_sum = 0;
        $invoice_sum_discount = 0;
        $invoice_net_sum = 0;


        foreach ($productList as $item) {

            /*
            |--------------------------------------------------------------------------
            | Product
            |--------------------------------------------------------------------------
            */

            $productInfo = ProductModel::query()
                ->findOrFail($item['product_id']);

            /*
            |--------------------------------------------------------------------------
            | Product packaging
            |--------------------------------------------------------------------------
            */

            $productChild = null;

            if (!empty($item['product_child_id'])) {

                $productChild = ProductChildModel::query()
                    ->where('id', $item['product_child_id'])
                    ->where('product_id', $productInfo->id)
                    ->firstOrFail();
            }

            /*
            |--------------------------------------------------------------------------
            | Base unit price
            |--------------------------------------------------------------------------
            |
            | اگر بسته‌بندی انتخاب شده باشد قیمت پایه از بسته‌بندی گرفته می‌شود.
            | در غیر این صورت قیمت پایه محصول اصلی استفاده می‌شود.
            |
            */

            $baseUnitPrice = $productChild
                ? $productChild->sale_price
                : $productInfo->sale_price;

            /*
            |--------------------------------------------------------------------------
            | Main product unit
            |--------------------------------------------------------------------------
            |
            | واحد ذخیره‌شده همیشه واحد اصلی محصول است؛
            | حتی اگر بسته‌بندی انتخاب شده باشد.
            |
            */

            $unitId = $productInfo->measurement_unit_id;

            /*
            |--------------------------------------------------------------------------
            | Normalize values
            |--------------------------------------------------------------------------
            */

            $amount = persianTextNormalizer->persianNumberToEnglish(
                numberNormalizer->removePriceSeparator($item['product_amount'] ?? 0)
            );

            $unitPrice = persianTextNormalizer->persianNumberToEnglish(
                numberNormalizer->removePriceSeparator($baseUnitPrice)
            );

            $unitPriceEdit = persianTextNormalizer->persianNumberToEnglish(
                numberNormalizer->removePriceSeparator($item['product_unit_price'] ?? 0)
            );

            $discountUnitAmount = persianTextNormalizer->persianNumberToEnglish(
                numberNormalizer->removePriceSeparator($item['discount_unit_amount'] ?? 0)
            );

            $discountAmount = numberNormalizer->removePriceSeparator(
                $item['discount_amount'] ?? 0
            );

            $totalUnitPrice = numberNormalizer->removePriceSeparator(
                $item['unit_price_after_discount'] ?? 0
            );

            /*
            |--------------------------------------------------------------------------
            | Discount calculation
            |--------------------------------------------------------------------------
            */

            $unitDiscount = 0;

            if (($item['discount_type'] ?? '') == 'percentage') {

                $unitDiscount = (
                    $discountUnitAmount * $unitPriceEdit / 100
                );

            } else if (($item['discount_type'] ?? '') == 'cash') {

                $unitDiscount = $discountUnitAmount;

            }

            /*
            |--------------------------------------------------------------------------
            | Invoice product data
            |--------------------------------------------------------------------------
            */

            $invoiceProduct = [
                'proforma_invoice_id' => $addProformaInvoice->id,

                'product_id' => $productInfo->id,

                'product_child_id' => $productChild?->id,

                'unit_id' => $unitId,

                'amount' => $amount,

                // قیمت پایه محصول یا بسته‌بندی انتخاب‌شده
                'unit_price' => $unitPrice,

                // قیمت ویرایش‌شده توسط کاربر
                'unit_price_edit' => $unitPriceEdit,

                'sum_unit_price' => $unitPriceEdit * $amount,

                'discount_type' => ($item['discount_type'] ?? '') ?: 'noDiscount',

                'discount_unit_amount' => $discountUnitAmount,

                'discount_unit_amount_cash' => $unitDiscount,

                'discount_amount' => $discountAmount,

                'total_unit_price' => $totalUnitPrice,

                'total_product_price' => $amount * $totalUnitPrice,
            ];

            /*
            |--------------------------------------------------------------------------
            | Invoice totals
            |--------------------------------------------------------------------------
            */

            $invoice_sum += $amount * $unitPrice;

            $invoice_sum_discount += $unitDiscount * $amount;

            $invoice_net_sum += $totalUnitPrice * $amount;

            /*
            |--------------------------------------------------------------------------
            | Save invoice product
            |--------------------------------------------------------------------------
            */

            ProformaInvoiceProductsModel::query()->create($invoiceProduct);
        }

        /*
        |--------------------------------------------------------------------------
        | Charges and deductions
        |--------------------------------------------------------------------------
        */

        $invoice_sum_tax_details = [];

        $mergeToNetSum = 0;

        foreach ($makeChargesDeductions as $row) {

            if ($row['netSumMerge']) {

                $calculate = $invoice_net_sum * ($row['coefficient'] - 1);

                $mergeToNetSum += $calculate;

                $invoice_sum_tax_details[] = [
                    'charges_deduction_id' => $row['charges_deduction_id'],
                    'calculate' => $calculate,
                    'coefficient' => round(($row['coefficient'] - 1), 2)
                ];
            }
        }

        $sumTaxMergeToNetSum = $invoice_net_sum + $mergeToNetSum;

        $sumTaxAfterMerge = 0;

        foreach ($makeChargesDeductions as $row) {

            if (!$row['netSumMerge']) {

                $calculate = $sumTaxMergeToNetSum * ($row['coefficient'] - 1);

                $sumTaxAfterMerge += $calculate;

                $invoice_sum_tax_details[] = [
                    'charges_deduction_id' => $row['charges_deduction_id'],
                    'calculate' => $calculate,
                    'coefficient' => round(($row['coefficient'] - 1), 2)
                ];
            }
        }

        $invoice_sum_tax = $mergeToNetSum + $sumTaxAfterMerge;

        $invoice_sum_total = $invoice_net_sum + $invoice_sum_tax;

        /*
        |--------------------------------------------------------------------------
        | Invoice details
        |--------------------------------------------------------------------------
        */

        $makeProformaInvoiceDetail = [
            'proforma_invoice_id' => $addProformaInvoice->id,
            'charges_deductions' => json_encode(
                $makeChargesDeductions,
                JSON_UNESCAPED_UNICODE
            ),
            'invoice_sum' => $invoice_sum,
            'invoice_sum_discount' => $invoice_sum_discount,
            'invoice_net_sum' => $invoice_net_sum,
            'invoice_sum_tax' => $invoice_sum_tax,
            'invoice_sum_tax_details' => json_encode(
                $invoice_sum_tax_details,
                JSON_UNESCAPED_UNICODE
            ),
            'invoice_sum_total' => $invoice_sum_total,
            'payment_terms' => $paymentTerms,
            'bottom_invoice_text' => $bottomInvoiceText,
        ];

        $addProformaInvoiceDetail = ProformaInvoiceDetailsModel::query()
            ->create($makeProformaInvoiceDetail);

        if ($addProformaInvoiceDetail) {
            $userInvoiceConfirmer = $this->checkDiscount($saleTeamId, $invoice_sum_discount, $invoice_sum);
            if ($userInvoiceConfirmer > 0) {
                if ($userInvoiceConfirmer != userObject()->userId) {
                    $addProformaInvoice->update([
                        'status' => 0
                    ]);
                }
            }
            return $addProformaInvoice;
        }
        return false;
    }


    private function invoiceLog($invoiceId): bool
    {
        $invoice = ProformaInvoiceModel::query()->findOrFail($invoiceId)->toArray();
        $invoiceProduct = ProformaInvoiceProductsModel::query()->where('proforma_invoice_id', $invoiceId)->get()->toArray();
        $invoiceDetail = ProformaInvoiceDetailsModel::query()->where('proforma_invoice_id', $invoiceId)->get()->toArray();
        $makeData = [
            'proforma_invoice_id' => $invoiceId,
            'ProformaInvoice' => json_encode($invoice, JSON_UNESCAPED_UNICODE),
            'ProformaInvoiceProducts' => json_encode($invoiceProduct, JSON_UNESCAPED_UNICODE),
            'ProformaInvoiceDetails' => json_encode($invoiceDetail, JSON_UNESCAPED_UNICODE),
            'user_id' => userObject()->userId,
        ];
        $addLog = ProformaInvoiceLogModel::query()->create($makeData);
        if ($addLog) {
            return true;
        }
        return false;
    }

    public function edit($id): void
    {
        csrf->csrfValidate();
        try {
            $find = ProformaInvoiceModel::query()->findOrFail($id);
            $data = $this->requestArray();
            $this->checkRequired([
                'productList' => 'محصولات انتخاب نشده اند'
            ], $data);
            $toNumber = static function ($value): float {
                $value = $value ?? 0;
                return (float)persianTextNormalizer->persianNumberToEnglish(
                    numberNormalizer->removePriceSeparator((string)$value)
                );
            };
            $connection = $find->getConnection();
            $connection->beginTransaction();
            try {
                if (!$this->invoiceLog($find->id)) {
                    throw new \RuntimeException(
                        'خطا در ثبت تاریخچه پیش‌فاکتور.'
                    );
                }
                $dayValidity = (int)($data['day_validity'] ?? 0);
                $makeProformaInvoiceData = [
                    'need_factor' => $data['need_factor'] ?? 0,
                    'company_id' => $data['customer_company_id'] ?: null,
                    'contact_project_followup_id' => $data['contact_project_followup_id'] ?? null,
                    'delivery_date' => $data['delivery_date'] ?? null,
                    'brand_id' => $data['brand_id'],
                    'sale_team_id' => $data['sale_team_id'] ?? null,
                    'country_id' => $data['country_id'] ?? null,
                    'state_id' => $data['state_id'] ?? null,
                    'city_id' => $data['city_id'] ?? null,
                    'marketer_id' => $data['marketer_id'] ?? null,
                    'marketer_commission' => $data['marketer_commission'] ?? null,
                    'day_validity' => $dayValidity,
                    'day_validity_timestamp' => time() + ($dayValidity * 86400),
                ];
                if (!$find->update($makeProformaInvoiceData)) {
                    throw new \RuntimeException(
                        'خطا در ویرایش اطلاعات اصلی پیش‌فاکتور.'
                    );
                }
                $proformaInvoiceSettings = ProformaInvoiceSettingsModel::query()
                    ->where('brand_id', $find->brand_id)
                    ->first();
                $decodeChargesDeductions = json_decode(
                    $proformaInvoiceSettings->charges_deductions_order ?? '[]',
                    true
                ) ?? [];
                $chargesDeductionCheckBox = $data['chargesDeductionCheckBox'] ?? [];
                $makeChargesDeductions = [];
                foreach ($decodeChargesDeductions as $item) {
                    $chargesDeductionId = $item['charges_deduction_id'] ?? null;
                    if (!$chargesDeductionId) {
                        continue;
                    }
                    $chargesDeductionsInfo = ChargesDeductionsModel::query()
                        ->find($chargesDeductionId);
                    if (!$chargesDeductionsInfo) {
                        continue;
                    }

                    if (in_array(
                        $chargesDeductionsInfo->identifier,
                        $chargesDeductionCheckBox,
                        true
                    )) {

                        $makeChargesDeductions[] = [
                            'netSumMerge' => filter_var(
                                $item['netSumMerge'] ?? false,
                                FILTER_VALIDATE_BOOLEAN
                            ),
                            'charges_deduction_id' => $chargesDeductionId,
                            'title' => $chargesDeductionsInfo->title,
                            'coefficient' => (float)$chargesDeductionsInfo->coefficient,
                            'identifier' => $chargesDeductionsInfo->identifier,
                        ];
                    }
                }

                // محاسبه و ذخیره محصولات پیش‌فاکتور

                $invoice_sum = 0;
                $invoice_sum_discount = 0;
                $invoice_net_sum = 0;

                foreach ($data['productList'] ?? [] as $item) {
                    $productId = $item['product_id'] ?? null;
                    if (!$productId) {
                        throw new \RuntimeException(
                            'شناسه یکی از محصولات معتبر نیست.'
                        );
                    }
                    $productInfo = ProductModel::query()->findOrFail($productId);
                    $productChild = null;
                    if (!empty($item['product_child_id'])) {
                        $productChild = ProductChildModel::query()
                            ->where('id', $item['product_child_id'])
                            ->where('product_id', $productId)
                            ->firstOrFail();
                    }
                    $baseUnitPrice = $productChild ? $productChild->sale_price : $productInfo->sale_price;

                    $unitId = $productInfo->measurement_unit_id;

                    $amount = $toNumber(
                        $item['product_amount'] ?? 0
                    );

                    if ($amount <= 0) {
                        throw new \RuntimeException(
                            'تعداد محصولات باید بیشتر از صفر باشد.'
                        );
                    }

                    $unitPrice = $toNumber(
                        $item['product_unit_price'] ?? 0
                    );

                    $discountType = $item['discount_type'] ?? 'noDiscount';

                    $discountUnitAmount = $toNumber(
                        $item['discount_unit_amount'] ?? 0
                    );

                    $unitDiscount = 0;

                    if ($discountType === 'percentage') {

                        $unitDiscount = $unitPrice * $discountUnitAmount / 100;

                    } elseif ($discountType === 'cash') {

                        $unitDiscount = $discountUnitAmount;

                    } else {

                        $discountType = 'noDiscount';
                    }

                    $unitDiscount = min(
                        max($unitDiscount, 0),
                        $unitPrice
                    );

                    $unitPriceAfterDiscount = $unitPrice - $unitDiscount;

                    $sumUnitPrice = $unitPrice * $amount;

                    $discountAmount = $unitDiscount * $amount;

                    $totalProductPrice = $unitPriceAfterDiscount * $amount;

                    $invoice_sum += $sumUnitPrice;
                    $invoice_sum_discount += $discountAmount;
                    $invoice_net_sum += $totalProductPrice;

                    $productData = [
                        'proforma_invoice_id' => $find->id,
                        'product_id' => $productId,
                        'product_child_id' => $productChild?->id,
                        'unit_id' => $unitId,
                        'unit_price' => $baseUnitPrice,
                        'amount' => $amount,
                        'unit_price_edit' => $unitPrice,
                        'sum_unit_price' => $sumUnitPrice,
                        'discount_type' => $discountType,
                        'discount_unit_amount' => $discountUnitAmount,
                        'discount_unit_amount_cash' => $unitDiscount,
                        'discount_amount' => $discountAmount,
                        'total_unit_price' => $unitPriceAfterDiscount,
                        'total_product_price' => $totalProductPrice,
                    ];

                    // جستجوی محصول موجود در همین پیش‌فاکتور
                    $existingProductQuery = ProformaInvoiceProductsModel::query()
                        ->where('proforma_invoice_id', $find->id)
                        ->where('product_id', $productId);

                    if ($productChild) {
                        $existingProductQuery->where(
                            'product_child_id',
                            $productChild->id
                        );

                    } else {
                        $existingProductQuery->whereNull(
                            'product_child_id'
                        );
                    }

                    $existingProduct = $existingProductQuery->first();

                    if ($existingProduct) {
                        if (!$existingProduct->update($productData)) {
                            throw new \RuntimeException(
                                'خطا در ویرایش محصول پیش‌فاکتور.'
                            );
                        }

                    } else {
                        $newProduct = ProformaInvoiceProductsModel::query()->create($productData);
                        if (!$newProduct) {
                            throw new \RuntimeException(
                                'خطا در ثبت محصول جدید.'
                            );
                        }
                    }
                }
                // محاسبه عوارض و کسورات
                $invoice_sum_tax_details = [];
                $mergeToNetSum = 0;
                foreach ($makeChargesDeductions as $row) {
                    if ($row['netSumMerge']) {
                        $calculate = $invoice_net_sum * ($row['coefficient'] - 1);
                        $mergeToNetSum += $calculate;
                        $invoice_sum_tax_details[] = [
                            'charges_deduction_id' => $row['charges_deduction_id'],
                            'calculate' => $calculate,
                            'coefficient' => round(
                                $row['coefficient'] - 1,
                                2
                            ),
                        ];
                    }
                }
                $sumTaxMergeToNetSum = $invoice_net_sum + $mergeToNetSum;
                $sumTaxAfterMerge = 0;
                foreach ($makeChargesDeductions as $row) {
                    if (!$row['netSumMerge']) {
                        $calculate = $sumTaxMergeToNetSum * (
                                $row['coefficient'] - 1
                            );
                        $sumTaxAfterMerge += $calculate;
                        $invoice_sum_tax_details[] = [
                            'charges_deduction_id' => $row['charges_deduction_id'],
                            'calculate' => $calculate,
                            'coefficient' => round(
                                $row['coefficient'] - 1,
                                2
                            ),
                        ];
                    }
                }

                $invoice_sum_tax = $mergeToNetSum + $sumTaxAfterMerge;

                $invoice_sum_total = $invoice_net_sum + $invoice_sum_tax;
                $makeProformaInvoiceDetail = [
                    'expert_alias_name' => $data['expert_alias_name'] ?? null,
                    'charges_deductions' => json_encode(
                        $makeChargesDeductions,
                        JSON_UNESCAPED_UNICODE
                    ),
                    'invoice_sum' => $invoice_sum,
                    'invoice_sum_discount' => $invoice_sum_discount,
                    'invoice_net_sum' => $invoice_net_sum,
                    'invoice_sum_tax' => $invoice_sum_tax,
                    'invoice_sum_tax_details' => json_encode(
                        $invoice_sum_tax_details,
                        JSON_UNESCAPED_UNICODE
                    ),
                    'invoice_sum_total' => $invoice_sum_total,
                    'payment_terms' => $data['payment_terms'] ?? null,
                    'bottom_invoice_text' => $data['bottom_invoice_text'] ?? null,
                ];
                $userInvoiceConfirm = $this->checkDiscount($data['sale_team_id'], $invoice_sum_discount, $invoice_sum);
                if ($userInvoiceConfirm > 0) {
                    if ($userInvoiceConfirm != userObject()->userId) {
                        $find->update([
                            'status' => 0
                        ]);
                    }
                }

                $editProformaInvoiceDetail = ProformaInvoiceDetailsModel::query()
                    ->where('proforma_invoice_id', $find->id)
                    ->first();

                if ($editProformaInvoiceDetail) {
                    if (!$editProformaInvoiceDetail->update(
                        $makeProformaInvoiceDetail
                    )) {
                        throw new \RuntimeException(
                            'خطا در ویرایش جزئیات پیش‌فاکتور.'
                        );
                    }

                } else {

                    $makeProformaInvoiceDetail['proforma_invoice_id'] = $find->id;

                    $newDetail = ProformaInvoiceDetailsModel::query()
                        ->create($makeProformaInvoiceDetail);

                    if (!$newDetail) {
                        throw new \RuntimeException(
                            'خطا در ثبت جزئیات پیش‌فاکتور.'
                        );
                    }
                }
                $connection->commit();
            } catch (\Throwable $e) {
                $connection->rollBack();
                throw $e;
            }
            if ($find->contract) {
                $makeAddendumData = [
                    'sale_contract_id' => $find->contract->id,
                    'addendum_date' => time(),
                    'user_id' => userObject()->userId,
                ];
                AddendumSaleContractsModel::query()->create($makeAddendumData);
                $this->successCallBack("/SaleContracts/saleContractDetail/{$find->contract->id}", 'الحاقیه قراداد با موفقیت ثبت شد.'
                );
            } else {
                $this->successCallBack("/ProformaInvoice/main", 'پیش‌فاکتور با موفقیت ویرایش شد.');
            }
        } catch (\Throwable $e) {
            $this->failedCallBack(
                "/ProformaInvoice/editIndex/{$id}",
                'خطا در ویرایش پیش‌فاکتور: ' . $e->getMessage()
            );
        }
    }

    public function process(int $invoiceId): void
    {
        $getData = ProformaInvoiceModel::query()
            ->with([
                'invoiceDetail',
                'invoiceProduct',
                'invoiceLog',
                'contract',
                'exitProductData.addressAnnouncement.cargoExit',
                'exitProductData.addressAnnouncement.cargoExit.cargoExitInfo',
            ])
            ->withCount('invoiceProduct')
            ->withCount('invoiceLog')
            ->find($invoiceId);
        $getConfirmUser = $this->checkDiscount($getData->sale_team_id, $getData->invoiceDetail->invoice_sum_discount, $getData->invoiceDetail->invoice_sum);
        $_ENV['APP_DEBUG'] = 1;
        if ($getData && ($getData->status == 1 || userObject()->userId == $getConfirmUser)) {
            $scripts = [
                'vendors/js/tables/datatable/datatables.min',
                'vendors/js/tables/datatable/dataTables.bootstrap4.min',
                'vendors/js/tables/datatable/dataTables.buttons.min',
                'vendors/js/tables/datatable/buttons.html5.min',
                'vendors/js/tables/datatable/buttons.print.min',
                'vendors/js/tables/datatable/buttons.bootstrap.min',
                'vendors/js/tables/datatable/jszip.min',
                'vendors/js/tables/datatable/pdfmake.min',
                'vendors/js/tables/datatable/vfs_fonts',
                'vendors/js/tables/datatable/buttons.colVis.min',
                'vendors/js/charts/apexcharts4.min',
                'js/ProformaInvoice/process-ProformaInvoice',
            ];
            //*********************** steps configs ***********************//
            $stepsConfig = [
                [
                    'title' => 'خلاصه پیش فاکتور',
                    'description' => 'مشاهده اطلاعات و جزئیات پیش فاکتور صادر شده',
                    'icon' => 'bx-file',
                    'stepFile' => 'view/ProformaInvoice/processSteps/stepOne.tpl',
                    'scriptFile' => 'js/ProformaInvoice/processSteps/stepOne',
                ],
                [
                    'title' => 'قرارداد فروش',
                    'description' => 'مشاهده واریزی ها و تایید ها جهت تبدیل به قرارداد',
                    'icon' => 'bx-file-blank',
                    'stepFile' => 'view/ProformaInvoice/processSteps/stepTwo.tpl',
                    'scriptFile' => 'js/ProformaInvoice/processSteps/stepTwo',
                ],
                [
                    'title' => 'تخصیص محصول',
                    'description' => 'تعیین و تخصیص محصولات به پیش فاکتور',
                    'icon' => 'bx-package',
                    'stepFile' => 'view/ProformaInvoice/processSteps/stepThree.tpl',
                    'scriptFile' => 'js/ProformaInvoice/processSteps/stepThree',
                    'conditions' => [
                        [
                            'condition' => $getData->contract,
                            'errorLabel' => 'warning',
                            'errorMessage' => "در انتظار تبدیل به قرارداد"
                        ],
                        [
                            'condition' => (in_array(userObject()->roleId, $this->whiteListRole)),
                            'errorLabel' => 'warning',
                            'errorMessage' => "عدم دسترسی و نمایش"
                        ]
                    ]
                ],
                [
                    'title' => 'اعلام خروج',
                    'description' => 'ثبت درخواست خروج و اعلام آمادگی بار برای ارسال',
                    'icon' => 'bx-log-out',
                    'stepFile' => 'view/ProformaInvoice/processSteps/stepFour.tpl',
                    'scriptFile' => 'js/ProformaInvoice/processSteps/stepFour',
                    'conditions' => [
                        [
                            'condition' => $getData->contract,
                            'errorLabel' => 'warning',
                            'errorMessage' => "در انتظار تبدیل به قرارداد"
                        ]
                    ]
                ],
                [
                    'title' => 'اعلام آدرس',
                    'description' => 'ثبت آدرس مقصد جهت ارسال و تحویل بار',
                    'icon' => 'bx-map',
                    'stepFile' => 'view/ProformaInvoice/processSteps/stepFive.tpl',
                    'scriptFile' => 'js/ProformaInvoice/processSteps/stepFive',
                    'conditions' => [
                        [
                            'condition' => $getData->contract,
                            'errorLabel' => 'warning',
                            'errorMessage' => "در انتظار تبدیل به قرارداد"
                        ]
                    ]
                ],
                [
                    'title' => 'خروج بار',
                    'description' => 'ثبت و پیگیری عملیات خروج و ارسال بار',
                    'icon' => 'bx-truck',
                    'stepFile' => 'view/ProformaInvoice/processSteps/stepSix.tpl',
                    'scriptFile' => 'js/ProformaInvoice/processSteps/stepSix',
                    'conditions' => [
                        [
                            'condition' => $getData->contract,
                            'errorLabel' => 'warning',
                            'errorMessage' => "در انتظار تبدیل به قرارداد"
                        ]
                    ]
                ],
            ];
            //*********************** steps configs ***********************//
            //*********************** sections configs ***********************//
            $sectionsConfig = [
                "mainSections" => [
                    [
                        "name" => "summaryProcess",
                        "title" => "خلاصه وضعیت",
                        "activeStep" => true,
                        "description" => "نمای کلی از وضعیت پیش فاکتور و میزان پیشرفت فرآیند",
                        "icon" => "bx-dashboard info",
                        "sectionFile" => "view/ProformaInvoice/sectionsProcess/summaryProcess-sectionsProcess.tpl",
                        "scriptFile" => "js/ProformaInvoice/sectionsProcess/summaryProcess-sectionsProcess",
                        "variables" => [
                            "invoiceLog" => $getData->invoiceLog,
                            "paymentPercentage" => (function () use ($getData) {
                                $invoiceSumPrice = $getData->invoiceDetail->invoice_sum_total ?? 0;
                                $paymentAllocation = $getData->paymentAllocation ? $getData->paymentAllocation->where('status', 1)->sum('payment_amount') : 0;
                                $remaining = max(0, $invoiceSumPrice - $paymentAllocation);
                                $percent = $invoiceSumPrice > 0 ? round(($paymentAllocation * 100) / $invoiceSumPrice) : 0;
                                return [
                                    'invoicePrice' => $invoiceSumPrice,
                                    'payment' => $paymentAllocation,
                                    'remianing' => $remaining,
                                    'percent' => $percent,
                                ];
                            })(),
                            'paymentType' => (function () use ($getData) {
                                $type = 4;
                                $creditSalesmethod = [1, 5];
                                if ($getData->paymentAllocation) {
                                    $hasCash = false;
                                    $hasCheque = false;
                                    foreach ($getData->paymentAllocation->where('status', 1) as $item) {
                                        if ($item->payment) {

                                            if (in_array($item->payment->payment_method_id, $creditSalesmethod)) {
                                                $hasCheque = true;
                                            } else {
                                                $hasCash = true;
                                            }
                                        } else {
                                            $hasCash = true;
                                        }
                                    }
                                    if ($hasCash && $hasCheque) {
                                        $type = 3;
                                    } elseif ($hasCheque) {
                                        $type = 2;
                                    } elseif ($hasCash) {
                                        $type = 1;
                                    }
                                }
                                return $type;
                            })()
                        ]
                    ],
                    [
                        "name" => "salesProcess",
                        "title" => "فرآیند فروش",
                        "description" => "مشاهده و مدیریت مراحل اجرایی فرآیند فروش",
                        "icon" => "bx-shopping-bag success",
                        "sectionFile" => "view/ProformaInvoice/sectionsProcess/salesProcess-sectionsProcess.tpl",
                        "scriptFile" => "js/ProformaInvoice/sectionsProcess/salesProcess-sectionsProcess",
                        "variables" => [
                            "contact" => $getData->contact ?? [],
                            "company" => $getData->company ?? [],
                            "expert" => $getData->expert ?? [],
                            "saleTeam" => $getData->saleTeam ?? [],
                            "brand" => $getData->brand ?? [],
                            "state" => $getData->state ?? [],
                            'countries' => countryModel::query()->get() ?? [],
                            'states' => StateModel::query()->where('country_id', 102)->get() ?? [],
                            "city" => $getData->city ?? [],
                            "showAddPartButton" => false,
                            "getAllocationData" => $this->getAllocationData($getData->id),
                            "productPart" => $getData->productPart ?? [],
                            'packagingConversions' => PackagingConversionModel::query()
                                ->with([
                                    'warehouse',
                                    'product',
                                    'measurementUnit',
                                    'sourceProductChild' => fn($query) => $query->withTrashed(),
                                    'targetProductChild' => fn($query) => $query->withTrashed()
                                ])
                                ->where('proforma_invoice_id', $getData->id)
                                ->orderByDesc('id')
                                ->get(),
                            "warehouses" => WarehousesModel::query()->whereJsonContains('warehouse_brand_ids', $getData->brand_id)->get(),
                            "ProductExitParts" => ProductExitPartsModel::query()->where('proforma_invoice_id', $invoiceId)->get(),
                            "exitProductData" => $getData->exitProductData ?? [],
                            'addressData' => ProductExitPartsModel::query()
                                ->with([
                                    'addressAnnouncement.cargoExit.cargoExitInfo',
                                ])
                                ->whereHas('addressAnnouncement')
                                ->where('proforma_invoice_id', $invoiceId)
                                ->get(),
                        ]
                    ],
                    [
                        "name" => "financialProcess",
                        "title" => "فرآیند مالی",
                        "description" => "مشاهده و پیگیری وضعیت مالی و تراکنش‌های پیش فاکتور",
                        "icon" => "bx-wallet warning",
                        "sectionFile" => "view/ProformaInvoice/sectionsProcess/financialProcess-sectionsProcess.tpl",
                        "scriptFile" => "js/ProformaInvoice/sectionsProcess/financialProcess-sectionsProcess",
                        "variables" => []
                    ],
                ],
                "moreSections" => [
                    [
                        "name" => "cartables",
                        "title" => "کارتابل‌ها",
                        "description" => "مشاهده و پیگیری کارهای ارجاع‌شده و اقدامات مورد نیاز",
                        "icon" => "bx-task",
                        "appendAfterDivider" => false,
                        "sectionFile" => "view/ProformaInvoice/sectionsProcess/cartable-sectionsProcess.tpl",
                        "scriptFile" => "js/ProformaInvoice/sectionsProcess/cartable-sectionsProcess",
                        "variables" => []
                    ]
                ]
            ];
            $sectionsVariables = call_user_func(function () use ($sectionsConfig) {
                foreach ($sectionsConfig as $sectionKey => $sectionData) {
                    $output[$sectionKey] = [];
                    foreach ($sectionData as $item) {
                        if (!empty($item['variables'])) {
                            $output[$sectionKey] += $item['variables'];
                        }
                    }
                }
                return $output ?? [];
            });
            $sectionsScripts = array_map(function ($data) {
                return array_column($data, 'scriptFile');
            }, $sectionsConfig);
            //*********************** sections configs ***********************//
            //*********************** options configs ***********************//
            $optionsConfig = [
                //[
                //    "name" => ..., //englishName
                //    "title" => ..., //persianTitle
                //    "description" => "",
                //    "icon" => "bx-check-shield",
                //    "type" => ..., //button , a   default = a
                //    "href" => ...,
                //    "target" => ..., //default:_self
                //    "class" => ...,
                //    "scriptFile" => ... //js file
                //]
                [
                    "name" => "export_invoice",
                    "title" => "خروجی پیش فاکتور", //persianTitle
                    "description" => "",
                    "icon" => "bx-file success",
                    "href" => "/ProformaInvoice/ExportInvoice/$getData->id",
                    "scriptFile" => "",
                    "show" => true,
                ],
                [
                    "name" => "edit_invoice",
                    "title" => "ویرایش پیش فاکتور",
                    "description" => "",
                    "href" => "/ProformaInvoice/editIndex/{$invoiceId}",
                    "icon" => "bx-edit warning",
                    "target" => "blank",
                    "scriptFile" => '',
                    "show" => (function () use ($getData) {
                        if (!$getData->contract || !$getData->contract->contractStatus) {
                            return true;
                        }
                        return false;
                    })()
                ],
                [
                    "name" => "submit_guarantee",
                    "title" => "ثبت تضامین",
                    "description" => "",
                    "icon" => "bx-check-shield success",
                    "type" => 'button',
                    "scriptFile" => '',
                    "show" => false,
                ],
                [
                    "name" => "payment_allocation",
                    "title" => "تخصیص واریزی",
                    "description" => "",
                    "type" => 'button',
                    "icon" => "bx-check-shield primary",
                    "scriptFile" => 'js/ProformaInvoice/options/paymentAllocation',
                    "show" => (function () use ($getData) {
                        if ($getData?->contract?->contractStatus) {
                            return false;
                        }
                        return true;
                    })()
                ],
                [
                    "name" => "submit_addendum",
                    "title" => "ثبت الحاقیه",
                    "description" => "",
                    "href" => "/ProformaInvoice/editIndex/{$invoiceId}",
                    "type" => 'a',
                    "icon" => "bxs-file-plus info",
                    "scriptFile" => '',
                    "show" => (function () use ($getData) {
                        if ($getData->contract && !$getData->contract->contractStatus) {
                            return true;
                        }
                        return false;
                    })()
                ],
                [
                    "name" => "view_contract",
                    "title" => "صفحه قرارداد",
                    "description" => "",
                    "type" => 'a',
                    "href" => "/SaleContracts/saleContractDetail/{$getData->contract?->id}",
                    "icon" => "bx-show primary",
                    "scriptFile" => "",
                    "show" => (function () use ($getData) {
                        if ($getData->contract) {
                            return true;
                        }
                        return false;
                    })()
                ]
            ];
            //*********************** options configs ***********************//
            view->setPageTitle("فرآیند فروش");
            view->setSingleName("فرآیند فروش");
            view->setModel($getData);
            view->ui(
                array_merge(
                    $scripts, //static
                    array_merge($sectionsScripts['mainSections'], $sectionsScripts['moreSections']), //sections
                    array_filter(array_column($optionsConfig, 'scriptFile')), //options
                    array_map(
                        fn($item) => $item['scriptFile'],
                        array_filter($stepsConfig, function ($item) {
                            if (!isset($item['conditions'])) {
                                return true;
                            }
                            return !in_array(false, array_column((array)$item['conditions'], 'condition'), true);
                        })
                    ), //steps
                ),
                [
                    'vendors/css/tables/datatable/datatables.min',
                    'css/ProformaInvoice/sectionsProcess/salesProcess-sectionsProcess',
                    'css/ProformaInvoice/process/mainProcess',
                    'css/ProformaInvoice/process/summaryProcess',
                    'css/ProformaInvoice/process/financialProcess',
                    'css/ProformaInvoice/process/stepOne',
                    'css/ProformaInvoice/process/stepTwo',
                    'css/ProformaInvoice/process/stepThree',
                    'css/ProformaInvoice/process/stepFour',
                    'css/ProformaInvoice/process/stepFive',
                    'css/ProformaInvoice/process/stepSix',
                ],
                array_merge(
                    [
                        "stepsConfig" => $stepsConfig,
                        "sectionsConfig" => $sectionsConfig,
                    ],
                    $sectionsVariables['mainSections'] ?? [], //sections
                    $sectionsVariables['moreSections'] ?? [], //sections
                    [
                        'cartables' => [
                            //cartables data
                        ],
                        'optionsConfig' => $optionsConfig,
                        'paymentData' => $this->getInvoicePaymentData($invoiceId),
                        'invoicePaymentDetail' => PaymentAllocationModel::query()->where('invoice_id', $invoiceId)->get(),
                        'saleProcessHelper' => new SaleProcessHelper()
                    ],
                )
            )->display('ProformaInvoice/process-ProformaInvoice.tpl');
        } else {
            handleHttpErrorView::handle(403, 'پیشفاکتور در انتظار تایید');
        }
    }

    public function getInvoicePaymentData($id): array
    {
        $invoiceData = ProformaInvoiceModel::query()->find($id);
        return [
            "invoice_sum" => $invoiceData->invoice_sum,
            "invoice_sum_discount" => $invoiceData->invoiceDetail->invoice_sum_discount ?? 0,
            "invoice_net_sum" => $invoiceData->invoiceDetail->invoice_net_sum ?? 0,
            "invoice_sum_tax" => $invoiceData->invoiceDetail->invoice_sum_tax ?? 0,
            "invoice_sum_tax_details" => $invoiceData->invoiceDetail->invoice_sum_tax_details ?? 0,
            "invoice_sum_total" => $invoiceData->invoiceDetail->invoice_sum_total ?? 0,
            "approvedPayment" => PaymentAllocationModel::query()->where('invoice_id', $id)->where('status', 1)->sum('payment_amount'),
            "preparingPayment" => PaymentAllocationModel::query()->where('invoice_id', $id)->where('status', 0)->sum('payment_amount'),
            "canceledPayment" => PaymentAllocationModel::query()->where('invoice_id', $id)->where('status', 2)->sum('payment_amount'),
        ];
    }

    public function removeProductRow(): void
    {
        $id = $this->requestArray()['id'];
        $delete = ProformaInvoiceProductsModel::query()->find($id)?->delete();
        if ($delete) {
            echo 'deleteSuccess';
        } else {
            echo 'DeleteFailed';
        }
    }

    public function getAllocationData(int $invoiceId): array
    {
        $get = ProformaInvoiceModel::query()->find($invoiceId);

        if ($get) {
            foreach ($get->invoiceProduct as $invoiceProduct) {
                $allocation = $invoiceProduct->allocation;

                $contractAmount = $invoiceProduct->amount;
                $reservedAmount = $allocation->sum('amount');
                $remaining = $contractAmount - $reservedAmount;

                $output[$invoiceProduct->id] = [
                    'contract_amount' => $contractAmount,
                    'reserved_amount' => $reservedAmount,
                    'remaining_amount' => $remaining,
                ];
            }
        }

        return $output ?? [];
    }

    public function inventoryInquiryByInvoiceForm(): void
    {
        csrf->csrfValidate();
        $data = $this->requestArray();
        $output = $this->defaultOutput();

        $needle = [
            "invoice_id",
            "warehouse_id",
        ];

        if (validator->validateRequestsData($needle)) {
            $output = $this->successOutput(data: $this->inventoryInquiryByInvoice($data['invoice_id'], $data['warehouse_id']));
        }

        echo json_encode($output, JSON_UNESCAPED_UNICODE);
    }


    public function inventoryInquiryByInvoice(int $invoiceId, int $warehouseId): array
    {
        $getInvoice = ProformaInvoiceModel::query()->find($invoiceId);
        $getWarehouse = WarehousesModel::query()->find($warehouseId);

        if ($getInvoice && $getWarehouse) {
            $warehouseInventory = new WarehouseInventory();
            $invoiceProduct = $getInvoice->invoiceProduct;

            $productIds = array_unique(array_column($invoiceProduct->toArray(), 'product_id'));

            foreach ($productIds as $productId) {
                $getInquiry = $warehouseInventory->inventoryInquiry($productId, [$warehouseId]);

                if ($getInquiry) {
                    $output[$productId] = [
                        'productData' => $getInquiry['productData'],
                        'selected_inventory' => $getInquiry['selected_inventory'],
                        'other_packaging_inventory' => $getInquiry['other_packaging_inventory'],
                        'summary' => $getInquiry['summary']
                    ];
                }
            }
        }

        return $output ?? [];
    }

    /**
     * @throws \Exception
     */
    public function addProductPartForm(int $invoiceId): void
    {
        csrf->csrfValidate();
        $data = $this->requestArray();

        $needle = [
            "allocation_warehouse_id",
            "allocation_data"
        ];

        if (validator->validateRequestsData($needle)) {
            try {
                if ($this->addProductPart($invoiceId, $data['allocation_warehouse_id'], $data['allocation_data'])) {
                    $this->successCallBack("/ProformaInvoice/process/{$invoiceId}", 'پارت با موفقیت ثبت شد');
                    return;
                }
            } catch (\InvalidArgumentException $exception) {
                $this->failedCallBack("/ProformaInvoice/process/{$invoiceId}", $exception->getMessage());
                return;
            } catch (\Throwable $exception) {
                error_log((string)$exception);
            }
        }

        $this->failedCallBack("/ProformaInvoice/process/{$invoiceId}", 'خطا در ثبت پارت، تخصیص محصولات بررسی شود');
    }

    /**
     * @throws \Exception
     */
    public function addProductPart(int $invoiceId, int $warehouseId, array $allocationData): bool
    {
        $productPart = new ProductPart();
        $exitWarehouse = new ExitWarehouse();

        return (new ProformaInvoiceModel())->getConnection()->transaction(function () use (
            $invoiceId,
            $warehouseId,
            $allocationData,
            $productPart,
            $exitWarehouse
        ) {
            $invoice = $this->defaultModel::query()
                ->lockForUpdate()
                ->find($invoiceId);

            if (!$invoice) {
                throw new \InvalidArgumentException('پیش‌فاکتور موردنظر یافت نشد');
            }

            $invoiceProducts = $invoice->invoiceProduct()
                ->lockForUpdate()
                ->get()
                ->keyBy('id');

            ProductModel::query()
                ->whereIn('id', $invoiceProducts->pluck('product_id')->unique()->all())
                ->orderBy('id')
                ->lockForUpdate()
                ->get();

            if (!WarehousesModel::query()->find($warehouseId)) {
                throw new \InvalidArgumentException('انبار موردنظر یافت نشد');
            }

            $getAllocationData = $this->getAllocationData($invoiceId);
            $getInventoryInquiryByInvoice = $this->inventoryInquiryByInvoice($invoiceId, $warehouseId);

            $totalAllocation = [];
            $validatedAllocation = [];

            // Validate invoice products and allocation amounts

            foreach ($allocationData as $key => $item) {
                if (!is_array($item)) {
                    throw new \InvalidArgumentException('اطلاعات تخصیص معتبر نیست');
                }

                if (!array_key_exists('amount', $item)) {
                    continue;
                }

                if (!is_scalar($item['amount'])) {
                    throw new \InvalidArgumentException('مقدار تخصیص معتبر نیست');
                }

                $amount = numberNormalizer->removePriceSeparator((string)$item['amount']);

                if (!is_numeric($amount) || !is_finite((float)$amount) || $amount <= 0) {
                    throw new \InvalidArgumentException('مقدار تخصیص باید بزرگ‌تر از صفر باشد');
                }

                $getItem = $invoiceProducts->get($key);

                if (!$getItem) {
                    throw new \InvalidArgumentException('محصول موردنظر متعلق به این پیش‌فاکتور نیست');
                }

                $productId = $getItem->product_id;
                $productChildId = (int)($getItem->product_child_id ?? 0);

                $requestProductChildId = filter_var(
                    $item['product_child_id'] ?? null,
                    FILTER_VALIDATE_INT,
                    ['options' => ['min_range' => 0]]
                );

                if ($requestProductChildId === false || $requestProductChildId !== $productChildId) {
                    throw new \InvalidArgumentException('بسته‌بندی تخصیص با بسته‌بندی پیش‌فاکتور مطابقت ندارد');
                }

                $allocation = $getAllocationData[$key] ?? null;

                if (!$allocation || !isset($allocation['remaining_amount'])) {
                    throw new \InvalidArgumentException('اطلاعات تخصیص محصول یافت نشد');
                }

                if (round($allocation['remaining_amount'] - $amount, 8) < 0) {
                    throw new \InvalidArgumentException(
                        'مقدار تخصیص محصول ' . $getItem->product->label . ' بیشتر از مانده قرارداد است'
                    );
                }

                $totalAllocation[$productId][$productChildId] =
                    ($totalAllocation[$productId][$productChildId] ?? 0) + $amount;

                $validatedAllocation[$key] = [
                    'product_id' => $productId,
                    'product_child_id' => $productChildId ?: null,
                    'amount' => $amount
                ];
            }

            if (!$validatedAllocation) {
                return false;
            }

            // Validate warehouse inventory by product and packaging

            foreach ($totalAllocation as $productId => $packagingData) {
                $warehouseData = $getInventoryInquiryByInvoice[$productId] ?? [];

                if (!$warehouseData) {
                    throw new \InvalidArgumentException('اطلاعات موجودی محصول یافت نشد');
                }

                if (!isset($warehouseData['selected_inventory'], $warehouseData['other_packaging_inventory'])) {
                    throw new \InvalidArgumentException('اطلاعات موجودی بسته‌بندی محصول ناقص است');
                }

                $packagingInventory = [
                    $warehouseData['selected_inventory'],
                    ...$warehouseData['other_packaging_inventory']
                ];

                $inventoryData = [];

                foreach ($packagingInventory as $inventoryItem) {
                    $childId = (int)($inventoryItem['product_child_id'] ?? 0);
                    $inventoryData[$childId] = $inventoryItem;
                }

                foreach ($packagingData as $productChildId => $amount) {
                    $inventoryItem = $inventoryData[$productChildId] ?? null;

                    if (!$inventoryItem) {
                        throw new \InvalidArgumentException('موجودی بسته‌بندی موردنظر یافت نشد');
                    }

                    $remaining = $inventoryItem['total_remaining'];
                    $remainingWarehouse = round($remaining - $amount, 8);

                    if ($remainingWarehouse < 0) {
                        throw new \InvalidArgumentException(
                            'موجودی آزاد محصول ' .
                            $warehouseData['productData']['label'] .
                            ' با بسته‌بندی ' .
                            $inventoryItem['label'] .
                            ' کافی نیست'
                        );
                    }
                }
            }

            // Add product part

            $addPart = $productPart->addProductPart($invoiceId, $warehouseId);

            if (!$addPart) {
                throw new \Exception('failed to add product part');
            }

            // Add warehouse exit package

            $addExit = $exitWarehouse->addExitPackage(
                $warehouseId,
                "تخصیص پیش فاکتور $invoice->invoice_number",
                $addPart->id
            );

            if (!$addExit) {
                throw new \Exception('failed to add exit package');
            }

            // Add product part items and reserve warehouse inventory

            foreach ($validatedAllocation as $proformaInvoiceProductId => $allocationDatum) {
                if (
                    !$productPart->addProductPartItem(
                        $addPart->id,
                        $proformaInvoiceProductId,
                        $allocationDatum['amount']
                    ) || !$exitWarehouse->addExitProduct(
                        $addExit->id,
                        $allocationDatum['product_id'],
                        $allocationDatum['amount'],
                        $allocationDatum['product_child_id'],
                        null,
                        false
                    )
                ) {
                    throw new \Exception('failed to add product part item');
                }
            }

            return true;
        });
    }

    public function AddressAnnouncement($id): void
    {
        $data = $this->requestArray();
        $makeData = [
            "product_exit_part_id" => $data['partId'],
            "country_id" => $data['country_id'],
            "state_id" => $data['state_id'],
            "city_id" => $data['city_id'],
            "address" => $data['address'] ?? "",
            "user_id" => userObject()->userId
        ];
        $add = AddressAnnouncementModel::query()->create($makeData);
        if ($add) {
            $add->update([
                "address_file" => fileHelper->fileUpload('addressAnnouncement', 'address_file', $add->id),
            ]);
            $this->successCallBack("/ProformaInvoice/process/{$id}");
        } else {
            $this->failedCallBack("/ProformaInvoice/process/{$id}");
        }

    }

    /**
     * @throws MpdfException
     * @throws \Throwable
     */
    public function ExportInvoice($invoiceId): void
    {
        $getInvoice = $this->defaultModel::query()->find($invoiceId);
        if ($getInvoice) {
            $companyData = $getInvoice->company;
            $contactData = $getInvoice->contact;
            $brandData = $getInvoice->brand;

            $contactPhone = $contactData->contactPhones;
            $invoiceDetail = $getInvoice->invoiceDetail;
            $settings = $getInvoice->settings;

            $chargesDeductions = json_decode($invoiceDetail->charges_deductions, true);
            $invoiceSumTaxDetails = json_decode($invoiceDetail->invoice_sum_tax_details, true);
            $invoiceTaxes = collect($invoiceSumTaxDetails)->keyBy('charges_deduction_id');
            $creditDatas = [];
            foreach (json_decode($settings->creditCardNumber, true) as $key) {
                $bankAccountData = BankAccountModel::query()->find($key);
                array_push($creditDatas, [
                    'bank_branch_name' => $bankAccountData->bank_branch_name,
                    'sheba_num' => $bankAccountData->bank_sheba_number,
                    'bank_card_number' => $bankAccountData->bank_account_number,
                ]);
            }

            $data = [
                'title' => 'پیش فاکتور',
                'number' => $getInvoice->invoice_number,
                'date' => jdate("Y/m/d", strtotime($getInvoice->created_at)),
                'logo_path' => "Storage/brands/{$brandData->logo_address}",

                'customer' => [
                    'name' => (($companyData) ? $companyData->company_name : $contactData->contactFullName),
                    'national_code' => (($companyData) ? $companyData->national_ID : $contactData->national_code),
                    'phone' => $contactPhone->first()->phone_number ?? '',
                    'postal_code' => (($companyData) ? $companyData->postal_code : $contactData->postal_code),
                    'address' => (($companyData) ? $companyData->address : $contactData->address),
                ],
                'seller' => [
                    'name' => $brandData->company_name,
                    'national_code' => $brandData->national_id,
                    'phone' => $brandData->phone_number,
                    'postal_code' => $brandData->postal_code,
                    'address' => $brandData->address,
                ],
                'conditions' => [
                    'payment_terms' => $invoiceDetail['payment_terms'] ?? '',
                    'bottom_invoice_text' => $invoiceDetail['bottom_invoice_text'] ?? '',
                ],
                'items' => $getInvoice->invoiceProduct->map(static function ($item) {
                    return [
                        'description' => $item->product->label,
                        'quantity' => $item->amount,
                        'unit' => $item->unit()->label,
                        'unit_price' => $item->total_unit_price,
                        'total' => $item->total_product_price,
                    ];
                })->all(),

                'total' => round($invoiceDetail->invoice_sum_total),
                'credit_cards' => $creditDatas,
                'deductions' => collect($chargesDeductions)
                    ->map(static function ($item) use ($invoiceTaxes) {
                        $invoiceTax = $invoiceTaxes->get($item['charges_deduction_id']);
                        if (!$invoiceTax) {
                            return null;
                        }
                        return [
                            'description' => $item['title'],
                            'precent' => ($item['coefficient'] - 1) * 100,
                            'total' => $invoiceTax['calculate'],
                        ];
                    })
                    ->filter()
                    ->values()
                    ->all(),

                'payment_term' => textNormalizer->cleanEditorHtml(persianTextNormalizer->fullCheckPersianText($invoiceDetail->payment_terms)),
                'bottom_invoice_text' => textNormalizer->cleanEditorHtml(persianTextNormalizer->fullCheckPersianText($invoiceDetail->bottom_invoice_text)),
                'applicant_name' => '',
                'signature_path' => "Storage/InvoiceSettings/$settings->id/$settings->invoice_signature_src",
            ];

            $quotation = new \Packages\Quotation\QuotationGenerator($data, 'invoice_template');

            $template = $quotation->render();

            $instance = new \Packages\Services\Pdf\MpdfService();

            $mpdf = $instance->makePdfObject([
                'debug' => true,
                'mode' => 'utf-8',
                'format' => 'A4',
                'setAutoTopMargin' => 'stretch',
                'setAutoBottomMargin' => 'stretch',
                'pagenumPrefix' => ' صفحه ',
                'nbpgPrefix' => ' از ',
                'margin_left' => 0,
                'margin_right' => 0,
                'margin_top' => 0,
                'margin_bottom' => 30
            ]);

            $mpdf->SetDirectionality('rtl');

            $stylesheet = file_get_contents(
                'packages/Quotation/templates/invoice_template/invoice_template.css'
            );

            $mpdf->AddPage();

            $mpdf->WriteHTML($stylesheet, 1);
            $mpdf->WriteHTML($template);

            $mpdf->SetProtection(
                ['print'],
                '',
                "$getInvoice->invoice_number_OWrVap6Uet6sgQ"
            );

            $mpdf->Output("$getInvoice->invoice_number.pdf", 'I');

        }
    }

    public function getInvoiceList(): void
    {
        $contactId = $this->requestArray()['contactId'];
        Response::success(
            ProformaInvoiceModel::query()
                ->select([
                    'id',
                    'invoice_number as invoiceNumber'
                ])->where('contact_id', $contactId)->get()->toArray()
        );
    }

    public function quickPackagingConversionForm(): void
    {
        csrf->csrfValidate();

        $data = $this->requestArray();
        $output = $this->defaultOutput();

        $needle = [
            'invoice_id',
            'invoice_product_id',
            'warehouse_id',
            'source_amount'
        ];

        try {

            if (!validator->validateRequestsData($needle)) {
                throw new \InvalidArgumentException('اطلاعات تبدیل کامل نیست.');
            }

            $getInvoice = ProformaInvoiceModel::query()->find($data['invoice_id']);

            if (!$getInvoice) {
                throw new \InvalidArgumentException('پیش‌فاکتور موردنظر یافت نشد.');
            }

            $invoiceProduct = $getInvoice->invoiceProduct()
                ->where('id', $data['invoice_product_id'])
                ->first();

            if (!$invoiceProduct) {
                throw new \InvalidArgumentException('محصول موردنظر در پیش‌فاکتور یافت نشد.');
            }

            $sourceProductChildId = filter_var(
                $data['source_product_child_id'] ?? null,
                FILTER_VALIDATE_INT,
                ['options' => ['min_range' => 0]]
            );

            $sourceAmount = filter_var(
                numberNormalizer->removePriceSeparator($data['source_amount']),
                FILTER_VALIDATE_INT,
                ['options' => ['min_range' => 1]]
            );

            if ($sourceProductChildId === false || $sourceAmount === false) {
                throw new \InvalidArgumentException('بسته‌بندی مبدأ یا مقدار تبدیل معتبر نیست.');
            }

            $add = new PackagingConversion()->addConversion(
                $data['warehouse_id'],
                $invoiceProduct->product_id,
                $sourceProductChildId ?: null,
                $invoiceProduct->product_child_id ?: null,
                $sourceAmount,
                $getInvoice->id,
                'تبدیل بسته‌بندی از طریق تخصیص محصولات پیش‌فاکتور'
            );

            $output = $this->successOutput(data: [
                'id' => $add->id,
                'source_amount' => $add->source_amount,
                'target_amount' => $add->target_amount
            ]);

        } catch (\InvalidArgumentException $exception) {

            $output['status'] = 'error';
            $output['message'] = $exception->getMessage();

        } catch (\Throwable $exception) {

            error_log((string)$exception);

            $output['status'] = 'error';
            $output['message'] = 'خطایی در فرایند تبدیل بسته‌بندی رخ داده است.';
        }

        echo json_encode($output, JSON_UNESCAPED_UNICODE);
    }

    public function outboundConfirmFile()
    {
        $data = $this->requestArray();
        $cargoExitId = (int)($data['cargo_exit_id'] ?? 0);
        $carInfoId = (int)($data['cargo_exit_car_info_id'] ?? 0);
        $addressData = (int)($data['addressData'] ?? 0);
        $type = (string)($data['type'] ?? '');

        if (!in_array($type, ['1', '2'], true)) {
            throw new \InvalidArgumentException('نوع حواله معتبر نیست.');
        }

        /*
         * تعیین نوع درخواست
         * حالت ۱: حواله با اطلاعات خودرو
         * حالت ۲: حواله با شناسه تعریف آدرس
         */
        $manualMode = (
            $addressData > 0 &&
            !$cargoExitId &&
            !$carInfoId
        );

        $normalMode = (
            $cargoExitId > 0 &&
            $carInfoId > 0
        );

        if (!$manualMode && !$normalMode) {
            throw new \InvalidArgumentException('اطلاعات ارسالی معتبر نیست.');
        }

        /*
         * دریافت اطلاعات خودرو و آدرس
         */
        if ($normalMode) {

            $carInfo = CargoExitCarInfoModel::query()
                ->where('cargo_exit_id', $cargoExitId)
                ->findOrFail($carInfoId);

            $fileProformData = CargoExitModel::query()
                ->with([
                    'addressAnnouncement.stateData',
                    'addressAnnouncement.cityData',
                    'addressAnnouncement.productPartExit.proformaInvoice.brand',
                    'addressAnnouncement.productPartExit.proformaInvoice.contact',
                    'addressAnnouncement.productPartExit.proformaInvoice.invoiceDetail',
                    'addressAnnouncement.productPartExit.productExitPartItems.productPartItem.invoiceProduct.product.measurementUnit',
                    'addressAnnouncement.productPartExit.productExitPartItems.productPartItem.invoiceProduct.productChild' => function ($query) {
                        $query->withTrashed()->with('measurementUnit');
                    },
                ])
                ->findOrFail($cargoExitId)
                ->toArray();

            $addressAnnouncement = $fileProformData['address_announcement'] ?? [];

            $carInfoData = $carInfo->toArray();

        } else {

            /*
             * حالت دستی:
             * دریافت اطلاعات از روی شناسه تعریف آدرس
             *
             * فرض بر این است که addressData شناسه رکورد
             * مدل AddressAnnouncementModel است.
             */
            $addressAnnouncement = AddressAnnouncementModel::query()
                ->with([
                    'stateData',
                    'cityData',
                    'productPartExit.proformaInvoice.brand',
                    'productPartExit.proformaInvoice.contact',
                    'productPartExit.proformaInvoice.invoiceDetail',
                    'productPartExit.productExitPartItems.productPartItem.invoiceProduct.product.measurementUnit',
                ])
                ->findOrFail($addressData)->toArray();
            // در حالت دستی اطلاعات خودرو نداریم.
            $carInfoData = [];
        }

        /*
         * اطلاعات آدرس و پارت
         */
        $productPart = $addressAnnouncement['product_part_exit'] ?? [];

        $proformaInvoice = $productPart['proforma_invoice'] ?? [];

        if (empty($productPart) || empty($proformaInvoice)) {
            throw new \RuntimeException('اطلاعات پارت یا فاکتور یافت نشد.');
        }
        /*
         * تابع استخراج نام از اطلاعات استان و شهر
         */
        $pickText = static function ($source, array $keys): string {

            if (!is_array($source)) {
                return '';
            }

            foreach ($keys as $key) {

                if (isset($source[$key]) && $source[$key] !== '') {
                    return trim((string)$source[$key]);
                }
            }

            return '';
        };


        /*
         * اطلاعات مشتری و فاکتور
         */
        $contact = $proformaInvoice['contact'] ?? [];

        $customerName = trim(
            ($contact['first_name'] ?? '') . ' ' .
            ($contact['last_name'] ?? '')
        );

        $invoiceNumber = $proformaInvoice['invoice_number'] ?? '';

        $invoiceId = $proformaInvoice['id'] ?? 0;

        $allSum = (float)(
            $proformaInvoice['invoice_detail']['invoice_sum_total'] ?? 0
        );

        /*برند*/
        $brands = $addressAnnouncement['product_part_exit']['proforma_invoice']['brand'];
        $brandName = $brands['label'];
        $brandLogoPath = "Storage/brands/" . $brands['logo_address'];
        /*
         * شماره سند و تاریخ
         */
        $invoiceNumberText = $invoiceNumber;

        $documentCode = 'VRO' . $invoiceNumberText . '_' . $invoiceId;

        $outbandDate = time();


        /*
         * نوع حواله
         * 1 = انباردار
         * 2 = مشتری
         */
        $userType = $type === '1'
            ? 'warehouseKeeper'
            : 'customer';


        /*
         * مشخصات مقصد
         */
        $stateData = $addressAnnouncement['state_data'] ?? [];

        $cityData = $addressAnnouncement['city_data'] ?? [];

        $stateName = $pickText($stateData, [
            'label',
            'name',
            'title',
        ]);

        $cityName = $pickText($cityData, [
            'label',
            'name',
            'title',
        ]);

        $destinationAddress = $addressAnnouncement['address'] ?? '';

        $Destination = [
            'state' => $stateName,
            'city' => $cityName,
            'address' => $destinationAddress,
        ];
        $DriverName = $carInfoData['driver_full_name'] ?? '';
        $DriverNumber = $carInfoData['driver_phone'] ?? '';
        $driver_national_code = $carInfoData['driver_national_id'] ?? '';


        /*
 * محصولات همان پارت
 */
        $products = [];
        $partItems = $productPart['product_exit_part_items'] ?? [];

        foreach ($partItems as $row) {
            $invoiceProduct = $row['product_part_item']['invoice_product'] ?? [];
            $product = $invoiceProduct['product'] ?? [];
            $productChild = $invoiceProduct['product_child'] ?? [];
            $measurementUnit = $product['measurement_unit'] ?? [];

            $productLabel = $product['label'] ?? '';
            $serialNumber = $product['serial_number'] ?? '';

            $productTitle = trim(
                $productLabel .
                (!empty($serialNumber) ? ' - ' . $serialNumber : '')
            );

            if (!empty($invoiceProduct['product_child_id'])) {
                $unitName = $pickText(
                    $productChild['measurement_unit'] ?? [],
                    ['label', 'name', 'title']
                );
            } else {
                $unitName = $pickText(
                    $measurementUnit,
                    ['label', 'name', 'title']
                );
            }

            $products[] = [
                'title' => $productTitle,
                'allocation_amount' => (float)($row['exit_amount'] ?? 0),
                'unite_name' => $unitName,
            ];
        }


        /*
         * جمع مقدار محصولات به تفکیک واحد
         */
        $totalsByUnit = [];

        foreach ($products as $product) {

            $unitName = $product['unite_name'] ?: 'بدون واحد';

            if (!isset($totalsByUnit[$unitName])) {
                $totalsByUnit[$unitName] = 0;
            }

            $totalsByUnit[$unitName] += $product['allocation_amount'];
        }


        /*
         * قالب‌بندی اعداد
         */
        $fa = static function ($value): string {

            return strtr((string)$value, [
                '0' => '۰',
                '1' => '۱',
                '2' => '۲',
                '3' => '۳',
                '4' => '۴',
                '5' => '۵',
                '6' => '۶',
                '7' => '۷',
                '8' => '۸',
                '9' => '۹',
            ]);
        };

        $formatAmount = static function ($value): string {

            $formatted = number_format((float)$value, 3, '.', ',');

            return rtrim(rtrim($formatted, '0'), '.');
        };


        /*
         * تولید HTML
         */
        ob_start();

        require 'view/ProformaInvoice/processSteps/outbound_voucher.php';

        $html = ob_get_clean();


        /*
         * ساخت مسیر موقت mPDF
         */
        $tempDir = sys_get_temp_dir() . '/mpdf';

        if (!is_dir($tempDir)) {
            mkdir($tempDir, 0775, true);
        }


        /*
         * تولید PDF
         */
        $mpdf = new \Mpdf\Mpdf([
            'mode' => 'utf-8',
            'format' => 'A4',
            'default_font' => 'xbriyaz',
            'directionality' => 'rtl',
            'autoScriptToLang' => true,
            'autoLangToFont' => true,
            'margin_top' => 10,
            'margin_bottom' => 10,
            'margin_left' => 10,
            'margin_right' => 10,
            'tempDir' => $tempDir,
        ]);

        $mpdf->SetTitle('حواله خروج - ' . $documentCode);

        $mpdf->WriteHTML($html);


        /*
         * خروجی مستقل برای هر پلاک
         */
        if ($manualMode) {
            $pdfName = 'outbound-voucher-address-' . $addressData . '.pdf';
        } else {
            $pdfName = 'outbound-voucher-car-' . $carInfo->id . '.pdf';
        }

        $mpdf->Output(
            $pdfName,
            \Mpdf\Output\Destination::INLINE
        );

        exit;
    }

    public function approveInvoice(): void
    {
        $data = $this->requestArray();
        try {
            $find = ProformaInvoiceModel::query()->findOrFail($data['invoiceId']);
            $find->update([
                'status' => $data['confirm']
            ]);
            ProformaInvoiceApproveLogModel::query()->create([
                'proforma_invoice_id' => $data['invoiceId'],
                'status' => $data['confirm'],
                'user_id' => userObject()->userId,
            ]);
            Response::success(message: 'عملیات با موفقیت انجام شد');
        } catch (Exception $exception) {
            Response::error('خطا در اجرای عملیات');
        }
    }

    public function addExitDocument()
    {
        $files = fileHelper->normalizeFilesArray('exitDocument', 'file');
        $data = $this->requestArray()['exitDocument'];
        $finalData = [];

        foreach ($data as $key => $item) {
            $fileName = 'tempExitDocument';

            $_FILES[$fileName] = $files[$key]['file'];

            $finalData[] = [
                'title' => $item['title'],
                'description' => $item['description'],
                'file' => fileHelper->fileUpload(
                    'ProductExitPartsDocument',
                    $fileName,
                    $this->requestArray()['PartDocumentId']
                )
            ];
        }

        unset($_FILES['tempExitDocument']);
        $ProductExitParts = ProductExitPartsModel::query()->where('id', $this->requestArray()['PartDocumentId'])->update([
            'document' => $finalData,
        ]);
        if ($ProductExitParts) {
            echo "addSuccess";
        } else {
            echo "addFailed";
        }
    }
}