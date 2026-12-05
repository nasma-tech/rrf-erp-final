<?php

namespace App\Controllers\PriceSuggestionSetting;

use App\Controllers\scheme\ControllerScheme;
use App\Models\brandsModel\brandsModel;
use App\Models\ChargesDeductionsModel\ChargesDeductionsModel;
use App\Models\PriceSuggestionSetting_logModel\PriceSuggestionSetting_logModel;
use App\Models\PriceSuggestionSettingModel\PriceSuggestionSettingModel;

class PriceSuggestionSetting extends ControllerScheme
{
    const string singleName = 'تنظیمات پیشنهاد قیمت';
    const string pluralName = 'تنظیمات پیشنهاد قیمت';
    protected string $defaultModel = PriceSuggestionSettingModel::class;

    public function main(): void
    {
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
            //'js/PriceSuggestionSetting/PriceSuggestionSetting'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                //vars
                'list' => PriceSuggestionSettingModel::query()->get()
            ])->display('PriceSuggestionSetting/PriceSuggestionSetting.tpl');
    }

    public function addIndex(): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            'js/PriceSuggestionSetting/edit|add-PriceSuggestionSetting',
            'vendors/js/Sortable/Sortable.min',
        ], [],
            [//vars
                "brands" => brandsModel::all(),
                'chargesDeductions' => ChargesDeductionsModel::query()->get()
            ]
        )->display('PriceSuggestionSetting/edit|add-PriceSuggestionSetting.tpl');
    }

    public function editIndex($id): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        //name this model
        view->setModel(PriceSuggestionSettingModel::query()->findOrFail($id));
        view->ui([
            'js/PriceSuggestionSetting/edit|add-PriceSuggestionSetting',
            'vendors/js/Sortable/Sortable.min',
        ], [], [
            //var
            "brands" => brandsModel::all(),
            'chargesDeductions' => ChargesDeductionsModel::query()->get()
        ])->display('PriceSuggestionSetting/edit|add-PriceSuggestionSetting.tpl');
    }

    public function add(): void
    {
        csrf->csrfValidate();

        $data = $this->requestArray();

        $chargesDeductions = [];

        foreach ($data['chargesDeductions'] as $key => $item) {
            $chargesDeductions[] = [
                'charges_deduction_id' => $key,
                'netSumMerge' => isset($item['netSumMerge']),
            ];
        }

        $make = [
            'brand_id' => $data['brand_id'],
            'charges_deductions_order' => json_encode($chargesDeductions, JSON_UNESCAPED_UNICODE),
            'top_invoice_text' => $data['top_invoice_text'],
            'bottom_invoice_text' => $data['bottom_invoice_text'],
            'payment_terms' => $data['payment_terms'],
            'custom_brand_name' => $data['custom_brand_name'],
            'user_id' => userObject()->userId,
        ];

        $add = PriceSuggestionSettingModel::query()->updateOrCreate(
            ['brand_id' => $data['brand_id']],
            $make
        );

        if ($add && !empty($_FILES['custom_brand_logo']['name'])) {
            $add->update([
                'custom_brand_logo' => fileHelper->fileUpload(
                    "PriceSuggestionSetting",
                    "custom_brand_logo",
                    $add->id
                )
            ]);
        }

        $this->successCallBack('/PriceSuggestionSetting/main');
    }

    public function edit($id): void
    {
        csrf->csrfValidate();

        $model = PriceSuggestionSettingModel::query()->findOrFail($id);

        // Save current data before editing
        $logData = $model->getAttributes();

        unset($logData['id']);

        $logData['PriceSuggestionSetting_id'] = $model->id;

        PriceSuggestionSetting_logModel::query()->create($logData);

        // Get request data
        $data = $this->requestArray();

        $chargesDeductions = [];

        foreach ($data['chargesDeductions'] ?? [] as $key => $item) {
            $chargesDeductions[] = [
                'charges_deduction_id' => $key,
                'netSumMerge' => isset($item['netSumMerge']),
            ];
        }

        $update = [
            'brand_id' => $data['brand_id'],
            'charges_deductions_order' => json_encode(
                $chargesDeductions,
                JSON_UNESCAPED_UNICODE
            ),
            'top_invoice_text' => $data['top_invoice_text'],
            'bottom_invoice_text' => $data['bottom_invoice_text'],
            'payment_terms' => $data['payment_terms'],
            'custom_brand_name' => $data['custom_brand_name'],
            'user_id' => userObject()->userId,
        ];

        $model->update($update);

        // Update logo if a new file is uploaded
        if (!empty($_FILES['custom_brand_logo']['name'])) {
            $model->update([
                'custom_brand_logo' => fileHelper->fileUpload(
                    "PriceSuggestionSetting",
                    "custom_brand_logo",
                    $model->id
                )
            ]);
        }
        $this->successCallBack('/PriceSuggestionSetting/main');
    }
}
