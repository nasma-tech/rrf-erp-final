<?php

namespace App\Controllers\ChequeManagement;

use App\Controllers\scheme\ControllerScheme;
use App\Models\BankAccountModel\BankAccountModel;
use App\Models\ChequeManagementDestinationBankModel\ChequeManagementDestinationBankModel;
use App\Models\ChequeManagementLogModel\ChequeManagementLogModel;
use App\Models\ChequeManagementModel\ChequeManagementModel;
use App\Models\ChequeManagementStatusModel\ChequeManagementStatusModel;
use App\Models\PaymentManagementModel\PaymentManagementModel;
use Illuminate\Support\Facades\DB;
use Packages\Cartable\Cartable;

class ChequeManagement extends ControllerScheme
{
    const string singleName = 'مدیریت چک';
    const string pluralName = 'مدیریت چک ها';
    protected string $defaultModel = ChequeManagementModel::class;
    protected array $extraData = [];
    protected string $successCallBackAddress = "/ChequeManagement/viewIndex/";
    protected string $failedCallBackAddress = "/ChequeManagement/viewIndex/";


    public function main(): void
    {
        $query = ChequeManagementModel::query();
        $query = dataVisibility()->apply($query,'ChequeManagement','user_id')->orderByDesc('id')->get();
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
            //'js/ChequeManagement/ChequeManagement'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            array_merge([
                'list' => $query
            ], $this->extraData)
        )->display('ChequeManagement/ChequeManagement.tpl');
    }

    public function overdueList(): void
    {
        $this->extraData['overdueList'] = ChequeManagementModel::query()
            ->whereNotIn('id', function ($query) {
                $query->select('cheque_management_id')->from('ChequeManagementStatus');
            })->where('cheque_deposit_date', '<', strtotime('today'))->orderByDesc('id')->get();
        $this->main();
    }


    public function viewIndex($id): void
    {
        $checkStatus = ChequeManagementStatusModel::query()->orderByDesc('id')->where('cheque_management_id', $id)->first();
        $getData = $this->defaultModel::query()->find($id);
        $statusView = [
            [
                'value' => 'collected',
                'title' => 'وصول شده',
                'icon'=>'bx bx-check-circle',
                'description' => 'مبلغ چک به حساب واریز شده است',
                'checked' => ($checkStatus && $checkStatus->cheque_status === 'collected')
            ],
            [
                'title' => 'برگشت خورده',
                'value' => 'returned',
                'icon'=>'bx bx-x-circle',
                'description' => 'چک توسط بانک برگشت خورده است.',
                'checked' => ($checkStatus && $checkStatus->cheque_status === 'returned')
            ],
            [
                'title' => 'واگذار شده',
                'value' => 'transferred',
                'icon'=>'bx bx-transfer',
                'description' => 'به شخص یا شرکت دیگری انتقال داده شده است.',
                'checked' => ($checkStatus && $checkStatus->cheque_status === 'transferred')
            ]
        ];
        $cartable = new Cartable(new PaymentManagementModel(),$getData->paymentManagement->id);
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->setModel($getData);
        view->ui([
            'js/ChequeManagement/view-ChequeManagement'
        ], [
            'css/ChequeManagement/view-ChequeManagement'
        ], [
            'cartable'=>$cartable,
            'statusData' => $checkStatus,
            'optionsStatus' => $statusView,
            'bankAccount' => BankAccountModel::query()->where('bank_status', 1)->get(),
            'destinationBank' => ChequeManagementDestinationBankModel::query()->where('cheque_management_id', $id)->first(),
        ])->display('ChequeManagement/view-ChequeManagement.tpl');
    }

    private function makeLog(int $chequeId, array $data, string $methodType): void
    {
        $makeData = [
            'cheque_management_id' => $chequeId,
            'method_type' => $methodType,
            'json_data' => json_encode($data, JSON_UNESCAPED_UNICODE),
            'user_id' => userObject()->userId,
        ];
        ChequeManagementLogModel::query()->create($makeData);
    }

    public function updateCheque($id): void
    {
        csrf->csrfValidate();
        try {
            $methodName = __FUNCTION__;
            ChequeManagementModel::query()->getConnection()->transaction(function () use ($id, $methodName) {
                $data = $this->requestArray();
                $update = ChequeManagementModel::query()->find($id);
                $makeData = [
                    'cheque_number' => $data['cheque_number'],
                    'cheque_amount' => numberNormalizer->removePriceSeparator($data['cheque_amount']),
                    'cheque_deposit_date' => dateTimeHelper->convertDateToTimestamp($data['depositDate']),
                    'sayad_id' => $data['sayad_id']
                ];
                $this->makeLog($id, $update->toArray(), $methodName);
                $update->update($makeData);
            });
            $this->successCallBack("$this->successCallBackAddress$id", 'اطلاعات چک با موفقیت بروزرسانی شد');
        } catch (\Exception $exception) {
            $this->failedCallBack("$this->failedCallBackAddress$id", 'بروزرسانی اطلاعات چک با خطا مواجه شد');
        }
    }

    public function updateChequeStatus($id): void
    {
        csrf->csrfValidate();
        try {
            $data = $this->requestArray();
            $methodName = __FUNCTION__;
            $makeData = [
                'cheque_management_id' => $id,
                'cheque_status' => $data['cheque_status'],
                'status_date' => dateTimeHelper->convertDateToTimestamp($data['status_date']),
                'bank_reference' => $data['bank_reference'],
                'return_reason' => $data['return_reason'] ?? null,
                'user_id' => userObject()->userId,
            ];
            ChequeManagementStatusModel::query()->getConnection()->transaction(function () use ($id, $makeData, $methodName) {
                $this->makeLog($id, $makeData, $methodName);
                ChequeManagementStatusModel::query()->create($makeData);
            });
            $this->successCallBack("$this->successCallBackAddress$id", "وضعیت با موفقیت تغییر کرد");
        } catch (\Exception $exception) {
            $this->failedCallBack("$this->failedCallBackAddress$id", 'خطا در تغییر وضعیت');
        }
    }

    public function destinationBank($id): void
    {
        csrf->csrfValidate();
        try {
            $methodName = __FUNCTION__;
            ChequeManagementDestinationBankModel::query()->getConnection()->transaction(function () use ($id, $methodName) {
                $data = $this->requestArray();
                $makeData = [
                    'cheque_management_id' => $id,
                    'bank_account_id' => $data['bank_account_id'],
                    'destination_deposit_date' => dateTimeHelper->convertDateToTimestamp($data['destination_deposit_date']),
                    'destination_deposit_reference' => $data['destination_deposit_reference'],
                    'user_id' => userObject()->userId,
                ];
                $this->makeLog($id, $makeData, $methodName);
                ChequeManagementDestinationBankModel::query()->create($makeData);
            });
            $this->successCallBack("$this->successCallBackAddress$id", "ثبت اطلاعات با موفقیت انجام شد");
        } catch (\Exception $exception) {
            $this->failedCallBack("$this->failedCallBackAddress$id", "خطا در ثبت اطلاعات");
        }
    }
}
