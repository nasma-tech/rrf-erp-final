<?php

namespace App\Controllers\SaleContracts;

use App\Controllers\scheme\ControllerScheme;
use App\Models\ProformaInvoiceModel\ProformaInvoiceModel;
use App\Models\SaleContractsModel\SaleContractsModel;
use App\Models\SaleContractsStatusModel\SaleContractsStatusModel;
use Packages\Http\Response;
use Packages\Helpers\SaleProcessHelper;

class SaleContracts extends ControllerScheme
{
    const string singleName = 'قرارداد';
    const string pluralName = 'قراردادها';
    protected string $defaultModel = SaleContractsModel::class;

    public function main(): void
    {
        $query = ProformaInvoiceModel::query();
        dataVisibility()->apply(
            $query,
            'ProformaInvoice',
            'user_id'
        );
        $query = $query
            ->whereHas('contract')
            ->with([
                'contract' => function ($query) {
                    $query->withCount('addendum');
                }
            ])
            ->orderByDesc('created_at')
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
                'list' => $query
            ])->display('SaleContracts/SaleContracts.tpl');
    }

    public function saleContractDetail($id): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->setModel($this->defaultModel::query()
            ->withCount('addendum')
            ->find($id));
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
            'js/SaleContracts/SaleContracts'
        ],
            [
                'vendors/css/tables/datatable/datatables.min',
                'css/SaleContracts/SaleContracts'
            ],
            [
                "saleProcessHelper" => new SaleProcessHelper()
            ])->display('SaleContracts/view-SaleContracts.tpl');
    }

    public function convertToContract(): void
    {
        //need csrf
        $needle = [
            'invoiceId'
        ];
        if (validator->validateRequestsData($needle)) {
            $invoiceId = $this->requestArray()['invoiceId'];
            if ($this->convertToContractMethod($invoiceId))
                echo 'convertSuccess';
            else
                echo 'convertFailed';
        }
    }

    public function convertToContractMethod(
        int         $invoiceId,
        string|null $timestamp = null,
        int|null    $userId = null
    ): bool
    {
        if (is_null($timestamp)) {
            $timestamp = time();
        }
        if (is_null($userId)) {
            $userId = userObject()->userId;
        }
        $makeData = [
            'proforma_invoice_id' => $invoiceId,
            'convert_to_contract' => $timestamp,
            'user_id' => $userId,
        ];
        return SaleContractsModel::query()->create($makeData)->save();
    }

    public function closeContract(): void
    {
        $contractId = $this->requestArray()['contractId'];
        $type = $this->requestArray()['type'];
        try {
            $contract = SaleContractsModel::query()->findOrFail($contractId);
            $discrepancy = true;
            if ($type == 'endContract') {
                $products = [
                    'contract' => [],
                    'exit' => []
                ];
                foreach ($contract->proformaInvoice->invoiceProduct as $item) {
                    $products['contract'][$item->id] = $item->amount;
                    foreach ($item->allocation as $row) {
                        $products['exit'][$row->invoice_product_id] =
                            $row->productExitPartItem->exit_amount;
                    }
                }
                $discrepancyList = [];
                foreach ($products['contract'] as $productInvoiceId => $contractAmount) {
                    $allocationAmount = $products['exit'][$productInvoiceId] ?? 0;
                    if ((float)$contractAmount !== (float)$allocationAmount) {
                        $discrepancy = false;
                        $discrepancyList[] = [
                            'productInvoiceId' => $productInvoiceId,
                            'contractAmount' => $contractAmount,
                            'exitAmount' => $allocationAmount,
                        ];
                    }
                }
            }
            if (!$discrepancy) {
                Response::error('به دلیل بالانس نبودن مقدار قرارداد و خروج امکان بستن قرارداد وجود ندارد ابتدا موارد را چک کنید');
            }
            $makeData = [
                'sale_contract_id' => $contract->id,
                'status' => $type,
                'user_id' => userObject()->userId,
            ];
            SaleContractsStatusModel::query()->create($makeData);
            Response::success([], 'قرارداد با موفقیت بسته شد');
        } catch (\Exception $exception) {
            Response::error('خطا در بستن قرارداد');
        }

    }


}
