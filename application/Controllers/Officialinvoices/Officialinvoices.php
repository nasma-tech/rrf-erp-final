<?php

namespace App\Controllers\Officialinvoices;

use App\Controllers\scheme\ControllerScheme;
use App\Models\OfficialinvoicesModel\OfficialinvoicesModel;
use App\Models\ProductExitPartItemsModel\ProductExitPartItemsModel;
use App\Models\ProductExitPartsModel\ProductExitPartsModel;

class Officialinvoices extends ControllerScheme
{
    const string singleName = 'فاکتور رسمی';
    const string pluralName = 'فاکتورهای رسمی';
    protected string $defaultModel = OfficialinvoicesModel::class;

    public function test($label)
    {
        preg_match('/(\d+(?:\.\d+)?)L\b/i', $label, $matches);
        return $matches[1] ?? null;
    }

    public function main(): void
    {
        $_ENV['APP_DEBUG'] = 1;
        $query = ProductExitPartsModel::query()->get();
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
            'js/Officialinvoices/Officialinvoices'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                'list'=>$query,
//                'exitPartItems'=>$query
            ])->display('Officialinvoices/Officialinvoices.tpl');
    }
}
