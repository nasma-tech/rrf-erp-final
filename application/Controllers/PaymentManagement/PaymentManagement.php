<?php

namespace App\Controllers\PaymentManagement;

//use App\Controllers\PaymentAllocation\PaymentAllocation;
//use App\Controllers\PaymentMethod\PaymentMethod;
use App\Controllers\PaymentAllocation\PaymentAllocation;
use App\Controllers\scheme\ControllerScheme;

//use App\Models\BankAccountModel\BankAccountModel;
//use App\Models\BankListModel\BankListModel;
//use App\Models\ChequeManagementModel\ChequeManagementModel;
//use App\Models\colorsModel\colorsModel;
//use App\Models\PaymentAllocationModel\PaymentAllocationModel;
//use App\Models\PaymentAllocationTypeModel\PaymentAllocationTypeModel;
use App\Models\ChequeManagementModel\ChequeManagementModel;
use App\Models\PaymentAllocationTypeModel\PaymentAllocationTypeModel;
use App\Models\PaymentManagementModel\PaymentManagementModel;
use App\Models\PaymentMethodModel\PaymentMethodModel;
use JetBrains\PhpStorm\NoReturn;
use Packages\Cartable\Cartable;
use Packages\Http\Response;
use PHPMailer\PHPMailer\Exception;

class PaymentManagement extends ControllerScheme
{
    const string singleName = 'مدیریت واریزی';
    const string pluralName = 'مدیریت واریزی ها';
    protected string $defaultModel = PaymentManagementModel::class;

    public function main(): void
    {
        $query = PaymentManagementModel::query();
        $query = dataVisibility()->apply($query,'PaymentManagement','user_id')->orderByDesc('id')->get();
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
            //'js/PaymentManagement/PaymentManagement'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                'list' => $query
            ])->display('PaymentManagement/PaymentManagement.tpl');
    }

    public function addIndex()
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            'js/PaymentManagement/add-PaymentManagement'
        ], [
            'css/PaymentManagement/add-PaymentManagement'
        ],
            [
//                'bankAccounts' => BankAccountModel::query()->where('bank_list_id', '!=', 0)->get(),
//                'bankList' => new BankListModel()
            ]
        )->display('PaymentManagement/add-PaymentManagement.tpl');
    }

    public function editIndex($id)
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        //name this model
        view->setModel();
        view->ui([
            //'js/PaymentManagement/edit-PaymentManagement'
        ], [], [
            //var
        ])->display('PaymentManagement/edit-PaymentManagement.tpl');
    }

    public function viewIndex($id): void
    {
        $getData = PaymentManagementModel::query()->find($id);
        if ($getData->payment_method_id == 1){
            //در صورتی که چک باشد به این صفحه ریدایرکت میشود
            redirect("/ChequeManagement/viewIndex/$getData->cheque_management_id");
        }
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->setModel($getData);
        $cartable = new Cartable(new PaymentManagementModel(),$id);
        view->ui([
            //'js/PaymentManagement/edit-PaymentManagement'
        ], [
            'css/PaymentManagement/view-PaymentManagement'
        ], [
            'cartable'=>$cartable
        ])->display('PaymentManagement/view-PaymentManagement.tpl');
    }

    public function add(): void
    {
        $this->validateCSRF();
        $request = $this->requestArray();
        $output = [
            'status' => false
        ];

        $validationKey = [];

        //validate request
        foreach ($request as $key => $item) {
            if (!$item) {
                $validationKey[] = $key;
            }
        }

        //validate cheque document upload
        if (isset($_FILES['cheque_document'])) {
            if ($_FILES['cheque_document']['size'] == 0) {
                $validationKey[] = 'cheque_document';
            }
        }

        //validate payment document upload
        if (isset($_FILES['payment_documents'])) {
            foreach ($_FILES['payment_documents']['size'] as $item) {
                if ($item == 0) {
                    $validationKey[] = 'payment_documents';
                }
            }
        }

        if (count($validationKey) > 0) {
            Response::error('خطا در ثبت درخواست');
        } else {
            $requestId = '';
            switch ($request['payment_method_id']) {
                case 1:
                    $arrayFill = [
                        'cheque_deposit_date' => dateTimeHelper->convertDateToTimestamp($request['cheque_deposit_date']),
                        'cheque_number' => persianTextNormalizer->persianNumberToEnglish($request['cheque_number']),
                        'cheque_amount' => numberNormalizer->removePriceSeparator($request['cheque_amount']),
                        'cheque_description' => $request['cheque_description'],
                        'user_id' => userObject()->userId
                    ];
                    $addCheque = ChequeManagementModel::query()->create($arrayFill);
                    if ($addCheque) {
                        $lastId = $addCheque->id;
                        $document = fileHelper->fileUpload('ChequeManagement', 'cheque_document', $lastId);
                        ChequeManagementModel::query()->find($lastId)->update([
                            'cheque_document' => $document
                        ]);
                        $arrayFill = [
                            'contact_id' => $request['contact_id'],
                            'payment_method_id' => $request['payment_method_id'],
                            'cheque_management_id' => $lastId,
                            'user_id' => userObject()->userId,
                        ];
                        $add = PaymentManagementModel::query()->create($arrayFill);
                        if ($add) {
                            $cartable = new Cartable(new PaymentManagementModel(), $add->id);
                            $cartable->attachSchemaToCartable(1, [
                                4 => 17
                            ]);
                            $cartable->submitCartable('ثبت چک');
                            Response::success([
                                'paymentId' => $add->id,
                                'amount' => $addCheque->cheque_amount,
                                'contactId' => $add->contact_id
                            ], 'چک با موفقیت ثبت شد');
                        } else {
                            Response::error('خطا در ثبت چک');
                        }
                    }
                    break;
                default:
                    $arrayFill = [
                        'contact_id' => $request['contact_id'],
                        'payment_method_id' => $request['payment_method_id'],
                        'bank_account_id' => $request['bank_account_id'],
                        'reference_no' => persianTextNormalizer->persianNumberToEnglish($request['reference_no']),
                        'date_deposit' => dateTimeHelper->convertDateToTimestamp($request['date_deposit']),
                        'amount_paid' => persianTextNormalizer->persianNumberToEnglish(numberNormalizer->removePriceSeparator($request['amount_paid'])),
                        'payment_description' => $request['payment_description'],
                        'user_id' => userObject()->userId,
                    ];
                    $add = PaymentManagementModel::query()->create($arrayFill);
                    if ($add) {
                        $document = fileHelper->uploadMultipleFiles('PaymentManagement', fileHelper->normalizeUploadedFiles('payment_documents'), $add->id);
                        $add->update([
                            'payment_documents' => json_encode($document)
                        ]);
                        $cartable = new Cartable(new PaymentManagementModel(), $add->id);
                        $cartable->attachSchemaToCartable(1);
                        $cartable->submitCartable('ثبت واریزی');
                        Response::success([
                            'paymentId' => $add->id,
                            'amount' => $add->amount_paid,
                            'contactId' => $add->contact_id
                        ], 'واریزی با موفقیت ثبت شد');
                    }
                    break;
            }
        }
    }

    public function getPayments(): void
    {
        $contactId = $this->requestArray()['contactId'];
//        $get = $this->defaultModel::byPermission()->where('contact_id', $contactId)->get();
        $get = $this->defaultModel::byPermission()->where('contact_id', 0)->get();
//        var_print($get);
//        die();
        $result = [];
        $getType = PaymentAllocationTypeModel::all();
        $allocation = new PaymentAllocation();
        foreach ($getType as $item) {
            $result['allocationType'][] = [
                'id' => $item->id,
                'title' => $item->allocation_title
            ];
        }
        foreach ($get as $item) {
            if (($item->payment_status === 1) && $allocation->checkRemaining($item->id) > 0) {
                if ($item->payment_method_id !== 1) {
                    $bankData = $item->bankAccountData?->bankData;
                    $result['payment'][] = [
                        'id' => $item->id,
                        'bankName' => $bankData?->bank_list_name,
                        'branchName' => $item->bankAccountData?->bank_branch_name,
                        'paymentMethod' => $item->paymentMethodData?->title,
                        'referenceNo' => $item?->reference_no,
                    ];
                } else {
                    $result['cheque'][] = [
                        'id' => $item->id,
                        'chequeNumber' => $item->chequeData->cheque_number
                    ];
                }
            }
        }
        if (!empty($result)) {
            echo json_encode($result, JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE);
        }
    }
