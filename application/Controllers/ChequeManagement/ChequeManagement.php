<?php

namespace App\Controllers\ChequeManagement;

use App\Controllers\scheme\ControllerScheme;
use App\Models\ChequeManagementModel\ChequeManagementModel;

class ChequeManagement extends ControllerScheme
{
    const string singleName = 'مدیریت چک';
    const string pluralName = 'مدیریت چک ها';
    protected string $defaultModel = ChequeManagementModel::class;

    public function main(): void
    {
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
            //'js/ChequeManagement/ChequeManagement'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                'list' => ChequeManagementModel::query()->get()
            ])->display('ChequeManagement/ChequeManagement.tpl');
    }


    public function viewIndex($id): void
    {
        $_ENV['APP_DEBUG'] = 1;
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->setModel($this->defaultModel::query()->find($id));
        view->ui([], [
            'css/ChequeManagement/view-ChequeManagement'
        ])->display('ChequeManagement/view-ChequeManagement.tpl');
    }
}
