<?php

namespace App\Controllers\ProductExitParts;

use App\Controllers\scheme\ControllerScheme;
use App\Models\ExitPartsExceptionModel\ExitPartsExceptionModel;
use App\Models\PartExitDebtModel\PartExitDebtModel;
use App\Models\PaymentAllocationModel\PaymentAllocationModel;
use App\Models\PaymentAllocationPartModel\PaymentAllocationPartModel;
use App\Models\ProductExitPartItemsModel\ProductExitPartItemsModel;
use App\Models\ProductExitPartsModel\ProductExitPartsModel;
use App\Models\ProductPartItemModel\ProductPartItemModel;
use App\Models\ProductPartModel\ProductPartModel;
use Exception;
use Illuminate\Support\Facades\DB;
use Packages\Http\Response;

class ProductExitParts extends ControllerScheme
{
    const string singleName = 'اعلام خروج پارت';
    const string pluralName = 'اعلام خروج پارت ها';
    protected string $defaultModel = ProductExitPartsModel::class;

    public function main(): void
    {
        $exitNotallowedList = ProductPartModel::query();
        $exitNotallowedList = dataVisibility()->apply($exitNotallowedList, 'productParts', 'user_id');
        $exitNotallowedList = $exitNotallowedList->whereDoesntHave('productExitPart')->get();
        $exitallowedList = ProductExitPartsModel::query();
        $exitallowedList = dataVisibility()->apply($exitallowedList,'ProductExitParts','user_id');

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
            [
                'vendors/css/tables/datatable/datatables.min',
                'css/ProductExitParts/ProductExitParts'
            ],
            [
                'exitNotallowedList' => $exitNotallowedList,
                'exitallowedList' => $exitallowedList->get(),
            ])->display('ProductExitParts/ProductExitParts.tpl');
    }

    public function addIndex()
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            //'js/ProductExitParts/add-ProductExitParts'
        ], [],
            [//vars
            ]
        )->display('ProductExitParts/add-ProductExitParts.tpl');
    }

    public function editIndex($id)
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        //name this model
        view->setModel();
        view->ui([
            //'js/ProductExitParts/edit-ProductExitParts'
        ], [], [
            //var
        ])->display('ProductExitParts/edit-ProductExitParts.tpl');
    }

    public function add(): void
    {
        csrf->csrfValidate();
        $data = $this->requestArray();
        try {
            ProductExitPartsModel::query()->getConnection()->transaction(function () use ($data) {
                $makeExitPart = [
                    'proforma_invoice_id' => $data['proforma_invoice_id'],
                    'product_part_id' => $data['part_id'],
                    'user_id' => userObject()->userId,
                ];
                $addExitPart = ProductExitPartsModel::query()->create($makeExitPart);
                $get = json_decode($addExitPart->productParts->proformaInvoice->invoiceDetail->charges_deductions, true);
                if (isset($data['exitData'])) {
                    $total_sum_part = 0;
                    foreach ($data['exitData'] as $item) {
                        $exit_amount = numberNormalizer->removePriceSeparator($item['exit_amount']);
                        $sum_unit_price = $item['total_unit_price'] * $exit_amount;
                        $sumTaxTotal = 0;
                        $exit_part_total_sum = 0;
                        $sumTax = [];
                        foreach ($get as $row) {
                            if ($row['netSumMerge']) {
                                $sumTax[] = [
                                    'title' => $row['title'],
                                    'charges_deduction_id' => $row['charges_deduction_id'],
                                    'coefficient' => round($row['coefficient'] - 1, 2),
                                    'netSumMerge' => $row['netSumMerge'],
                                    'identifier' => $row['identifier'],
                                    'sum' => round($sum_unit_price * ($row['coefficient'] - 1))
                                ];
                                $sumTaxTotal += round($sum_unit_price * ($row['coefficient'] - 1));
                                $exit_part_total_sum += round($sum_unit_price * ($row['coefficient'] - 1));
                            } else {
                                $sumTax[] = [
                                    'title' => $row['title'],
                                    'charges_deduction_id' => $row['charges_deduction_id'],
                                    'coefficient' => round($row['coefficient'] - 1, 2),
                                    'netSumMerge' => $row['netSumMerge'],
                                    'identifier' => $row['identifier'],
                                    'sum' => round(($sumTaxTotal + $sum_unit_price) * ($row['coefficient'] - 1))
                                ];
                                $exit_part_total_sum += round(($sumTaxTotal + $sum_unit_price) * ($row['coefficient'] - 1));
                            }
                        }
                        $makeExitPartItems = [
                            'product_exit_part_id' => $addExitPart->id,
                            'product_exit_part_item_id' => $item['part_item_id'],
                            'exit_amount' => $exit_amount,
                            'unit_price' => $item['total_unit_price'],
                            'sum_unit_price' => $sum_unit_price,
                            'invoice_sum_tax_details' => json_encode($sumTax, JSON_UNESCAPED_UNICODE),
                            'exit_part_total_sum' => round($exit_part_total_sum + $sum_unit_price),
                        ];
                        //check allocation part items amount and exit part amount
                        $partItems = ProductPartItemModel::query()->find($item['part_item_id']);
                        if ($partItems->amount < $exit_amount) {
                            throw new Exception('خطا');
                        }
                        $total_sum_part += round($exit_part_total_sum + $sum_unit_price);
                        ProductExitPartItemsModel::query()->create($makeExitPartItems);
                    }
                    $addExitPart->update(['total_sum_part' => $total_sum_part]);
                    $this->dynamicAllocationPaymentToPart($addExitPart->id);
                }
            });
            $this->successCallBack("/ProformaInvoice/process/{$data['proforma_invoice_id']}", 'خروج با موفقیت ثبت شد');
        } catch (\Exception $exception) {
            $this->failedCallBack("/ProformaInvoice/process/{$data['proforma_invoice_id']}", "خطا در ثبت پارت خروج");
        }
    }

    public function settlement(): void
    {
        $data = $this->requestArray();
        $exitPartId = $data['product_exit_part_id'];
        $action = $this->dynamicAllocationPaymentToPart($exitPartId);
        $this->successCallBack("/ProformaInvoice/process/{$data['proforma_invoice_id']}", $action['message']);
    }


    private function dynamicAllocationPaymentToPart($productExitPartId): array
    {
        $partExit = ProductExitPartsModel::query()
            ->lockForUpdate()
            ->findOrFail($productExitPartId);
        $invoiceId = $partExit->proforma_invoice_id;
        $totalDebt = $partExit->total_sum_part;
        $allocatedToPart = PaymentAllocationPartModel::query()
            ->where('product_exit_part_id', $productExitPartId)
            ->sum('amount');
        $remainingDebt = max(0, $totalDebt - $allocatedToPart);
        if ($remainingDebt <= 0) {
            return [
                'success' => true,
                'message' => 'این پارت قبلاً به طور کامل تسویه شده است',
                'total_debt' => $totalDebt,
                'allocated_amount' => 0,
                'remaining_debt' => 0,
                'is_settled' => true
            ];
        }
        $debt = PartExitDebtModel::query()
            ->where('product_exit_part_id', $partExit->id)
            ->where('status', 'part')
            ->lockForUpdate()
            ->first();

        if (!$debt) {
            $debt = PartExitDebtModel::query()->create([
                'product_exit_part_id' => $partExit->id,
                'debt_amount' => $remainingDebt,
                'user_id' => userObject()->userId
            ]);
        }

        $debtId = $debt->id;

        $paymentAllocations = PaymentAllocationModel::query()
            ->where('invoice_id', $invoiceId)
            ->where('status', 1)
            ->orderBy('payment_amount', 'asc')
            ->orderBy('id', 'asc')
            ->lockForUpdate()
            ->get();

        $totalAllocatedNow = 0;
        $allocationDetails = [];
        foreach ($paymentAllocations as $paymentAllocation) {
            if ($remainingDebt <= 0) {
                break;
            }
            $alreadyAllocated = PaymentAllocationPartModel::query()
                ->where('payment_allocation_id', $paymentAllocation->id)
                ->sum('amount');
            $totalPaymentAllocation = $paymentAllocation->payment_amount;
            $remainingAllocation = max(
                0,
                $totalPaymentAllocation - $alreadyAllocated
            );
            if ($remainingAllocation <= 0) {
                continue;
            }
            $allocationAmount = min($remainingAllocation, $remainingDebt);
            $newAllocation = PaymentAllocationPartModel::query()->create([
                'payment_allocation_id' => $paymentAllocation->id,
                'product_exit_part_id' => $partExit->id,
                'debt_id' => $debtId,
                'amount' => $allocationAmount,
                'user_id' => userObject()->userId
            ]);

            $remainingDebt -= $allocationAmount;
            $totalAllocatedNow += $allocationAmount;

            $allocationDetails[] = [
                'payment_allocation_id' => $paymentAllocation->id,
                'payment_allocation_amount' => $totalPaymentAllocation,
                'previously_allocated' => $alreadyAllocated,
                'allocated_now' => $allocationAmount,
                'remaining_allocation' => $remainingAllocation - $allocationAmount,
                'payment_allocation_part_id' => $newAllocation->id
            ];
        }
        $remainingDebt = max(0, $remainingDebt);
        $debt->update([
            'debt_amount' => $remainingDebt
        ]);
        return [
            'success' => true,
            'message' => (
            $remainingDebt <= 0 ? 'پارت خروج با موفقیت تسویه شد' : 'تخصیص انجام شد؛ اما مانده بدهی پارت هنوز تسویه نشده است'),
            'total_debt' => $totalDebt,
            'previous_allocated' => $allocatedToPart,
            'allocated_amount' => $totalAllocatedNow,
            'total_allocated' => $allocatedToPart + $totalAllocatedNow,
            'remaining_debt' => $remainingDebt,
            'is_settled' => $remainingDebt <= 0,
            'debt_id' => $debtId,
            'allocation_details' => $allocationDetails
        ];
    }


    public function exitPartsException(): void
    {
        $exitPartId = $this->requestArray()['exitPartId'];
        try {
            $exitPart = ProductExitPartsModel::query()->findOrFail($exitPartId);
            $makeData = [
                'product_exit_part_id' => $exitPart->id,
                'user_id' => userObject()->userId,
            ];
            ExitPartsExceptionModel::query()->create($makeData);
            Response::success([], 'خروج با بدهی انجام شد');
        } catch (\Exception $exception) {
            Response::error('خروج یافت نشد');
        }
    }

}
