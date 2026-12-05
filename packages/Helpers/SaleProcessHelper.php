<?php

namespace Packages\Helpers;

use App\Models\ProformaInvoiceProductsModel\ProformaInvoiceProductsModel;

class SaleProcessHelper
{
    public function productUnitBadge(ProformaInvoiceProductsModel|int $invoiceProduct): string
    {
        if (gettype($invoiceProduct) == "integer") {
            $invoiceProduct = ProformaInvoiceProductsModel::query()->find($invoiceProduct);
        }

        if ($invoiceProduct) {
            $getChild = $invoiceProduct->productChild;

            if ($getChild) {
                $output = '
                    <span class="badge badge badge-light-success">' . $getChild->label . '</span>
                ';
            } else {
                $output = '
                    <span class="badge badge-light-primary">' . $invoiceProduct->unit()->label . '</span>
                ';
            }
        }

        return $output ?? '';
    }
}