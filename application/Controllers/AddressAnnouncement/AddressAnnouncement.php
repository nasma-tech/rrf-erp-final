<?php

namespace App\Controllers\AddressAnnouncement;

use App\Controllers\scheme\ControllerScheme;
use App\Models\AddressAnnouncementModel\AddressAnnouncementModel;
use App\Models\ProductExitPartsModel\ProductExitPartsModel;
use Packages\Cartable\Cartable;

class AddressAnnouncement extends ControllerScheme
{
    const string singleName = 'اعلام آدرس';
    const string pluralName = 'اعلام آدرس ها';
    protected string $defaultModel = AddressAnnouncementModel::class;

    public function main(): void
    {
        $unannouncedAddress = ProductExitPartsModel::query();
        $unannouncedAddress = dataVisibility()->apply($unannouncedAddress, 'ProductExitParts', 'user_id');
        $unannouncedAddress = $unannouncedAddress->whereDoesntHave('addressAnnouncement')->orderByDesc('id')->get();
        $addressAnnounced = AddressAnnouncementModel::query();
        $addressAnnounced = dataVisibility()->apply($addressAnnounced, 'AddressAnnouncement', 'user_id');
        $addressAnnounced = $addressAnnounced->orderByDesc('id')->get();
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
                'unannouncedAddress' => $unannouncedAddress,
                'addressAnnounced' => $addressAnnounced,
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
        view->setModel(ProductExitPartsModel::query()->find($id));
        view->ui([
            //'js/AddressAnnouncement/edit-AddressAnnouncement'
        ], [], [
            //var
        ])->display('AddressAnnouncement/edit-AddressAnnouncement.tpl');
    }

    public function viewIndex($id): void
    {
        $cartable = new Cartable(new AddressAnnouncementModel(), $id);
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->setModel($this->defaultModel::query()->find($id));
        view->ui([
            //'js/AddressAnnouncement/edit-AddressAnnouncement'
        ], [], [
            'cartable' => $cartable
        ])->display('AddressAnnouncement/view-AddressAnnouncement.tpl');
    }

    public function add(): void
    {
        csrf->csrfValidate();
        $data = $this->requestArray();
        try {
            $data = $this->requestArray();
            $this->checkRequired([
                'country_id' => 'کشور انتخاب نشده است',
                'state_id' => 'استان انتخاب نشده است',
                'city_id' => 'شهر انتخاب نشده است',
                'address' => 'آدرس وارد نشده است',
            ], $data);
            $makeData = [
                'product_exit_part_id' => $data['product_exit_part_id'],
                'country_id' => $data['country_id'],
                'state_id' => $data['state_id'],
                'city_id' => $data['city_id'],
                'address' => $data['address'],
                'user_id' => userObject()->userId,
            ];
            $add = AddressAnnouncementModel::query()->create($makeData);
            if ($_FILES['address_file']['size'] > 0) {
                $add->update([
                    'address_file' => fileHelper->fileUpload('AddressAnnouncement', 'address_file', $add->id)
                ]);
            }
            //find wareHouse
            $decode = json_decode($add->productPartExit->productParts->warehouse->team_data, true, 512, JSON_THROW_ON_ERROR);
            $wareHouseUserId = array_first($decode)['userId'];
            $cartable = new Cartable(new AddressAnnouncementModel(), $add->id);
            $cartable->attachSchemaToCartable(3, [
                8 => $wareHouseUserId
            ]);
            $cartable->submitCartable();
            $this->successCallBack("/ProformaInvoice/process/{$data['proforma_invoice_id']}", 'اعلام آدرس با موفقیت انجام شد');
        } catch (\Exception $exception) {
            $this->failedCallBack("/ProformaInvoice/process/{$data['proforma_invoice_id']}", 'اعلام آدرس با خطا مواجه شد');
        }
    }

    public function addressDelete($id): void
    {
        csrf->csrfValidate();
        $proforma_invoice_id = $this->requestArray()['proforma_invoice_id'];
        try {
            AddressAnnouncementModel::query()->getConnection()->transaction(function () use ($id, $proforma_invoice_id) {
                $find = AddressAnnouncementModel::query()->find($id);
                if (!$find->cargoExit) {
                    $find->delete();
                    $this->successCallBack("/ProformaInvoice/process/{$proforma_invoice_id}", 'ثبت اعلام آدرس با موفقیت انجام شد');
                } else {
                    $this->failedCallBack("/ProformaInvoice/process/{$proforma_invoice_id}", 'به دلیل ثبت خروج بار امکان حذف وجود ندارد');
                }
            });
        } catch (\Exception $exception) {
            $this->failedCallBack("/ProformaInvoice/process/{$proforma_invoice_id}");
        }
    }
}
