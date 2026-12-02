<?php

namespace App\Controllers\ChequeManagement;

use App\Controllers\scheme\ControllerScheme;
use App\Models\BankAccountModel\BankAccountModel;
use App\Models\ChequeManagementDestinationBankModel\ChequeManagementDestinationBankModel;
use App\Models\ChequeManagementLogModel\ChequeManagementLogModel;
use App\Models\ChequeManagementModel\ChequeManagementModel;
use App\Models\ChequeManagementStatusModel\ChequeManagementStatusModel;
use Illuminate\Support\Facades\DB;

class ChequeManagement extends ControllerScheme
{
    const string singleName = 'مدیریت چک';
    const string pluralName = 'مدیریت چک ها';
    protected string $defaultModel = ChequeManagementModel::class;
    protected string $successCallBackAddress = "/ChequeManagement/viewIndex/";
    protected string $failedCallBackAddress = "/ChequeManagement/viewIndex/";
    protected string $notFoundCallBackAddress = "/ChequeManagement/main";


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
            //'js/ChequeManagement/ChequeManagement'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                'list' => ChequeManagementModel::query()->get()
            ])->display('ChequeManagement/ChequeManagement.tpl');
    }


    public function viewIndex($id): void
    {
        $checkStatus = ChequeManagementStatusModel::query()->orderByDesc('id')->where('cheque_management_id', $id)->first();
        $statusView = [
            [
                'value' => 'pending',
                'title' => 'در انتظار وصول',
                'description' => 'چک هنوز تعیین تکلیف نشده است',
                'checked' => ($checkStatus && $checkStatus->cheque_status == 'pending')
            ],
            [
                'value' => 'collected',
                'title' => 'وصول شده',
                'description' => 'مبلغ چک به حساب واریز شده است',
                'checked' => ($checkStatus && $checkStatus->cheque_status == 'collected')
            ],
            [
                'title' => 'برگشت خورده',
                'value' => 'returned',
                'description' => 'چک توسط بانک برگشت خورده است',
                'checked' => ($checkStatus && $checkStatus->cheque_status == 'returned')
            ]
        ];
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->setModel($this->defaultModel::query()->find($id));
        view->ui([
            'js/ChequeManagement/view-ChequeManagement'
        ], [
            'css/ChequeManagement/view-ChequeManagement'
        ], [
            'statusData' => $checkStatus,
            'optionsStatus' => $statusView,
            'bankAccount' => BankAccountModel::query()->where('bank_status', 1)->get()
        ])->display('ChequeManagement/view-ChequeManagement.tpl');
    }

    private function makeLog(int $chequeId, array $data, string $methodType): bool
    {
        $makeData = [
            'cheque_management_id' => $chequeId,
            'method_type' => $methodType,
            'json_data' => json_encode($data, JSON_UNESCAPED_UNICODE),
            'user_id' => userObject()->userId,
        ];
        if (ChequeManagementLogModel::query()->create($makeData))
            return true;
        else
            return false;
    }

    public function updateCheque($id): void
    {
        csrf->csrfValidate();
        $data = $this->requestArray();
        $update = ChequeManagementModel::query()->find($id);
        if ($update) {
            $makeData = [
                'cheque_number' => $data['cheque_number'],
                'cheque_amount' => numberNormalizer->removePriceSeparator($data['cheque_amount']),
                'cheque_deposit_date' => dateTimeHelper->convertDateToTimestamp($data['depositDate']),
                'cheque_owner_name' => $data['owner_name'],
                'sayad_id' => $data['sayad_id']
            ];
            if ($this->makeLog($id, $update->toArray(), __FUNCTION__)) {
                $update = $update->update($makeData);
                if ($update)
                    $this->successCallBack("$this->successCallBackAddress$id", 'اطلاعات چک با موفقیت بروزرسانی شد');
            } else
                $this->failedCallBack("$this->failedCallBackAddress$id", 'بروزرسانی اطلاعات چک با خطا مواجه شد');
        } else {
            $this->failedCallBack("$this->notFoundCallBackAddress", 'چک یافت نشد');
        }
    }

    public function updateChequeStatus($id): void
    {
        csrf->csrfValidate();
        $data = $this->requestArray();
        $makeData = [
            'cheque_management_id' => $id,
            'cheque_status' => $data['cheque_status'],
            'status_date' => dateTimeHelper->convertDateToTimestamp($data['status_date']),
            'bank_reference' => $data['bank_reference'],
            'return_reason' => $data['return_reason'] ?? null,
            'user_id' => userObject()->userId,
        ];
        if ($this->makeLog($id, $makeData, __FUNCTION__)) {
            $insertStatus = ChequeManagementStatusModel::query()->create($makeData);
            if ($insertStatus) {
                $this->successCallBack("$this->successCallBackAddress$id", "وضعیت با موفقیت تغییر کرد");
            } else
                $this->failedCallBack("$this->failedCallBackAddress$id", 'خطا در تغییر وضعیت');
        } else
            $this->failedCallBack("$this->failedCallBackAddress$id", 'خطا در dwadwaتغییر وضعیت');

    }

    public function destinationBank($id): void
    {
        csrf->csrfValidate();
        try {
            DB::transaction(function () use ($id) {
                $data = $this->requestArray();
                $makeData = [
                    'cheque_management_id' => $id,
                    'bank_account_id' => $data['bank_account_id'],
                    'destination_deposit_date' => dateTimeHelper->convertDateToTimestamp($data['destination_deposit_date']),
                    'destination_deposit_reference' => $data['destination_deposit_reference'],
                    'user_id' => userObject()->userId,
                ];
                $this->makeLog($id, $makeData, __FUNCTION__);
                ChequeManagementDestinationBankModel::query()->create($makeData);
            });
            $this->successCallBack("$this->successCallBackAddress$id", "ثبت اطلاعات با موفقیت انجام شد");
        } catch (\Exception $exception) {
            $this->failedCallBack("$this->failedCallBackAddress$id", "خطا در ثبت اطلاعات");
        }
    }
}
