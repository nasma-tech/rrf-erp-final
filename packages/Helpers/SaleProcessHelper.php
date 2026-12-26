<?php

namespace Packages\Helpers;

use App\Models\ProformaInvoiceProductsModel\ProformaInvoiceProductsModel;

class SaleProcessHelper
{
    public function productUnitBadge(ProformaInvoiceProductsModel|int|null $invoiceProduct): string
    {
        if (is_int($invoiceProduct)) {
            $invoiceProduct = ProformaInvoiceProductsModel::query()->find($invoiceProduct);
        }

        if (!$invoiceProduct) {
            return '';
        }

        $getChild = $invoiceProduct->productChild;

        if ($getChild) {
            return '
            <span class="badge badge-light-success">'
                . htmlspecialchars($getChild->label, ENT_QUOTES, 'UTF-8') .
                '</span>
        ';
        }

        $unit = $invoiceProduct->unit();

        if (!$unit) {
            return '';
        }

        return '
        <span class="badge badge-light-primary">'
            . htmlspecialchars($unit->label, ENT_QUOTES, 'UTF-8') .
            '</span>
    ';
    }

    public function productSerialNumberBadge(ProformaInvoiceProductsModel|int $invoiceProduct, bool $showLabel = true): string
    {
        if (is_int($invoiceProduct)) {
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