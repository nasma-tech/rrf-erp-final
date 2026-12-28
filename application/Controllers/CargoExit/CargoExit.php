<?php

namespace App\Controllers\CargoExit;

use App\Controllers\salesTeam\salesTeam;
use App\Controllers\scheme\ControllerScheme;
use App\Controllers\Warehouses\Warehouses;
use App\Models\AddressAnnouncementModel\AddressAnnouncementModel;
use App\Models\CargoExitCarInfoModel\CargoExitCarInfoModel;
use App\Models\CargoExitModel\CargoExitModel;

class CargoExit extends ControllerScheme
{
    const string singleName = 'خروج بار';
    const string pluralName = 'خروج بارها';
    protected string $defaultModel = CargoExitModel::class;

    public function main(): void
    {
        $warehouse = new Warehouses();
        $getUserWarehouses = $warehouse->getUserWarehouses(userObject()->userId);
        $waitingExitList = AddressAnnouncementModel::query();
        $waitingExitList = dataVisibility()->apply(
            $waitingExitList,
            'AddressAnnouncement',
            'user_id'
        );

        if (userObject()->roleId != 0) {
            $waitingExitList->whereHas('productPartExit.productParts', function ($query) use ($getUserWarehouses) {
                $query->whereIn('warehouse_id', $getUserWarehouses);
            });
            $waitingExitList->with([
                'productPartExit.productParts' => function ($query) use ($getUserWarehouses) {
                    $query->whereIn('warehouse_id', $getUserWarehouses);
                }
            ]);
        } else {
            $waitingExitList->with('productPartExit.productParts');
        }
        $waitingExitList = $waitingExitList
            ->whereDoesntHave('cargoExit')
            ->get();

        $team = new salesTeam();
        $visibleDataWareHouse = array_keys($team->getUserSaleTeams(userObject()->userId));

        $exitedList = CargoExitModel::query();
        $exitedList = dataVisibility()->apply(
            $exitedList,
            'CargoExit',
            'user_id'
        );
        if (userObject()->roleId != 0) {
            $exitedList->whereHas(
                'addressAnnouncement.productPartExit.productParts',
                function ($query) use ($getUserWarehouses) {
                    $query->whereIn('warehouse_id', $getUserWarehouses);
                }
            );
            $exitedList->with([
                'addressAnnouncement.productPartExit.productParts' => function ($query) use ($getUserWarehouses) {
                    $query->whereIn('warehouse_id', $getUserWarehouses);
                }
            ]);
        } else {
            $exitedList->with('addressAnnouncement.productPartExit.productParts');
        }

        $exitedList = $exitedList->get();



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
                'css/CargoExit/CargoExit'
            ],
            [
                'waitingExitList' => $waitingExitList,
                'exitedList' => $exitedList,
                'visibleDataWareHouse' => $visibleDataWareHouse,
            ])->display('CargoExit/CargoExit.tpl');
    }

    public function addIndex(): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            //'js/CargoExit/add-CargoExit'
        ], [],
            [
                //vars
            ]
        )->display('CargoExit/add-CargoExit.tpl');
    }

    public function editIndex($id): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        //name this model
        view->setModel(AddressAnnouncementModel::query()->find($id));
        view->ui([
            'js/CargoExit/edit-CargoExit'
        ], [
            'css/ProformaInvoice/process/stepSix'
        ], [
            //var
        ])->display('CargoExit/edit-CargoExit.tpl');
    }

    public function viewIndex($id): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        //name this model
        view->setModel(CargoExitModel::query()->find($id));
        view->ui([
            'js/CargoExit/edit-CargoExit'
        ], [
            'css/ProformaInvoice/process/stepSix'
        ], [
            //var
        ])->display('CargoExit/view-CargoExit.tpl');
    }

    public function add(): void
    {
        csrf->csrfValidate();
        $data = $this->requestArray();
        $this->checkRequired([
            'driverInfo' => 'اطلاعات رانندگان وارد نشده است',
        ], $data);
        $addCargoExit = CargoExitModel::query()->create([
            'address_announcement_id' => $data['address_announcement_id'],
            'user_id' => userObject()->userId
        ]);
        if ($addCargoExit) {
            if (isset($data['driverInfo'])) {
                foreach ($data['driverInfo'] as $item) {
                    $makeData = [
                        'cargo_exit_id' => $addCargoExit->id,
                        'driver_full_name' => $item['driver_full_name'],
                        'driver_phone' =>  persianTextNormalizer->persianNumberToEnglish($item['driver_phone']),
                        'driver_national_id' =>  persianTextNormalizer->persianNumberToEnglish($item['driver_national_id']),
                        'two_left_digit_plate' =>  persianTextNormalizer->persianNumberToEnglish($item['plate']['two_left_digit_plate']) ?? '',
                        'license_plate_letter' => $item['plate']['license_plate_letter'] ?? '',
                        'three_digit_plate' =>  persianTextNormalizer->persianNumberToEnglish($item['plate']['three_digit_plate']) ?? '',
                        'two_right_digit_plate' => persianTextNormalizer->persianNumberToEnglish($item['plate']['two_right_digit_plate']) ?? '',
                    ];
                    $addCargoExitInfo = CargoExitCarInfoModel::query()->create($makeData);
                    if ($addCargoExitInfo && !empty($_FILES)) {
                        $files = fileHelper->normalizeFilesArray('driverInfo', 'cargo_file');
                        foreach ($files as $file) {
                            $fileUpload = fileHelper->fileUploadByArray('cargoExit', $file, 'cargo_file', $addCargoExit->id);
                            $addCargoExitInfo->update([
                                'cargo_file' => $fileUpload
                            ]);
                        }
                    }
                }
            }
            $this->successCallBack("/CargoExit/main", 'خروج بار با موفقیت ثبت شد');
        } else {
            $this->failedCallBack("/CargoExit/editIndex/{$data['address_announcement_id']}", 'خروج بار با خطا مواجه شد');
        }
    }

    public function removeCargoExitInfo(): void
    {
        $cargoExitCarInfoId = $this->requestArray('cargoExitCarInfoId');
        $delete = CargoExitCarInfoModel::query()->find($cargoExitCarInfoId)->delete();
        if ($delete) {
            echo 'deleteSuccess';
        } else {
            echo 'deleteError';
        }
    }
}
