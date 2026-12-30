<?php

namespace App\Controllers\PaymentAllocation;

use App\Controllers\scheme\ControllerScheme;
use App\Models\PaymentAllocationModel\PaymentAllocationModel;
use App\Models\PaymentManagementModel\PaymentManagementModel;
use App\Models\ProformaInvoiceModel\ProformaInvoiceModel;
use JetBrains\PhpStorm\NoReturn;
use Packages\Cartable\Cartable;
use Packages\Http\Response;

class PaymentAllocation extends ControllerScheme
{
    const string singleName = 'تخصیص واریزی';
    const string pluralName = 'تخصیص واریزی ها';
    protected string $defaultModel = PaymentAllocationModel::class;

    public function main(): void
    {
        $query = PaymentAllocationModel::query();
        $query = dataVisibility()->apply($query, 'PaymentAllocation', 'user_id')->orderByDesc('id')->get();
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->setModel($this->defaultModel::all());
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
            //'js/PaymentAllocation/PaymentAllocation'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                'list' => $query
            ])->display('PaymentAllocation/PaymentAllocation.tpl');
    }

    public function addIndex(): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            //'js/PaymentAllocation/add-PaymentAllocation'
        ], [],
            [//vars
            ]
        )->display('PaymentAllocation/add-PaymentAllocation.tpl');
    }

    public function editIndex($id): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        //name this model
        view->setModel(PaymentAllocationModel::query()->find($id));
        view->ui([
            //'js/PaymentAllocation/edit-PaymentAllocation'
        ], [], [
            //var
        ])->display('PaymentAllocation/edit-PaymentAllocation.tpl');
    }

    public function viewIndex($id): void
    {
        $cartable = new Cartable(new PaymentAllocationModel(), $id);
        $getData = $this->defaultModel::query()->find($id);
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->setModel($getData);
        view->ui([
            'js/PaymentAllocation/view-PaymentAllocation'
        ], [
            'css/PaymentAllocation/view-PaymentAllocation'
        ], [
            'cartable' => $cartable,
        ])->display('PaymentAllocation/view-PaymentAllocation.tpl');
    }


//    public function submitPaymentAllocation(): void
//    {
//        csrf->csrfValidate();
//        $request = $this->requestArray();
//        $paymentAmount = numberNormalizer->removePriceSeparator($request['payment_amount']);
//        if ($paymentAmount > $this->checkRemaining($request['payment_management_id'])) {
//            echo json_encode([
//                'status' => false,
//                'message' => 'مقدار واریزی بیشتر از حد مجاز'
//            ], JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE);
//        } else {
//            $add = PaymentAllocationModel::query()->create([
//                'payment_management_id' => $request['payment_management_id'],
//                'payment_allocation_type_id' => $request['payment_allocation_type_id'],
//                'invoice_id' => $request['invoiceId'],
//                'payment_amount' => numberNormalizer->removePriceSeparator($request['payment_amount']),
//                'user_id' => userObject()->userId
//            ]);
//            if ($add) {
//                $cartable = new Cartable(new PaymentAllocationModel(), $add->id);
//                $cartable->attachSchemaToCartable(2);
//                $cartable->submitCartable();
//
//                echo json_encode([
//                    'status' => true,
//                    'message' => 'تخصیص با موفقیت انجام شد'
//                ], JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE);
//            }
//        }
//    }
    public function submitPaymentAllocation(): void
    {
        csrf->csrfValidate();
        $request = $this->requestArray();
        $paymentAmount = numberNormalizer->removePriceSeparator($request['payment_amount']);
        if ($paymentAmount > $this->checkRemaining($request['payment_management_id'])) {
            echo json_encode([
                'status' => false,
                'message' => 'مقدار واریزی بیشتر از حد مجاز'
            ], JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE);
        } else {
            $invoiceData = ProformaInvoiceModel::query()->find($request['invoiceId'])->toArray();
            $paymentManageMentData = paymentManagementModel::query()->find($request['payment_management_id']);
            if ($paymentManageMentData) {
                $paymentManageMentData->update([
                    'contact_id' => $invoiceData['contact_id'],
                ]);
            }
            $add = PaymentAllocationModel::query()->create([
                'payment_management_id' => $request['payment_management_id'],
                'payment_allocation_type_id' => $request['payment_allocation_type_id'],
                'invoice_id' => $request['invoiceId'],
                'payment_amount' => numberNormalizer->removePriceSeparator($request['payment_amount']),
                'user_id' => userObject()->userId
            ]);
            if ($add) {
                $cartable = new Cartable(new PaymentAllocationModel(), $add->id);
                $cartable->attachSchemaToCartable(2);
                $cartable->submitCartable();

                echo json_encode([
                    'status' => true,
                    'message' => 'تخصیص با موفقیت انجام شد'
                ], JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE);
            }
        }
    }

    public function checkRemaining($paymentManagementId)
    {
        $paymentManagement = PaymentManagementModel::query()->find($paymentManagementId);
        $allocation = PaymentAllocationModel::query()->where([
            'payment_management_id' => $paymentManagementId
        ]);
        $sumAllocation = $allocation->sum('payment_amount');
        return match ($paymentManagement->payment_method_id) {
            1 => $paymentManagement->chequeData->cheque_amount - $sumAllocation,
            default => $paymentManagement->amount_paid - $sumAllocation,
        };
    }

    public function allocationPaymentInPaymentManagement(): void
    {
        csrf->csrfValidate();
        try {
            $data = $this->requestArray();
            $this->checkRequired([
                'allocation' => 'تخصیص داده نشده'
            ], $data);
            $makeData = [];
            foreach ($data['allocation'] as $item) {
                $makeData[] = [
                    'payment_management_id' => $data['paymentId'],
                    'payment_allocation_type_id' => $item['allocationType'],
                    'invoice_id' => $item['invoiceId'],
                    'payment_amount' => numberNormalizer->removePriceSeparator($item['paymentAmount']),
                    'user_id' => userObject()->userId
                ];
                $allocation = PaymentAllocationModel::query()->create($makeData);
                $cartable = new Cartable(new PaymentAllocationModel(), $allocation->id);
                $cartable->attachSchemaToCartable(2);
                $cartable->submitCartable();
            }
            Response::success(message: "تخصیص با موفقیت انجام شد");
        } catch (\Exception $exception) {
            Response::error("تخصیص با خطا مواجه شد");
        }

    }
}