//    public function getPayments(): void
//    {
//        $contactId = $this->requestArray()['contactId'];
//        $get = $this->defaultModel::byPermission()->where('contact_id', $contactId)->get();
//        $result = [];
//        $getType = PaymentAllocationTypeModel::all();
//        $allocation = new PaymentAllocation();
//        foreach ($getType as $item) {
//            $result['allocationType'][] = [
//                'id' => $item->id,
//                'title' => $item->allocation_title
//            ];
//        }
//        foreach ($get as $item) {
//            if (($item->payment_status === 1) && $allocation->checkRemaining($item->id) > 0) {
//                if ($item->payment_method_id !== 1) {
//                    $bankData = $item->bankAccountData->bankData;
//                    $result['payment'][] = [
//                        'id' => $item->id,
//                        'bankName' => $bankData->bank_list_name,
//                        'branchName' => $item->bankAccountData->bank_branch_name,
//                        'paymentMethod' => $item->paymentMethodData->title,
//                        'referenceNo' => $item->reference_no,
//                    ];
//                } else {
//                    $result['cheque'][] = [
//                        'id' => $item->id,
//                        'chequeNumber' => $item->chequeData->cheque_number
//                    ];
//                }
//            }
//        }
//        if (!empty($result)) {
//            echo json_encode($result, JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE);
//        }
//    }

    public function getRemainingPayment(): void
    {
        $paymentManagementId = $this->requestArray()['paymentManagementId'];
        $allocation = new PaymentAllocation();
        echo $allocation->checkRemaining($paymentManagementId);
    }

    #[NoReturn]
    public function getPaymentType(): void
    {
        Response::success(PaymentAllocationTypeModel::query()
            ->select([
                'id',
                'allocation_title as title'
            ])->get());
    }

}
