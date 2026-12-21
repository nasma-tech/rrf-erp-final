<?php

namespace App\Controllers\ExitWarehouse;

use App\Controllers\scheme\ControllerScheme;
use App\Models\ExitWarehouseModel\ExitWarehouseModel;
use App\Models\ExitWarehousePackageModel\ExitWarehousePackageModel;
use App\Models\ProductModel\ProductModel;

class ExitWarehouse extends ControllerScheme
{
    const string singleName = 'خروج از انبار';
    const string pluralName = 'خروج از انبار';

    protected string $defaultModel = ExitWarehouseModel::class;

    public function main(): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);

        $list = ExitWarehousePackageModel::query()
            ->with('warehouse')
            ->withCount([
                'exitWarehouseItems',
                'exitWarehouseItems as completed_items_count' => function ($query) {
                    $query->where('exit_status', true);
                }
            ])
            ->orderByDesc('id')
            ->get();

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
            ['vendors/css/tables/datatable/datatables.min'], [
                'list' => $list
            ])->display('ExitWarehouse/ExitWarehouse.tpl');
    }

    public function viewIndex($id): void
    {
        $packageData = ExitWarehousePackageModel::query()
            ->with([
                'warehouse',
                'exitWarehouseItems' => function ($query) {
                    $query->with([
                        'product',
                        'measurementUnit',
                        'productChild.measurementUnit'
                    ])->orderBy('id');
                }
            ])
            ->findOrFail($id);

        $totalItems = $packageData->exitWarehouseItems->count();
        $completedItems = $packageData->exitWarehouseItems->where('exit_status', 1)->count();

        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);

        view->ui([], [], [
            'packageData' => $packageData,
            'totalItems' => $totalItems,
            'completedItems' => $completedItems,
            'pendingItems' => $totalItems - $completedItems
        ])->display('ExitWarehouse/view-ExitWarehouse.tpl');
    }

    public function addExitPackage(
        int      $warehouseId,
        string   $title,
        int|null $partId = null
    ): \Illuminate\Database\Eloquent\Model|ExitWarehousePackageModel
    {
        return ExitWarehousePackageModel::query()->create([
            'warehouse_id' => $warehouseId,
            'product_part_id' => $partId,
            'title' => $title,
            'user_id' => userObject()->userId
        ]);
    }

    public function addExitProduct(
        int              $exitPackageId,
        int              $productId,
        int|float|string $amount,
        int|null         $productChildId = null,
        string|null      $exitDatetime = null,
        bool             $exitStatus = false
    ): \Illuminate\Database\Eloquent\Model|false|ExitWarehouseModel
    {
        $product = ProductModel::query()
            ->with('productChildren')
            ->find($productId);

        if (!$product) {
            return false;
        }

        $productChild = null;

        if (!empty($productChildId)) {
            $productChild = $product->productChildren()
                ->where('id', $productChildId)
                ->first();

            if (!$productChild) {
                throw new \InvalidArgumentException(
                    'بسته‌بندی انتخاب‌شده متعلق به این محصول نیست.'
                );
            }
        }

        $amount = numberNormalizer->removePriceSeparator($amount);

        if (!is_numeric($amount) || (float)$amount <= 0) {
            throw new \InvalidArgumentException(
                'مقدار خروج از انبار باید بزرگ‌تر از صفر باشد.'
            );
        }

        return ExitWarehouseModel::query()->create([
            'exit_package_id' => $exitPackageId,
            'product_id' => $product->id,
            'product_child_id' => $productChild?->id,
            'amount' => $amount,
            'unit_id' => $product->measurement_unit_id,
            'exit_datetime' => $exitDatetime ?: date('Y-m-d H:i:s'),
            'exit_status' => $exitStatus,
            'user_id' => userObject()->userId,
        ]);
    }
}
