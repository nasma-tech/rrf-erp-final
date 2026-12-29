<?php

namespace App\Controllers\ProformaInvoiceSettings;

use App\Controllers\scheme\ControllerScheme;
use App\Models\BankAccountModel\BankAccountModel;
use App\Models\BankModel\BankModel;
use App\Models\brandsModel\brandsModel;
use App\Models\ChargesDeductionsModel\ChargesDeductionsModel;
use App\Models\ProformaInvoiceSettings_logModel\ProformaInvoiceSettings_logModel;
use App\Models\ProformaInvoiceSettingsModel\ProformaInvoiceSettingsModel;

class ProformaInvoiceSettings extends ControllerScheme

{
    const string singleName = 'تنظمات پیشفاکتور';
    const string pluralName = 'تنظیمات پیشفاکتورها';
    protected string $defaultModel = ProformaInvoiceSettingsModel::class;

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
            //'js/ProformaInvoiceSettings/ProformaInvoiceSettings'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                'list' => ProformaInvoiceSettingsModel::query()->get()
            ])->display('ProformaInvoiceSettings/ProformaInvoiceSettings.tpl');
    }

    public function addIndex(): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            'vendors/js/Sortable/Sortable.min',
            'js/ProformaInvoiceSettings/add|edit-ProformaInvoiceSettings'
        ], [],
            [
                'brands' => brandsModel::query()->get(),
                'chargesDeductions' => ChargesDeductionsModel::query()->get()
            ]
        )->display('ProformaInvoiceSettings/add|edit-ProformaInvoiceSettings.tpl');
    }

    public function editIndex($id): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        //name this model
        view->setModel(ProformaInvoiceSettingsModel::query()->findOrFail($id));
        view->ui([
            'vendors/js/Sortable/Sortable.min',
            'js/ProformaInvoiceSettings/add|edit-ProformaInvoiceSettings'
        ], [], [
            //var
            'brands' => brandsModel::query()->get(),
            'Bank' => BankModel::query()->get(),
            'chargesDeductions' => ChargesDeductionsModel::query()->get(),
            'bankList' => BankAccountModel::all(),
        ])->display('ProformaInvoiceSettings/add|edit-ProformaInvoiceSettings.tpl');
    }

    public function getChargesDeductionsSetting(): void
    {
        $brandId = $this->requestArray()['brandId'];
        $get = ProformaInvoiceSettingsModel::query()->where('brand_id', $brandId)->first();
        if ($get) {
            $decode = json_decode($get->charges_deductions_order, true);
            $result = [];
            foreach ($decode as $item) {
                $chargesDeductionInfo = ChargesDeductionsModel::query()->find($item['charges_deduction_id']);
                $result[] = [
                    'id' => $chargesDeductionInfo['id'],
                    'title' => $chargesDeductionInfo->title,
                    'identifier' => $chargesDeductionInfo->identifier,
                    'coefficient' => $chargesDeductionInfo->coefficient,
                    'netSumMerge' => $item['netSumMerge'],
                ];
            }
            echo json_encode($result, JSON_UNESCAPED_UNICODE);
        } else {
            echo 'notFound';
        }
    }

    public function getProformaInvoiceSettings(): void
    {
        $brandId = $this->requestArray()['brandId'];
        $get = ProformaInvoiceSettingsModel::query()->where('brand_id', $brandId)->first();
        if ($get) {
            $decode = json_decode($get->charges_deductions_order, true);
            $result = [];
            foreach ($decode as $item) {
                $chargesDeductionInfo = ChargesDeductionsModel::query()->find($item['charges_deduction_id']);
                $result['chargesDeduction'][] = [
                    'id' => $chargesDeductionInfo['id'],
                    'title' => $chargesDeductionInfo->title,
                    'identifier' => $chargesDeductionInfo->identifier,
                    'coefficient' => $chargesDeductionInfo->coefficient,
                    'netSumMerge' => $item['netSumMerge'],
                ];
            }
            $result['settings'] = [
                'bottom_invoice_text' => $get->bottom_invoice_text,
                'payment_terms' => $get->payment_terms,
            ];
            echo json_encode($result, JSON_UNESCAPED_UNICODE);
        } else {
            echo 'notFound';
        }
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
            'creditCardNumber' => $data['creditCard'],
            'bottom_invoice_text' => $data['bottom_invoice_text'],
            'payment_terms' => $data['payment_terms'],
            'custom_brand_name' => $data['custom_brand_name'],
            'user_id' => userObject()->userId,
        ];

        $add = ProformaInvoiceSettingsModel::query()->updateOrCreate(
            ['brand_id' => $data['brand_id']],
            $make
        );

        if ($add && !empty($_FILES['custom_brand_logo']['name'])) {
            $add->update([
                'custom_brand_logo' => fileHelper->fileUpload(
                    "proformaInvoiceSettings",
                    "custom_brand_logo",
                    $add->id
                )
            ]);
        }

        $this->successCallBack('/ProformaInvoiceSettings/main');
    }

    public function edit($id): void
    {
        csrf->csrfValidate();
        $model = ProformaInvoiceSettingsModel::query()->findOrFail($id);

        $logData = $model->getAttributes();
        unset($logData['id']);

        $logData['ProformaInvoiceSettings_id'] = $model->id;

        ProformaInvoiceSettings_logModel::query()->create($logData);

        $data = $this->requestArray();
        $bankAccount = [];
        foreach ($data['bankAccount'] as $key => $item){
            if ($item['activeOrDeActive'] == 1){
                array_push($bankAccount, $key);
            }
        }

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
            'creditCardNumber' => json_encode($bankAccount),
            'top_invoice_text' => $data['top_invoice_text'],
            'bottom_invoice_text' => $data['bottom_invoice_text'],
            'payment_terms' => $data['payment_terms'],
            'custom_brand_name' => $data['custom_brand_name'],
            'user_id' => userObject()->userId,
        ];
        $brandExists = ProformaInvoiceSettingsModel::query()
            ->where('brand_id', $data['brand_id'])
            ->where('id', '!=', $model->id)
            ->exists();

        if ($brandExists) {
            $this->failedCallBack('/ProformaInvoiceSettings/main','برای این برند قبلاً تنظیمات ثبت شده است');
            return;
        }
        $model->update($update);

        if (!empty($_FILES['custom_brand_logo']['name'])) {
            $model->update([
                'custom_brand_logo' => fileHelper->fileUpload(
                    "proformaInvoiceSettings",
                    "custom_brand_logo",
                    $model->id
                )
            ]);
        }

        $this->successCallBack('/ProformaInvoiceSettings/main');
    }

}
