<?php

namespace App\Controllers\WarehouseInventory;

use App\Controllers\scheme\ControllerScheme;
use App\Models\brandsModel\brandsModel;
use App\Models\EntryWarehouseModel\EntryWarehouseModel;
use App\Models\ExitWarehouseModel\ExitWarehouseModel;
use App\Models\PackagingConversionModel\PackagingConversionModel;
use App\Models\ProductModel\ProductModel;
use App\Models\WarehousesModel\WarehousesModel;
use App\Models\ProductChildModel\ProductChildModel;
use InvalidArgumentException;

class WarehouseInventory extends ControllerScheme
{
    const string singleName = 'موجودی انبار';
    const string pluralName = 'موجودی های انبار';
    protected string|bool $defaultModel = false;
    private array $extraData = [];

    public function main()
    {
        $data = $this->extraData;

        $warehouseId = (int)($data['warehouse_id'] ?? 0);
        $productId = (int)($data['product_id'] ?? 0);
        $brandId = (int)($data['brand_id'] ?? 0);
        $inventoryStatus = $data['inventory_status'] ?? '';

        $reportData = $this->getInventoryReport(
            $warehouseId ?: null,
            $productId ?: null,
            $brandId ?: null,
            $inventoryStatus
        );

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
            'js/WarehouseInventory/WarehouseInventory',
        ], [
            'vendors/css/tables/datatable/datatables.min'
        ], [
            'warehouseData' => WarehousesModel::all(),
            'productData' => ProductModel::query()->orderBy('label')->get(),
            'brandData' => brandsModel::all(),
            'selectedWarehouseId' => $warehouseId,
            'selectedProductId' => $productId,
            'selectedBrandId' => $brandId,
            'selectedInventoryStatus' => $inventoryStatus,
            'reportData' => $reportData,
            'inventorySummaryData' => $this->getInventorySummary($reportData),
            'reportSummary' => [
                'total_products' => collect($reportData)->pluck('product_id')->unique()->count(),
                'available_items' => collect($reportData)->where('total_remaining', '>', 0)->count(),
                'unavailable_items' => collect($reportData)->where('total_remaining', '<=', 0)->count()
            ]
        ])->display('WarehouseInventory/WarehouseInventory.tpl');
    }

    public function inventoryInquiry(
        int        $productId,
        array|null $warehouseIds = null,
        int|null   $productChildId = null
    ): array
    {

        $getProducts = ProductModel::query()
            ->select([
                'id',
                'label',
                'measurement_unit_id',
                'serial_number'
            ])
            ->with([
                'measurementUnit:id,label',

                'productChildren' => function ($query) {
                    $query
                        ->withTrashed()
                        ->with('measurementUnit:id,label')
                        ->select([
                            'id',
                            'product_id',
                            'label',
                            'serial_number',
                            'unit_id',
                            'convert_ratio'
                        ]);
                }
            ])
            ->find($productId);

        if (!$getProducts) {
            return [];
        }

        $selectedChild = null;

        if ($productChildId !== null) {

            $selectedChild = $getProducts->productChildren
                ->firstWhere('id', $productChildId);

            if (!$selectedChild) {
                throw new \InvalidArgumentException(
                    'بسته‌بندی انتخاب‌شده متعلق به این محصول نیست.'
                );
            }
        }

        $inventoryBuckets = [];

        $inventoryBuckets[0] = [
            'product_child_id' => null,
            'label' => $getProducts->measurementUnit?->label,
            'convert_ratio' => 1,
            'total_entry' => 0,
            'total_reserved' => 0,
            'total_exit' => 0,
            'total_remaining' => 0,
        ];

        foreach ($getProducts->productChildren as $child) {

            $ratio = (float)$child->convert_ratio;

            if ($ratio <= 0) {
                throw new \RuntimeException(
                    "نسبت تبدیل بسته‌بندی شماره {$child->id} معتبر نیست."
                );
            }

            $inventoryBuckets[$child->id] = [
                'product_child_id' => $child->id,
                'label' => $child->label,
                'unit_id' => $child->unit_id,
                'convert_ratio' => $ratio,

                'total_entry' => 0,
                'total_reserved' => 0,
                'total_exit' => 0,
                'total_remaining' => 0,
            ];
        }

        $relations = [
            'package',
            'productChild' => function ($query) {
                $query->withTrashed()->select([
                    'id',
                    'product_id',
                    'label',
                    'unit_id',
                    'convert_ratio'
                ]);
            }
        ];

        $warehouseFilter = function ($query) use ($warehouseIds) {

            $query->when(
                !empty($warehouseIds),
                fn($query) => $query->whereHas(
                    'package.warehouse',
                    fn($query) => $query->whereIn('id', $warehouseIds)
                )
            );
        };

        $getEntry = EntryWarehouseModel::query()
            ->with($relations)
            ->where($warehouseFilter)
            ->where([
                'product_id' => $productId,
                'unit_id' => $getProducts->measurement_unit_id,
            ])
            ->get();

        $getReserve = ExitWarehouseModel::query()
            ->with($relations)
            ->where($warehouseFilter)
            ->where([
                'product_id' => $productId,
                'unit_id' => $getProducts->measurement_unit_id,
                'exit_status' => 0
            ])
            ->get();

        $getExit = ExitWarehouseModel::query()
            ->with($relations)
            ->where($warehouseFilter)
            ->where([
                'product_id' => $productId,
                'unit_id' => $getProducts->measurement_unit_id,
                'exit_status' => 1
            ])
            ->get();

        $getConversions = PackagingConversionModel::query()
            ->withTrashed()
            ->where('product_id', $productId)
            ->where('unit_id', $getProducts->measurement_unit_id)
            ->when(
                !empty($warehouseIds),
                fn($query) => $query->whereIn('warehouse_id', $warehouseIds)
            )
            ->get([
                'id',
                'entry_warehouse_id',
                'exit_warehouse_id'
            ]);

        $conversionEntries = $getConversions->keyBy('entry_warehouse_id');
        $conversionExits = $getConversions->keyBy('exit_warehouse_id');

        $calculateMovements = function ($items, string $type) use (&$inventoryBuckets) {
            foreach ($items as $item) {

                $childId = $item->product_child_id ?: 0;

                if (!isset($inventoryBuckets[$childId])) {

                    if (!$item->productChild) {
                        throw new \RuntimeException(
                            "بسته‌بندی رکورد شماره {$item->id} قابل بازیابی نیست."
                        );
                    }

                    $ratio = (float)$item->productChild->convert_ratio;

                    if ($ratio <= 0) {
                        throw new \RuntimeException(
                            "نسبت تبدیل بسته‌بندی رکورد شماره {$item->id} معتبر نیست."
                        );
                    }

                    $inventoryBuckets[$childId] = [
                        'product_child_id' => $item->product_child_id,
                        'label' => $item->productChild->label,
                        'unit_id' => $item->productChild->unit_id,
                        'convert_ratio' => $ratio,
                        'total_entry' => 0,
                        'total_reserved' => 0,
                        'total_exit' => 0,
                        'total_remaining' => 0,
                    ];
                }

                $amount = (float)$item->amount;

                if ($amount < 0) {
                    throw new \RuntimeException(
                        "مقدار رکورد شماره {$item->id} معتبر نیست."
                    );
                }

                $inventoryBuckets[$childId][$type] += $amount;
            }
        };

        $calculateMovements($getEntry, 'total_entry');
        $calculateMovements($getReserve, 'total_reserved');
        $calculateMovements($getExit, 'total_exit');

        // Initialize conversion amounts

        foreach ($inventoryBuckets as &$bucket) {
            $bucket['conversion_entry'] = 0;
            $bucket['conversion_exit'] = 0;
        }

        unset($bucket);

        // Calculate conversion entries

        foreach ($getEntry as $item) {
            if ($conversionEntries->has($item->id)) {
                $childId = $item->product_child_id ?: 0;
                $inventoryBuckets[$childId]['conversion_entry'] += (float)$item->amount;
            }
        }

        // Calculate conversion exits

        foreach ($getExit as $item) {
            if ($conversionExits->has($item->id)) {
                $childId = $item->product_child_id ?: 0;
                $inventoryBuckets[$childId]['conversion_exit'] += (float)$item->amount;
            }
        }

        foreach ($inventoryBuckets as &$bucket) {

            $bucket['real_entry'] = $bucket['total_entry'] - $bucket['conversion_entry'];
            $bucket['real_exit'] = $bucket['total_exit'] - $bucket['conversion_exit'];

            $bucket['physical_inventory'] = $bucket['total_entry'] - $bucket['total_exit'];
            $bucket['total_remaining'] = $bucket['physical_inventory'] - $bucket['total_reserved'];

            $bucket['base_total_entry'] = $bucket['total_entry'] * $bucket['convert_ratio'];
            $bucket['base_total_reserved'] = $bucket['total_reserved'] * $bucket['convert_ratio'];
            $bucket['base_total_exit'] = $bucket['total_exit'] * $bucket['convert_ratio'];
            $bucket['base_total_remaining'] = $bucket['total_remaining'] * $bucket['convert_ratio'];

            $bucket['base_real_entry'] = $bucket['real_entry'] * $bucket['convert_ratio'];
            $bucket['base_real_exit'] = $bucket['real_exit'] * $bucket['convert_ratio'];

            $bucket['base_conversion_entry'] = $bucket['conversion_entry'] * $bucket['convert_ratio'];
            $bucket['base_conversion_exit'] = $bucket['conversion_exit'] * $bucket['convert_ratio'];
        }

        unset($bucket);

        $selectedBucketId = $productChildId ?? 0;

        $selectedInventory = $inventoryBuckets[$selectedBucketId];

        $otherPackagingInventory = collect($inventoryBuckets)
            ->reject(
                fn($bucket, $key) => (int)$key === (int)$selectedBucketId
            )
            ->values()
            ->toArray();

        $summary = [
            'base_total_entry' => 0,
            'base_total_reserved' => 0,
            'base_total_exit' => 0,
            'base_total_remaining' => 0,

            'base_real_entry' => 0,
            'base_real_exit' => 0,
            'base_conversion_entry' => 0,
            'base_conversion_exit' => 0,
        ];

        foreach ($inventoryBuckets as $bucket) {
            foreach ($summary as $key => $value) {
                $summary[$key] += $bucket[$key];
            }
        }

        $entryPackages = $getEntry
            ->pluck('package')
            ->filter()
            ->unique('id')
            ->map(fn($package) => $package->only([
                'id',
                'title',
                'description',
                'entry_datetime',
            ]))
            ->values()
            ->toArray();

        $reservePackages = $getReserve
            ->pluck('package')
            ->filter()
            ->unique('id')
            ->map(fn($package) => $package->only([
                'id',
                'title',
                'created_at'
            ]))
            ->values()
            ->toArray();

        $exitPackages = $getExit
            ->pluck('package')
            ->filter()
            ->unique('id')
            ->map(fn($package) => $package->only([
                'id',
                'title',
                'created_at'
            ]))
            ->values()
            ->toArray();

        return [
            'productData' => $getProducts->toArray(),
            'selected_inventory' => $selectedInventory,
            'other_packaging_inventory' => $otherPackagingInventory,
            'entry_packages' => $entryPackages,
            'reserve_packages' => $reservePackages,
            'exit_packages' => $exitPackages,
            'summary' => $summary
        ];
    }

    public function checkProductAvailability(
        int        $productId,
        int|null   $productChildId,
        float      $requestAmount,
        array|null $warehouseIds = null
    ): array
    {
        if ($requestAmount <= 0) {
            throw new InvalidArgumentException('مقدار درخواست باید بیشتر از صفر باشد.');
        }

        $product = ProductModel::query()
            ->with([
                'measurementUnit:id,label',
                'productChildren' => function ($query) {
                    $query
                        ->withTrashed()
                        ->with('measurementUnit:id,label')
                        ->select([
                            'id',
                            'product_id',
                            'label',
                            'serial_number',
                            'unit_id',
                            'convert_ratio'
                        ]);
                }
            ])
            ->find($productId);

        if (!$product) {
            throw new InvalidArgumentException('محصول موردنظر یافت نشد.');
        }

        $selectedChild = null;

        if ($productChildId !== null) {
            $selectedChild = $product->productChildren
                ->firstWhere('id', $productChildId);

            if (!$selectedChild) {
                throw new InvalidArgumentException(
                    'بسته‌بندی انتخاب‌شده معتبر نیست.'
                );
            }
        }

        $convertRatio = (float)(
            $selectedChild?->convert_ratio ?? 1
        );

        if ($convertRatio <= 0) {
            throw new InvalidArgumentException(
                'نسبت تبدیل بسته‌بندی معتبر نیست.'
            );
        }

        // دریافت موجودی واحد انتخاب‌شده و سایر واحدها
        $inventory = $this->inventoryInquiry(
            $productId,
            $warehouseIds,
            $productChildId
        );

        $selectedInventory = $inventory['selected_inventory'];

        $selectedAvailable = (float)(
            $selectedInventory['total_remaining'] ?? 0
        );

        // مرحله اول: بررسی موجودی واحد انتخاب‌شده
        $selectedSufficient = $selectedAvailable >= $requestAmount;

        $requestedBaseAmount = $requestAmount * $convertRatio;

        $result = [
            'product' => [
                'id' => $product->id,
                'title' => $product->label,
                'base_unit' => $product->measurementUnit?->label,
            ],

            'requested' => [
                'product_child_id' => $productChildId,
                'label' => $selectedChild?->label
                    ?? $product->measurementUnit?->label,
                'amount' => $requestAmount,
                'convert_ratio' => $convertRatio,
                'base_amount' => $requestedBaseAmount,
            ],

            'selected_inventory' => [
                'available' => $selectedAvailable,
                'sufficient' => $selectedSufficient,
                'shortage' => max(0, $requestAmount - $selectedAvailable),
            ],

            'availability' => [
                'status' => null,
                'can_fulfill' => false,
                'checked_by' => null,
                'requested_base_amount' => $requestedBaseAmount,
                'available_base_amount' => null,
            ],

            'other_packaging_inventory' => [],
        ];

        if ($selectedSufficient) {
            $result['availability'] = [
                'status' => 'available',
                'can_fulfill' => true,
                'checked_by' => 'selected_unit',
                'requested_base_amount' => $requestedBaseAmount,
                'available_base_amount' =>
                    (float)($selectedInventory['base_total_remaining'] ?? 0),
            ];

            return $result;
        }

        $summary = $inventory['summary'];

        $totalBaseAvailable = (float)(
            $summary['base_total_remaining'] ?? 0
        );

        $canFulfill = $totalBaseAvailable >= $requestedBaseAmount;

        $result['availability'] = [
            'status' => $canFulfill ? 'alternative_available' : 'unavailable',
            'can_fulfill' => $canFulfill,
            'checked_by' => 'all_units',
            'requested_base_amount' => $requestedBaseAmount,
            'available_base_amount' => $totalBaseAvailable,
            'shortage_base_amount' => max(
                0,
                $requestedBaseAmount - $totalBaseAvailable
            ),
        ];

        $result['other_packaging_inventory'] = array_map(
            static fn($item) => [
                'product_child_id' => $item['product_child_id'],
                'label' => $item['label'],
                'available' => $item['total_remaining'],
                'base_available' => $item['base_total_remaining'],
            ],
            $inventory['other_packaging_inventory']
        );

        return $result;
    }

    public function getInventoryReport(
        int|null $warehouseId = null,
        int|null $productId = null,
        int|null $brandId = null,
        string   $inventoryStatus = ''
    ): array
    {
        $warehouses = WarehousesModel::query()
            ->when($warehouseId, fn($query) => $query->where('id', $warehouseId))
            ->get();

        $products = ProductModel::query()
            ->when($productId, fn($query) => $query->where('id', $productId))
            ->when($brandId, fn($query) => $query->where('brand_id', $brandId))
            ->orderBy('label')
            ->get();

        $output = [];

        foreach ($warehouses as $warehouse) {

            foreach ($products as $product) {

                $inventory = $this->inventoryInquiry(
                    $product->id,
                    [$warehouse->id]
                );

                if (!$inventory) {
                    continue;
                }

                $packagingInventory = [
                    $inventory['selected_inventory'],
                    ...$inventory['other_packaging_inventory']
                ];

                foreach ($packagingInventory as $item) {

                    if (!$item['total_entry'] && !$item['total_exit'] && !$item['total_reserved']) {
                        continue;
                    }

                    if ($inventoryStatus === 'available' && $item['total_remaining'] <= 0) {
                        continue;
                    }

                    if ($inventoryStatus === 'unavailable' && $item['total_remaining'] > 0) {
                        continue;
                    }

                    if ($inventoryStatus === 'reserved' && $item['total_reserved'] <= 0) {
                        continue;
                    }

                    if ($inventoryStatus === 'negative' && $item['total_remaining'] >= 0) {
                        continue;
                    }

                    $productChild = $item['product_child_id']
                        ? ProductChildModel::withTrashed()
                            ->with('measurementUnit:id,label')
                            ->find($item['product_child_id'])
                        : null;

                    $output[] = [
                        'warehouse_id' => $warehouse->id,
                        'warehouse_name' => $warehouse->ware_house_name,
                        'product_id' => $product->id,
                        'product_label' => $this->getProductTitle($product, $productChild),
                        'serial_number' => $this->getProductCode($product, $productChild),
                        'product_child_id' => $item['product_child_id'],
                        'packaging_label' => $this->getProductUnit($product, $productChild),
                        'convert_ratio' => $item['convert_ratio'],
                        'real_entry' => $item['real_entry'],
                        'conversion_entry' => $item['conversion_entry'],
                        'total_entry' => $item['total_entry'],
                        'real_exit' => $item['real_exit'],
                        'conversion_exit' => $item['conversion_exit'],
                        'total_exit' => $item['total_exit'],
                        'physical_inventory' => $item['physical_inventory'],
                        'total_reserved' => $item['total_reserved'],
                        'total_remaining' => $item['total_remaining'],
                        'base_real_entry' => $item['base_real_entry'],
                        'base_real_exit' => $item['base_real_exit'],
                        'base_conversion_entry' => $item['base_conversion_entry'],
                        'base_conversion_exit' => $item['base_conversion_exit'],
                        'base_total_remaining' => $item['base_total_remaining'],
                        'base_unit' => $inventory['selected_inventory']['label']
                    ];
                }
            }
        }

        return $output;
    }

    public function getReportForm(): void
    {
        csrf->csrfValidate();

        $this->extraData = $this->requestArray();

        $this->main();
    }

    private function getInventorySummary(array $reportData): array
    {
        $output = [];

        $fields = [
            'real_entry',
            'conversion_entry',
            'total_entry',
            'real_exit',
            'conversion_exit',
            'total_exit',
            'physical_inventory',
            'total_reserved',
            'total_remaining'
        ];

        foreach ($reportData as $item) {

            $key = "{$item['warehouse_id']}:{$item['product_id']}";

            if (!isset($output[$key])) {
                $output[$key] = [
                    'warehouse_id' => $item['warehouse_id'],
                    'warehouse_name' => $item['warehouse_name'],
                    'product_id' => $item['product_id'],
                    'product_label' => $item['product_label'],
                    'serial_number' => $item['serial_number'],
                    'base_unit' => $item['base_unit'],
                    'real_entry' => 0,
                    'conversion_entry' => 0,
                    'total_entry' => 0,
                    'real_exit' => 0,
                    'conversion_exit' => 0,
                    'total_exit' => 0,
                    'physical_inventory' => 0,
                    'total_reserved' => 0,
                    'total_remaining' => 0
                ];
            }

            foreach ($fields as $field) {
                $output[$key][$field] += $item[$field] * $item['convert_ratio'];
            }
        }

        return array_values($output);
    }

    //************** ajax endpoints **************//

    public function checkProductAvailabilityForm(): void
    {
        csrf->csrfValidate();
        $data = $this->requestArray();
        $output = $this->defaultOutput();

        $needle = [
            'product_id',
            'product_child_id',
            'request_amount'
        ];

        if (validator->validateRequestsData($needle)) {
            $output = $this->checkProductAvailability($data['product_id'], ($data['product_child_id'] ?: null), $data['request_amount']);
        }

        echo json_encode($output, JSON_UNESCAPED_UNICODE);
    }

    //************** ajax endpoints **************//

    private function getProductUnit(
        ProductModel       $product,
        ?ProductChildModel $productChild = null
    ): ?string
    {
        return $productChild
            ? $productChild->measurementUnit?->label
            : $product->measurementUnit?->label;
    }

    private function getProductTitle(
        ProductModel       $product,
        ?ProductChildModel $productChild = null
    ): ?string
    {
        return $productChild
            ? $productChild->label
            : $product->label;
    }

    private function getProductCode(
        ProductModel       $product,
        ?ProductChildModel $productChild = null
    ): ?string
    {
        return $productChild
            ? $productChild->serial_number
            : $product->serial_number;
    }
}