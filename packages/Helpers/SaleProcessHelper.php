<?php

namespace Packages\Helpers;

use App\Models\ProformaInvoiceProductsModel\ProformaInvoiceProductsModel;
use Illuminate\Database\Eloquent\Model;

class SaleProcessHelper
{
    public function productUnitBadge(
        int     $invoiceProduct,
        ?string $model = null,
        bool    $justReturnValue = false
    ): string
    {
        $model = ($model ?? ProformaInvoiceProductsModel::class)::query();

        $invoiceProduct = $model->find($invoiceProduct);

        if (!$invoiceProduct) {
            return '';
        }

        $getChild = $invoiceProduct->productChild;

        $unit = $invoiceProduct->unit();

        if ($justReturnValue) {
            return (($getChild) ? "{$getChild->measurementUnit->label} {$getChild->convert_ratio} عددی" : $unit->label);
        }

        if ($getChild) {
            return '<span class="badge badge-light-success">'
                . htmlspecialchars("{$getChild->measurementUnit->label} {$getChild->convert_ratio} عددی", ENT_QUOTES, 'UTF-8')
                . '</span>';
        }

        if (!$unit) {
            return '';
        }

        return '<span class="badge badge-light-primary">'
            . htmlspecialchars($unit->label, ENT_QUOTES, 'UTF-8')
            . '</span>';
    }

    public function productSerialNumberBadge(
        int     $invoiceProduct,
        ?string $model = null,
        string  $productRelationName = "product"
    ): string
    {
        $model = ($model ?? ProformaInvoiceProductsModel::class)::query();

        $invoiceProduct = $model->find($invoiceProduct);

        if ($invoiceProduct) {
            $getProduct = $invoiceProduct->$productRelationName;
            $getChild = $invoiceProduct->productChild;

            if ($getChild) {
                $output = '
                    <span class="badge badge badge-light-success">' . $getChild->serial_number . '</span>
                ';
            } else {
                $output = '
                    <span class="badge badge-light-primary">' . $getProduct->serial_number . '</span>
                ';
            }
        }

        return $output ?? '';
    }

    public function productLabelBadge(
        int     $invoiceProduct,
        ?string $model = null,
        string  $productRelationName = "product",
        bool    $justReturnValue = false
    ): string
    {
        $model = ($model ?? ProformaInvoiceProductsModel::class)::query();

        $invoiceProduct = $model->find($invoiceProduct);

        if ($invoiceProduct) {
            $getProduct = $invoiceProduct->$productRelationName;
            $getChild = $invoiceProduct->productChild;

            if ($justReturnValue) {
                $output = (($getChild) ? $getChild->label : $getProduct->label);
            } else {
                if ($getChild) {
                    $output = '
                    <span class="badge badge badge-light-success">' . $getChild->label . '</span>
                ';
                } else {
                    $output = '
                    <span class="badge badge-light-primary">' . $getProduct->label . '</span>
                ';
                }
            }

        }

        return $output ?? '';
    }


}