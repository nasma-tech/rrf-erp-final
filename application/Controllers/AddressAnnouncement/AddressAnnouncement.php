<?php

namespace App\Controllers\AddressAnnouncement;

use App\Controllers\scheme\ControllerScheme;
use App\Models\AddressAnnouncementModel\AddressAnnouncementModel;
use App\Models\ProductExitPartsModel\ProductExitPartsModel;

class AddressAnnouncement extends ControllerScheme
{
    const string singleName = 'اعلام آدرس';
    const string pluralName = 'اعلام آدرس ها';
    protected string $defaultModel = AddressAnnouncementModel::class;

    public function main(): void
    {
        $_ENV['APP_DEBUG'] = 1;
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
            //'js/AddressAnnouncement/AddressAnnouncement'
        ],
            [
                'vendors/css/tables/datatable/datatables.min',
                'css/AddressAnnouncement/AddressAnnouncement'
            ],
            [
                'unannouncedAddress' => ProductExitPartsModel::query()
                    ->whereDoesntHave('addressAnnouncement')
                    ->get(),
                'addressAnnounced' => AddressAnnouncementModel::query()->get(),
            ])->display('AddressAnnouncement/AddressAnnouncement.tpl');
    }

    public function addIndex(): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            //'js/AddressAnnouncement/add-AddressAnnouncement'
        ], [],
            [//vars
            ]
        )->display('AddressAnnouncement/add-AddressAnnouncement.tpl');
    }

    public function editIndex($id): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        //name this model
        view->setModel();
        view->ui([
            //'js/AddressAnnouncement/edit-AddressAnnouncement'
        ], [], [
            //var
        ])->display('AddressAnnouncement/edit-AddressAnnouncement.tpl');
    }
}
