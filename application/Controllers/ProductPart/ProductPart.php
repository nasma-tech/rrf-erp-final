<?php

namespace App\Controllers\ProductPart;

use App\Controllers\scheme\ControllerScheme;
use App\Models\ProductPartItemModel\ProductPartItemModel;
use App\Models\ProductPartModel\ProductPartModel;
use App\Models\SaleContractsModel\SaleContractsModel;

class ProductPart extends ControllerScheme
{
    const string singleName = 'تخصیص پارت';
    const string pluralName = 'تخصیص پارت';
    protected string $defaultModel = ProductPartModel::class;

    public function main(): void
    {
        $notAllocated = SaleContractsModel::query();
        $notAllocated = dataVisibility()->apply($notAllocated, 'SaleContracts', 'user_id');
        $notAllocated = $notAllocated->whereHas('proformaInvoice')
            ->whereDoesntHave('proformaInvoice.productPart')
            ->whereDoesntHave('contractStatus')
            ->get();
        $allocated = ProductPartModel::query();
        $allocated = dataVisibility()->apply($allocated,'productParts','user_id');
        $allocated = $allocated->get();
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
            //'js/ProductPart/ProductPart'
        ],
            [
                'vendors/css/tables/datatable/datatables.min',
                'css/ProductPart/ProductPart'
            ],
            [
                'notAllocated' => $notAllocated,
                'allocated' => $allocated
            ])->display('ProductPart/ProductPart.tpl');
    }

    public function addProductPart(int $invoiceId, int $warehouseId)
    {
        return ProductPartModel::query()->create([
            'proforma_invoice_id' => $invoiceId,
            'warehouse_id' => $warehouseId,
            'user_id' => userObject()->userId
        ]);
    }

    public function addProductPartItem(int $partId, int $proformaInvoiceProductId, int $amount)
    {
        return ProductPartItemModel::query()->create([
            "part_id" => $partId,
            "invoice_product_id" => $proformaInvoiceProductId,
            "amount" => numberNormalizer->removePriceSeparator($amount),
            "user_id" => userObject()->userId,
        ]);
    }

    public function removeProductPartForm(int $partId)
    {
        csrf->csrfValidate();
        echo json_encode($this->removeProductPart($partId), JSON_UNESCAPED_UNICODE);
    }

    public function removeProductPart(int $partId)
    {
        $get = $this->defaultModel::query()->find($partId);
        $output = $this->defaultOutput();

        if ($get) {
            $exitPart = $get->productExitPart;

            if (!$exitPart) {
                $exitWarehousePackage = $get->exitWarehousePackage;
                //productPart
                $get->delete();
                $get->productPartItems()->delete();

                //exitWarehouse
                if ($exitWarehousePackage) {
                    $exitWarehousePackage->delete();
                    $exitWarehousePackage->exitWarehouseItems()->delete();
                }

                $output = $this->successOutput('حذف پارت انجام شد');
            } else {
                $output['message'] = 'پارت دارای خروج می باشد';
            }
        } else {
            $output['message'] = 'پارت یافت نشد';
        }

        return $output;
    }
}
