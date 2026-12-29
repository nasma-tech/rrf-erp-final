<?php

namespace App\Controllers\PriceSuggestion;

use App\Controllers\salesTeam\salesTeam;
use App\Controllers\scheme\ControllerScheme;
use App\Models\brandsModel\brandsModel;
use App\Models\ChargesDeductionsModel\ChargesDeductionsModel;
use App\Models\CityModel\CityModel;
use App\Models\ContactProjectsFollowUpModel\ContactProjectsFollowUpModel;
use App\Models\ContactProjectsModel\ContactProjectsModel;
use App\Models\CountryModel\CountryModel;
use App\Models\marketersModel\marketersModel;
use App\Models\PriceSuggestionModel\PriceSuggestionModel;
use App\Models\PriceSuggestionProductModel\PriceSuggestionProductModel;
use App\Models\PriceSuggestionSettingModel\PriceSuggestionSettingModel;
use App\Models\ProductModel\ProductModel;
use App\Models\ProformaInvoiceModel\ProformaInvoiceModel;
use App\Models\ProformaInvoiceSettingsModel\ProformaInvoiceSettingsModel;
use App\Models\SalesTeamModel\SalesTeamModel;
use App\Models\StateModel\StateModel;

class PriceSuggestion extends ControllerScheme
{
    const string singleName = 'پیشنهاد قیمت';
    const string pluralName = 'پیشنهادات قیمت';
    protected string $defaultModel = PriceSuggestionModel::class;

