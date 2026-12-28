<?php

namespace App\Controllers\Warehouses;

use App\Controllers\scheme\ControllerScheme;
use App\Models\brandsModel\brandsModel;
use App\Models\CityModel\CityModel;
use App\Models\CountryModel\CountryModel;
use App\Models\personTypeModel\personTypeModel;
use App\Models\StateModel\StateModel;
use App\Models\UserModel\UserModel;
use App\Models\WarehousesModel\WarehousesModel;
use App\Models\warehouseTypeModel\warehouseTypeModel;
use App\Models\WarehouseUsageTypeModel\WarehouseUsageTypeModel;

class Warehouses extends ControllerScheme
{
    const string singleName = 'انبار';
    const string pluralName = 'انبارها';
    protected string $defaultModel = WarehousesModel::class;

    public function main()
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->setModel($this->defaultModel::all());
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
            //'js/Warehouses/Warehouses'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
        )->display('Warehouses/Warehouses.tpl');
    }

    public function addIndex()
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            '/vendors/js/charts/valadart/go',
            '/vendors/js/charts/valadart/data',
            '/vendors/js/charts/valadart/lookup',
            '/vendors/js/charts/valadart/model-helpers',
            '/vendors/js/charts/valadart/editing',
            '/vendors/js/charts/valadart/context-menu',
            '/vendors/js/charts/valadart/node-template',
            '/vendors/js/charts/valadart/dragging-tool',
            '/vendors/js/charts/valadart/diagram-init',
            '/vendors/js/charts/valadart/app',
            '/js/salesTeam/add-salesTeam',
            '/js/Warehouses/add-Warehouses',
            '/js/Warehouses/warehouseDefinision',
            '/js/Warehouses/warehouseOwnership',
            '/js/Warehouses/warehousePhysicalAddress',
            '/js/Warehouses/warehouseTeam',
        ], ['vendors/css/charts/valadart/style'
        ],
            [
                'brands' => brandsModel::query()->get(),
                'warehouseType' => warehouseTypeModel::query()->get(),
                'countries' => countryModel::query()->get(),
                'personTypes' => personTypeModel::query()->get(),
                'warehouseUsageTypes' => WarehouseUsageTypeModel::all()
            ]
        )->display('Warehouses/add-Warehouses.tpl');
    }

    public function editIndex($id)
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        //name this model
        view->setModel(WarehousesModel::query()->find($id));
        view->ui([
            '/vendors/js/charts/valadart/go',
            '/vendors/js/charts/valadart/data',
            '/vendors/js/charts/valadart/lookup',
            '/vendors/js/charts/valadart/model-helpers',
            '/vendors/js/charts/valadart/editing',
            '/vendors/js/charts/valadart/context-menu',
            '/vendors/js/charts/valadart/node-template',
            '/vendors/js/charts/valadart/dragging-tool',
            '/vendors/js/charts/valadart/diagram-init',
            '/vendors/js/charts/valadart/app',
            '/js/salesTeam/add-salesTeam',
            '/js/Warehouses/add-Warehouses',
            '/js/Warehouses/warehouseDefinision',
            '/js/Warehouses/warehouseOwnership',
            '/js/Warehouses/warehousePhysicalAddress',
            '/js/Warehouses/warehouseTeam',
        ], [], [
            'brands' => brandsModel::query()->get(),
            'warehouseType' => warehouseTypeModel::query()->get(),
            'countries' => countryModel::query()->get(),
            'states' => stateModel::query()->get(),
            'cities' => cityModel::query()->get(),
            'personTypes' => personTypeModel::query()->get(),
            'warehouseUsageTypes' => WarehouseUsageTypeModel::all()
        ])->display('Warehouses/edit-Warehouses.tpl');
    }

    public function getWarehouseKeepers()
    {
        $parentIds = $this->requestArray()['parentIds'] ?? [];

        $validUsers = userModel::query()
            ->whereNotIn('id', $parentIds)
            ->where('permission', '12')
            ->get(['id', 'name']);

        echo json_encode([
            "status" => "success",
            "users" => $validUsers
        ]);

        return;
    }

    public function addTeam()
    {
        $data = $this->requestArray();
        var_print($data);
        die();
    }

    public function add()
    {
        csrf->csrfValidate();
        $data = $this->requestArray();
        $files = $_FILES;

        $needle = [
            'ware_house_name',
            'warehouse_brand_ids',
            'warehouse_type_id',
//            'warehouse_usage_id',
            'country_id',
            'state_id',
            'city_id',
            'post_code',
            'owners_data',
            'warehouse_phone_number',
            'warehouse_full_address',
            'person_type',
            'jsonOutput'
        ];

        if (validator->validateRequestsData($needle)) {
            $data['team_data'] = json_encode(json_decode($data['jsonOutput'], true)['nodeDataArray'], JSON_UNESCAPED_UNICODE);
            $data['nodes_data'] = $data['jsonOutput'];
            $data['warehouse_brand_ids'] = json_encode($data['warehouse_brand_ids'], JSON_UNESCAPED_UNICODE | JSON_NUMERIC_CHECK);
            unset($data['jsonOutput']);

            $data['user_id'] = userObject()->userId;
            $data['owners_data'] = json_encode(reset($data['owners_data']), JSON_UNESCAPED_UNICODE);

            $add = WarehousesModel::query()->create($data);

            if ($files && isset($files['owner_document'])) {
                $add->update([
                    'owners_data' => json_encode(
                        array_merge(
                            json_decode($add->owners_data, true),
                            ["owner_document" => fileHelper->fileUpload('warehouses', 'owner_document', $add->id)]
                        )
                        , JSON_UNESCAPED_UNICODE)
                ]);
            }

            $this->successCallBack('/Warehouses/main');
        }
        $this->failedCallBack('/Warehouses/main', 'نقص اطلاعات ورودی');
    }

    public function edit($id)
    {
        csrf->csrfValidate();

        $data = $this->requestArray();
        $files = $_FILES;

        // فیلدهای اصلی موردنیاز
        // owners_data عمداً در این لیست نیست؛ اطلاعات مالک اختیاری است.
        $needle = [
            'ware_house_name',
            'warehouse_brand_ids',
            'warehouse_type_id',
            'country_id',
            'state_id',
            'city_id',
            'post_code',
            'warehouse_phone_number',
            'warehouse_full_address',
            'person_type',
            'jsonOutput'
        ];

        if (!validator->validateRequestsData($needle)) {
            $this->failedCallBack('/Warehouses/main', 'نقص اطلاعات ورودی');
            return;
        }

        // بررسی نوع مالک
        $personType = (int)($data['person_type'] ?? 0);

        if (!in_array($personType, [1, 2], true)) {
            $this->failedCallBack('/Warehouses/main', 'نوع مالک نامعتبر است');
            return;
        }

        // دریافت انبار موردنظر
        $warehouse = WarehousesModel::query()->find($id);

        if (!$warehouse) {
            $this->failedCallBack('/Warehouses/main', 'انبار موردنظر یافت نشد');
            return;
        }

        // بررسی ساختار اطلاعات نمودار
        $jsonOutput = json_decode($data['jsonOutput'] ?? '', true);

        if (
            !is_array($jsonOutput) ||
            !isset($jsonOutput['nodeDataArray']) ||
            !is_array($jsonOutput['nodeDataArray'])
        ) {
            $this->failedCallBack('/Warehouses/main', 'اطلاعات ساختار انبار نامعتبر است');
            return;
        }

        // دریافت اطلاعات مالک بر اساس نوع شخص انتخاب‌شده
        $ownersData = $data['owners_data'][$personType] ?? [];

        if (!is_array($ownersData)) {
            $ownersData = [];
        }

        // بازیابی اطلاعات قبلی مالک برای حفظ سند مالکیت
        $oldOwnersData = json_decode($warehouse->owners_data ?? '{}', true);

        if (!is_array($oldOwnersData)) {
            $oldOwnersData = [];
        }

        // حفظ سند قبلی در صورت عدم آپلود فایل جدید
        if (!empty($oldOwnersData['owner_document'])) {
            $ownersData['owner_document'] = $oldOwnersData['owner_document'];
        }

        // بررسی و آپلود سند جدید مالکیت
        if (
            isset($files['owner_document']) &&
            is_array($files['owner_document']) &&
            ($files['owner_document']['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_NO_FILE
        ) {
            if ($files['owner_document']['error'] !== UPLOAD_ERR_OK) {
                $this->failedCallBack('/Warehouses/main', 'خطا در آپلود سند مالکیت');
                return;
            }

            $uploadedDocument = fileHelper->fileUpload(
                'warehouses',
                'owner_document',
                $warehouse->id
            );

            if (empty($uploadedDocument)) {
                $this->failedCallBack('/Warehouses/main', 'آپلود سند مالکیت ناموفق بود');
                return;
            }

            $ownersData['owner_document'] = $uploadedDocument;
        }

        // تبدیل اطلاعات مالک به JSON
        // تبدیل به object باعث می‌شود در حالت خالی {} ذخیره شود، نه []
        $encodedOwnersData = json_encode(
            (object)$ownersData,
            JSON_UNESCAPED_UNICODE
        );

        if ($encodedOwnersData === false) {
            $this->failedCallBack('/Warehouses/main', 'خطا در پردازش اطلاعات مالک');
            return;
        }

        // تبدیل شناسه برندها به JSON
        $brandIds = $data['warehouse_brand_ids'] ?? [];

        if (!is_array($brandIds)) {
            $brandIds = ($brandIds !== '') ? [$brandIds] : [];
        }

        // آماده‌سازی اطلاعات برای ویرایش
        $data['team_data'] = json_encode(
            $jsonOutput['nodeDataArray'],
            JSON_UNESCAPED_UNICODE
        );

        $data['nodes_data'] = $data['jsonOutput'];

        $data['warehouse_brand_ids'] = json_encode(
            $brandIds,
            JSON_UNESCAPED_UNICODE | JSON_NUMERIC_CHECK
        );

        $data['owners_data'] = $encodedOwnersData;

        // حذف داده‌هایی که ستون مستقیم در جدول ندارند
        unset($data['jsonOutput']);

        // user_id کاربر ایجادکننده رکورد حفظ می‌شود
        unset($data['user_id']);

        // به‌روزرسانی رکورد موجود
        if (!$warehouse->update($data)) {
            $this->failedCallBack('/Warehouses/main', 'ویرایش اطلاعات انبار ناموفق بود');
            return;
        }

        $this->successCallBack('/Warehouses/main');
    }

    public function getUserWarehouses($userId): array
    {
        $warehouses = WarehousesModel::query()
            ->get(['id', 'team_data']);

        $warehouseIds = [];

        $containsUser = function ($data) use (&$containsUser, $userId): bool {

            if (is_string($data)) {
                $decoded = json_decode($data, true);

                if (json_last_error() === JSON_ERROR_NONE && is_array($decoded)) {
                    $data = $decoded;
                } else {
                    return $data === (string)$userId;
                }
            }

            if (is_object($data)) {
                $data = (array)$data;
            }

            if (is_array($data)) {
                foreach ($data as $key => $value) {

                    if ((string)$key === (string)$userId) {
                        return true;
                    }

                    if ($containsUser($value)) {
                        return true;
                    }
                }

                return false;
            }
            return is_scalar($data) && (string)$data === (string)$userId;
        };
        foreach ($warehouses as $warehouse) {

            if ($containsUser($warehouse->team_data)) {
                $warehouseIds[] = $warehouse->id;
            }
        }
        return $warehouseIds;
    }

    public function getBrandsByWarehousePerPersonId($userId)
    {
        $warehousesIds = array_values($this->getUserWarehouses($userId));
        $brandsIds = WarehousesModel::query()
            ->whereIn('id', $warehousesIds)
            ->pluck('warehouse_brand_ids')
            ->toArray();
        return $brandsIds;
    }
}
