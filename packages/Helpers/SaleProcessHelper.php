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

    public function productSerialNumberBadge(ProformaInvoiceProductsModel|int $invoiceProduct, bool $showLabel = true): string
    {
        if (gettype($invoiceProduct) == "integer") {
            $invoiceProduct = ProformaInvoiceProductsModel::query()->find($invoiceProduct);
        }

        if ($invoiceProduct) {
            $getProduct = $invoiceProduct->product;
            $getChild = $invoiceProduct->productChild;

            $labelText = "";
            if ($showLabel) {
                $labelText = " - $getProduct->label";
            }
            if ($getChild) {
                $output = '
                    <span class="badge badge badge-light-success" data-toggle="tooltip" data-original-title="' . $getChild->label . '">' . $getChild->serial_number . $labelText . ' <small style="vertical-align: top">?</small></span>
                ';
            } else {
                $output = '
                    <span class="badge badge-light-primary">' . $getProduct->serial_number . $labelText . '</span>
                ';
            }
        }

        return $output ?? '';
    }

}