    public function main(): void
    {
        $query = PriceSuggestionModel::query();
        $query = dataVisibility()->apply($query, 'PriceSuggestion', 'user_id')->get();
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
            //'js/PriceSuggestion/PriceSuggestion'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                'list' => $query
            ])->display('PriceSuggestion/PriceSuggestion.tpl');
    }

    public function createPriceSuggestion($projectId, $followUpId): void
    {
        $contactProjectData = ContactProjectsModel::query()
            ->with([
                'contactData'
            ])->find($projectId);
        $contactProjectFollowUpData = ContactProjectsFollowUpModel::query()->find($followUpId);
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
            'js/PriceSuggestion/createPriceSuggestion'
        ], [],
            [
                'contactProjectData' => $contactProjectData,
                'contactProjectFollowUpData' => $contactProjectFollowUpData,
                'brands' => brandsModel::query()->get(),
                'countries' => CountryModel::query()->get(),
                'states' => StateModel::query()->where('country_id', 102)->get(),
                'saleTeams' => $saleTeam,
                'marketers' => marketersModel::query()->get(),
            ]
        )->display('PriceSuggestion/add|edit-PriceSuggestion.tpl');
    }

    public function editPriceSuggestion($id): void
    {
        $getData = PriceSuggestionModel::query()->find($id);
        $getDataProduct = PriceSuggestionProductModel::query()->where('price_suggestion_id', $getData->id)->get();
        $contactProjectData = ContactProjectsModel::query()
            ->with([
                'contactData'
            ])->find($getData->contact_project_id);
        $contactProjectFollowUpData = ContactProjectsFollowUpModel::query()->find($getData->contact_project_followup_id);
        $invoiceSetting = PriceSuggestionSettingModel::query()->where('brand_id', $getData->brand_id)->first();
        $decodeInvoiceSetting = json_decode($invoiceSetting->charges_deductions_order, true);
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
        view->setModel($getData);

        view->ui([
            'js/PriceSuggestion/createPriceSuggestion'
        ], [], [
            'getDataProduct' => $getDataProduct,
            'contactProjectData' => $contactProjectData,
            'contactProjectFollowUpData' => $contactProjectFollowUpData,
            'brands' => brandsModel::query()->get(),
            'countries' => CountryModel::query()->get(),
            'states' => StateModel::query()->where('country_id', 102)->get(),
            'cities' => CityModel::query()->where('state_id', $getData->state_id)->get(),
            'products' => ProductModel::query()->where('brand_id', $getData->brand_id)->get(),
            'invoiceSettings' => $result,
            'saleTeams' => $saleTeam,
            'marketers' => marketersModel::query()->get()
        ])->display('PriceSuggestion/add|edit-PriceSuggestion.tpl');
    }

    private function makePriceSuggestionNumber($id): string
    {
        $today = date('Y-m-d 00:00:00');
        $count = PriceSuggestionModel::query()->where('created_at', '>=', $today)->count();
        return 'PS-' . jdate("Ymd") . $count . '-' . $id;
    }

    public function addPriceSuggestion($projectId, $followUpId): void
    {
        csrf->csrfValidate();
        $data = $this->requestArray();
        $this->checkRequired([
            'productList' => 'محصولات انتخاب نشده است',
        ], $data);
        $contactProjectData = ContactProjectsModel::query()
            ->with([
                'contactData'
            ])->find($projectId);
        if (!$contactProjectData || !$contactProjectData->contactData) {
            $this->failedCallBack("/PriceSuggestion/createPriceSuggestion/{$projectId}/{$followUpId}", 'پروژه یا مخاطب موردنظر یافت نشد');
            return;
        }
        $add = $this->addPriceSuggestionMethod(
            contactProjectData: $contactProjectData,
            followUpId: $followUpId,
            brandId: $data['brand_id'] ?? null,
            saleTeamId: $data['sale_team_id'] ?? null,
            countryId: $data['country_id'],
            stateId: $data['state_id'],
            cityId: $data['city_id'],
            marketerId: $data['marketer_id'] ?? null,
            dayValidity: $data['day_validity'],
            description: $data['description'] ?? '',
            productList: $data['productList']
        );
        if ($add) {
            $this->successCallBack("/ContactProjects/ContactProjectDetail/{$projectId}", 'پیشنهاد قیمت با موفقیت ثبت شد');
        } else {
            $this->failedCallBack("/PriceSuggestion/createPriceSuggestion/{$projectId}/{$followUpId}", 'خطا در ثبت پیشنهاد قیمت');
        }
    }

    public function addPriceSuggestionMethod(
        ContactProjectsModel $contactProjectData,
        int|string           $followUpId,
        int|string|null      $brandId,
        int|string|null      $saleTeamId,
        int|string           $countryId,
        int|string           $stateId,
        int|string           $cityId,
        int|string|null      $marketerId,
        int|string|null      $dayValidity,
        string               $description,
        array                $productList,
        int|string|null      $userId = null,
        int|string|null      $timestamp = null,
        string|null          $createdAt = null

    ): bool
    {
        if (is_null($userId)) {
            $userId = userObject()->userId;
        }
        if (is_null($timestamp)) {
            $timestamp = time();
        }
        if (is_null($createdAt)) {
            $createdAt = date('Y-m-d H:i:s');
        }
        $makeData = [
            'contact_id' => $contactProjectData->contactData->id,
            'contact_project_id' => $contactProjectData->id,
            'contact_project_followup_id' => $followUpId,
            'brand_id' => $brandId,
            'sale_team_id' => $saleTeamId,
            'country_id' => $countryId,
            'state_id' => $stateId,
            'city_id' => $cityId,
            'marketer_id' => $marketerId,
            'description' => $description,
            'day_validity' => $dayValidity,
            'day_validity_timestamp' => $timestamp + $dayValidity * 86400,
            'user_id' => $userId,
            'created_at' => $createdAt,
            'updated_at' => $createdAt,
        ];
        $addPriceSuggestion = PriceSuggestionModel::query()->create($makeData);
        if ($addPriceSuggestion) {
            $addPriceSuggestion->update([
                'price_suggestion_number' => $this->makePriceSuggestionNumber($addPriceSuggestion->id)
            ]);
            foreach ($productList as $item) {
                $unitDiscount = 0;
                if ($item['discount_type'] == 'percentage') {
                    $unitDiscount = (numberNormalizer->removePriceSeparator($item['discount_unit_amount']) * numberNormalizer->removePriceSeparator($item['product_unit_price']) / 100);
                } else if ($item['discount_type'] == 'cash') {
                    $unitDiscount = numberNormalizer->removePriceSeparator($item['discount_unit_amount']);
                }
                $makeProduct = [
                    'price_suggestion_id' => $addPriceSuggestion->id,
                    'product_id' => $item['product_id'],
                    'product_child_id' => $item['product_child_id'] ?: null,
                    'unit_id' => $item['unit_id'],
                    'amount' => numberNormalizer->removePriceSeparator($item['product_amount']),
                    'unit_price' => numberNormalizer->removePriceSeparator($item['product_unit_price']),
                    'discount_type' => (($item['discount_type']) ?: 'noDiscount'),
                    'discount_unit_amount' => numberNormalizer->removePriceSeparator($item['discount_unit_amount']),
                    'discount_unit_amount_cash' => $unitDiscount,
                    'discount_amount' => numberNormalizer->removePriceSeparator($item['discount_amount']),
                    'total_unit_price' => numberNormalizer->removePriceSeparator($item['unit_price_after_discount']),
                    'total_product_price' => numberNormalizer->removePriceSeparator($item['product_amount']) * (numberNormalizer->removePriceSeparator($item['unit_price_after_discount'])),
                    'created_at' => $createdAt,
                    'updated_at' => $createdAt,
                ];
                PriceSuggestionProductModel::query()->create($makeProduct);
            }
            return true;
        }
        return false;
    }


    public function updatePriceSuggestion($id): void
    {
        csrf->csrfValidate();

        $find = PriceSuggestionModel::query()->find($id);

        if (!$find) {
            return;
        }

        $data = $this->requestArray();

        $this->checkRequired([
            'productList' => 'محصولات انتخاب نشده است',
        ], $data);

        /*
        |--------------------------------------------------------------------------
        | Products total
        |--------------------------------------------------------------------------
        */

        $invoice_sum = 0;
        $invoice_sum_discount = 0;
        $invoice_net_sum = 0;

        foreach ($data['productList'] as $item) {

            $amount = numberNormalizer->removePriceSeparator(
                $item['product_amount']
            );

            $unitPrice = numberNormalizer->removePriceSeparator(
                $item['product_unit_price']
            );

            $discountAmount = (int)numberNormalizer->removePriceSeparator(
                $item['discount_amount'] ?? 0
            );
            $invoice_sum += $amount * $unitPrice;
            $invoice_sum_discount += $discountAmount;
        }

        $invoice_net_sum = $invoice_sum - $invoice_sum_discount;

        /*
        |--------------------------------------------------------------------------
        | Price Suggestion Settings
        |--------------------------------------------------------------------------
        */

        $brandId = $data['brand_id'] ?? null;

        $priceSuggestionSettings = PriceSuggestionSettingModel::query()
            ->where('brand_id', $brandId)
            ->first();

        $decodeChargesDeductions = json_decode(
            $priceSuggestionSettings->charges_deductions_order ?? '[]',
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

            if (
                !$chargesDeductionsInfo ||
                !in_array(
                    $chargesDeductionsInfo->identifier,
                    $chargesDeductionCheckBox,
                    true
                )
            ) {
                continue;
            }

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

        /*
        |--------------------------------------------------------------------------
        | Charges and Deductions Calculation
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
                    'coefficient' => round($row['coefficient'] - 1, 2),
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
                    'coefficient' => round($row['coefficient'] - 1, 2),
                ];
            }
        }

        $invoice_sum_tax = $mergeToNetSum + $sumTaxAfterMerge;
        $invoice_sum_total = $invoice_net_sum + $invoice_sum_tax;

        /*
        |--------------------------------------------------------------------------
        | Update Price Suggestion
        |--------------------------------------------------------------------------
        */

        $update = $find->update([
            'brand_id' => $brandId,
            'sale_team_id' => $data['sale_team_id'] ?? null,
            'country_id' => $data['country_id'],
            'state_id' => $data['state_id'],
            'city_id' => $data['city_id'],
            'marketer_id' => $data['marketer_id'] ?? null,
            'description' => $data['description'],
            'priceSuggestionConditions' => $data['priceSuggestionConditions'] ?? null,
            'day_validity' => $data['day_validity'],
            'day_validity_timestamp' => time() + ($data['day_validity'] * 86400),

            'charges_deductions' => json_encode(
                $makeChargesDeductions,
                JSON_UNESCAPED_UNICODE
            ),

            'invoice_sum_tax_details' => json_encode(
                $invoice_sum_tax_details,
                JSON_UNESCAPED_UNICODE
            ),
        ]);

        if (!$update) {
            $this->failedCallBack(
                "/ContactProjects/ContactProjectDetail/{$find->contact_project_id}",
                'خطا در ویرایش پیشنهاد قیمت'
            );

            return;
        }

        /*
        |--------------------------------------------------------------------------
        | Products
        |--------------------------------------------------------------------------
        */

        $makeProducts = [];

        foreach ($data['productList'] as $item) {

            $unitPrice = numberNormalizer->removePriceSeparator(
                $item['product_unit_price']
            );

            $discountUnitAmount = numberNormalizer->removePriceSeparator(
                $item['discount_unit_amount'] ?? 0
            );

            $discountAmount = numberNormalizer->removePriceSeparator(
                $item['discount_amount'] ?? 0
            );

            $amount = numberNormalizer->removePriceSeparator(
                $item['product_amount']
            );

            $unitDiscount = 0;

            if (($item['discount_type'] ?? '') == 'percentage') {

                $unitDiscount = $discountUnitAmount * $unitPrice / 100;

            } elseif (($item['discount_type'] ?? '') == 'cash') {

                $unitDiscount = $discountUnitAmount;
            }

            $totalUnitPrice = numberNormalizer->removePriceSeparator(
                $item['unit_price_after_discount']
            );

            $makeProducts[] = [
                'id' => !empty($item['productId'])
                    ? $item['productId']
                    : null,

                'price_suggestion_id' => $id,
                'product_id' => $item['product_id'],
                'product_child_id' => !empty($item['product_child_id'])
                    ? $item['product_child_id']
                    : null,
                'unit_id' => $item['unit_id'],
                'amount' => $amount,
                'unit_price' => $unitPrice,
                'discount_type' => ($item['discount_type'] ?? '') ?: 'noDiscount',
                'discount_unit_amount' => $discountUnitAmount,
                'discount_unit_amount_cash' => $unitDiscount,
                'discount_amount' => $discountAmount,
                'total_unit_price' => $totalUnitPrice,
                'total_product_price' => $amount * $totalUnitPrice,
            ];
        }

        PriceSuggestionProductModel::query()->upsert(
            $makeProducts,
            ['id'],
            [
                'product_id',
                'product_child_id',
                'unit_id',
                'amount',
                'unit_price',
                'discount_type',
                'discount_unit_amount',
                'discount_unit_amount_cash',
                'discount_amount',
                'total_unit_price',
                'total_product_price',
            ]
        );

        $this->successCallBack(
            "/ContactProjects/ContactProjectDetail/{$find->contact_project_id}",
            'پیشنهاد قیمت با موفقیت ویرایش شد'
        );
    }


    public function removeProductRow(): void
    {
        $id = $this->requestArray()['id'];
        $delete = PriceSuggestionProductModel::query()->find($id)?->delete();
        if ($delete) {
            echo 'deleteSuccess';
        } else {
            echo 'DeleteFailed';
        }
    }

    public function ExportSuggestion(int $suggestId): void
    {
        $getSuggestion = $this->defaultModel::query()->find($suggestId);

        if ($getSuggestion) {
            $contactData = $getSuggestion->contactData;
            $brandData = $getSuggestion->brand;

            $contactPhone = $contactData->contactPhones;
            $invoiceDetail = $getSuggestion->invoiceDetail;
            $settings = $getSuggestion->settings;

            $data = [
                'title' => 'پیشنهاد قیمت',
                'number' => $getSuggestion->price_suggestion_number,
                'date' => jdate("Y/m/d", strtotime($getSuggestion->created_at)),
                'logo_path' => "Storage/brands/{$brandData->logo_address}",

                'customer' => [
                    'name' => $contactData->contactFullName,
                    'national_code' => $contactData->national_code,
                    'phone' => $contactPhone->first()->phone_number ?? '',
                    'postal_code' => $contactData->postal_code,
                    'address' => $contactData->address,
                ],
                'seller' => [
                    'name' => $brandData->company_name,
                    'national_code' => $brandData->national_id,
                    'phone' => $brandData->phone_number,
                    'postal_code' => $brandData->postal_code,
                    'address' => $brandData->address,
                ],

                'items' => $getSuggestion->priceSuggestionProducts->map(static function ($item) {
                    return [
                        'description' => $item->product->label,
                        'quantity' => $item->amount,
                        'unit' => $item->unit()->label,
                        'unit_price' => $item->total_unit_price,
                        'total' => $item->total_product_price,
                    ];
                })->all(),

                'conditions' => [],
                'bottom_invoice_text' => $getSuggestion->description,

                'applicant_name' => '',
                'signature_path' => "",
            ];

            $quotation = new \Packages\Quotation\QuotationGenerator($data, 'suggestion_template');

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
                'packages/Quotation/templates/suggestion_template/suggestion_template.css'
            );

            $mpdf->AddPage();

            $mpdf->WriteHTML($stylesheet, 1);
            $mpdf->WriteHTML($template);

            $mpdf->SetProtection(
                ['print'],
                '',
                'OWrVap6Uet2sgQ'
            );

            $mpdf->Output('quotation.pdf', 'I');
        }
    }

    public function GetChargesDeductionsList($id): void
    {
        $data = PriceSuggestionSettingModel::query()->where('brand_id', $id)->first();
        $charges_deductions_order = [];

        if ($data) {
            foreach (json_decode($data->charges_deductions_order, true) as $item) {
                $chargesData = ChargesDeductionsModel::query()->find($item['charges_deduction_id']);
                $charges_deductions_order[] = [
                    'title' => $chargesData['title'],
                    'coefficient' => $chargesData['coefficient'],
                    'identifier' => $chargesData['identifier'],
                ];
            }
        }

        echo json_encode($charges_deductions_order);
    }
}
