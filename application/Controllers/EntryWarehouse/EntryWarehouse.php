<?php

namespace App\Controllers\EntryWarehouse;

use App\Controllers\scheme\ControllerScheme;
use App\Controllers\Warehouses\Warehouses;
use App\Models\EntryWarehouseModel\EntryWarehouseModel;
use App\Models\EntryWarehousePackageModel\EntryWarehousePackageModel;
use App\Models\ProductModel\ProductModel;
use App\Models\WarehousesModel\WarehousesModel;
use Packages\DataVisibility\DataVisibility;
use Packages\Helpers\SaleProcessHelper;

class EntryWarehouse extends ControllerScheme
{
    const string singleName = 'ورود به انبار';
    const string pluralName = 'ورود به انبار';
    protected string $defaultModel = EntryWarehouseModel::class;

    public function main()
    {
//        $getData = EntryWarehousePackageModel::query()->orderBy('id')->get();
        $getData = EntryWarehousePackageModel::query();

        $getData = \dataVisibility()->apply($getData, 'entryWarehouse', 'user_id')->orderBy('id')->get();
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->setModel($getData);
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
            'js/EntryWarehouse/EntryWarehouse'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                //vars
            ])->display('EntryWarehouse/EntryWarehouse.tpl');
    }

    public function addIndex(): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            'js/EntryWarehouse/add-EntryWarehouse',
        ], ['/css/EntryWarehouse/add-EntryWarehouse'],
            [
                "warehouseData" => WarehousesModel::all()
            ]
        )->display('EntryWarehouse/add-EntryWarehouse.tpl');
    }

    public function editIndex($id): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        //name this model
        view->setModel();
        view->ui([
            //'js/EntryWarehouse/edit-EntryWarehouse'
        ], [], [
            //var
        ])->display('EntryWarehouse/edit-EntryWarehouse.tpl');
    }


    public function add(): void
    {
        csrf->csrfValidate();
        $data = $this->requestArray();

        $needle = [
            "warehouse_id",
            "entryDateTime",
            "wareHousePartDescription",
            "product_data",
        ];

        if (!validator->validateRequestsData($needle)) {
            $this->failedCallBack("main");
        }

        //add package
        $add = $this->addEntryPackage(
            $data["title"],
            $data["warehouse_id"],
            $data['wareHousePartDescription'],
            date("Y-m-d H:i:s", dateTimeHelper->convertDateToTimestamp($data['entryDateTime'])),
            ($data['driver_plaques'] ?? []),
            ($data['files'] ?? []),
        );

        //add product
        foreach ($data['product_data'] as $value) {
            if ($this->addEntryProduct(
                $add->id,
                $value["product_id"],
                numberNormalizer->removePriceSeparator($value["amount"]),
                ($value['product_child_id'] ?: null)
            )) {
                $this->failedCallBack("main");
            }
        }

        $this->successCallBack("/EntryWarehouse/main");
    }

    public function addEntryPackage(
        string     $title,
        int        $warehouseId,
        string     $description,
        string     $entryDateTime,
        array|null $driverPlaques = null,
        array|null $fileData = null
    ): \Illuminate\Database\Eloquent\Model|EntryWarehousePackageModel
    {
        $data = [
            "title" => trim($title),
            "warehouse_id" => $warehouseId,
            "description" => trim($description),
            "entry_datetime" => $entryDateTime,
            "driver_plaques" => json_encode($driverPlaques),
            "user_id" => userObject()->userId
        ];

        $add = EntryWarehousePackageModel::query()->create($data);

        $rawFiles = fileHelper->normalizeUploadedFiles("files");
        $files = [];

        foreach (($fileData ?? []) as $key => $file) {

            if (
                !isset($rawFiles[$key]) ||
                $rawFiles[$key]['error'] === UPLOAD_ERR_NO_FILE
            ) {
                continue;
            }

            $uploadedFile = fileHelper->uploadMultipleFiles(
                "EntryWarehouse",
                [$rawFiles[$key]],
                (string)$add->id
            );

            if (!empty($uploadedFile)) {
                $uploaded = reset($uploadedFile);

                $files[] = [
                    'name' => $file['name'] ?? '',
                    'description' => $file['description'] ?? '',
                    'file' => $uploaded['name'],
                ];
            }
        }

        $add->update([
            "documents" => json_encode($files, JSON_UNESCAPED_UNICODE)
        ]);

        return $add;
    }

    public function addEntryProduct(
        int      $entryPackageId,
        int      $productId,
        int      $amount,
        int|null $productChildId = null,
    ): \Illuminate\Database\Eloquent\Model|EntryWarehouseModel
    {
        $productData = ProductModel::query()
            ->with('productChildren')
            ->find($productId);

        if (!$productData) {
            throw new \InvalidArgumentException('محصول موردنظر پیدا نشد.');
        }

        $productChild = null;

        if ($productChildId) {

            $productChild = $productData->productChildren()
                ->where('id', $productChildId)
                ->first();

            if (!$productChild) {
                throw new \InvalidArgumentException(
                    'بسته‌بندی انتخاب‌شده متعلق به این محصول نیست.'
                );
            }
        }

        if ((float)$amount <= 0) {
            throw new \InvalidArgumentException(
                'مقدار ورود به انبار باید بزرگ‌تر از صفر باشد.'
            );
        }

        $detailData = [
            "entry_package_id" => $entryPackageId,
            "product_id" => $productData->id,
            "product_child_id" => $productChild?->id,
            "amount" => $amount,
            "unit_id" => $productData->measurement_unit_id,
            "user_id" => userObject()->userId,
        ];

        return EntryWarehouseModel::query()->create($detailData);

    }

    public function viewIndex($id): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->setModel(EntryWarehouseModel::query()->where('entry_package_id', $id)->get());
        view->ui([
            'js/EntryWarehouse/view-EntryWarehouse',
        ], [],
            [
                'packageData' => EntryWarehousePackageModel::query()->where('id', $id)->first(),
                'saleProcessHelper' => new SaleProcessHelper()
            ]
        )->display('EntryWarehouse/view-EntryWarehouse.tpl');
    }

    public function EntryWarehouseEdit($id): void
    {
        csrf->csrfValidate();

        $data = $this->requestArray();
        $output = $this->defaultOutput();

        $needle = ["amount"];

        if (validator->validateRequestsData($needle)) {

            $get = EntryWarehouseModel::query()->where('id', $id)->first();

            if ($get) {
                $amount = numberNormalizer->removePriceSeparator($data['amount']);

                if ($get->amount != $amount) {

                    $decode = json_decode($get->modify_log ?? "[]", true);

                    $decode[] = [
                        'userId' => userObject()->userId,
                        'datetime' => time(),
                        'description' => trim($data['description'] ?? ''),
                        'data' => $get->toArray()
                    ];

                    $get->update([
                        'amount' => $amount,
                        'modify_log' => json_encode($decode, JSON_UNESCAPED_UNICODE),
                        'updated_at' => date('Y-m-d H:i:s')
                    ]);

                    $output = [
                        'status' => 'success',
                        'message' => 'ویرایش با موفقیت انجام شد'
                    ];

                } else {
                    $output = [
                        'status' => 'warning',
                        'message' => 'ردیف بروز می باشد'
                    ];
                }

            } else {
                $output['message'] = 'ردیف یافت نشد';
            }
        }

        echo json_encode($output, JSON_UNESCAPED_UNICODE);
    }

    public function EntryWarehouseDelete($id): void
    {
        csrf->csrfValidate();

        $data = $this->requestArray();
        $output = $this->defaultOutput();

        $get = EntryWarehouseModel::query()->where('id', $id)->first();

        if ($get) {

            $decode = json_decode($get->modify_log ?? "[]", true);

            $decode[] = [
                'userId' => userObject()->userId,
                'datetime' => time(),
                'description' => trim($data['description'] ?? ''),
                'action' => 'delete',
                'data' => $get->toArray()
            ];

            if ($get->update([
                'modify_log' => json_encode($decode, JSON_UNESCAPED_UNICODE),
                'deleted_at' => date('Y-m-d H:i:s')
            ])) {

                $counter = entrywarehouseModel::query()
                    ->where('entry_package_id', $get->entry_package_id)
                    ->count();

                if ($counter == 0) {
                    EntryWarehousePackageModel::query()
                        ->where('id', $get->entry_package_id)
                        ->delete();

                    $output = [
                        'status' => 'main',
                        'redirect' => "/EntryWarehouse/viewIndex/{$id}",
                        'message' => 'حذف با موفقیت انجام شد'
                    ];
                } else {
                    $output = [
                        'status' => 'success',
                        'message' => 'حذف با موفقیت انجام شد'
                    ];
                }
            }

        } else {
            $output['message'] = 'ردیف یافت نشد';
        }

        echo json_encode($output, JSON_UNESCAPED_UNICODE);
    }

    public function FindAllProduct(): void
    {
        $data = entryWarehouseModel::query()->groupBy('product_id')->with(['productData'])->get();
        echo json_encode($data, JSON_UNESCAPED_UNICODE);
    }

    public function getPackageByProduct($id): void
    {
        $productData = EntryWarehouseModel::query()
            ->where('product_id', $id)
            ->pluck('entry_package_id');

        $packageData = EntryWarehousePackageModel::query()
            ->whereIn('id', $productData)
            ->with(['warehouseData', 'userData'])
            ->get();
        echo json_encode($packageData, JSON_UNESCAPED_UNICODE);
    }
}