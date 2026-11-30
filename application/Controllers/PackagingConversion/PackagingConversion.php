<?php

namespace App\Controllers\PackagingConversion;

use App\Controllers\EntryWarehouse\EntryWarehouse;
use App\Controllers\ExitWarehouse\ExitWarehouse;
use App\Controllers\scheme\ControllerScheme;
use App\Controllers\WarehouseInventory\WarehouseInventory;
use App\Models\PackagingConversionModel\PackagingConversionModel;
use App\Models\ProductModel\ProductModel;
use App\Models\ProformaInvoiceModel\ProformaInvoiceModel;
use App\Models\WarehousesModel\WarehousesModel;
use InvalidArgumentException;
use RuntimeException;

class PackagingConversion extends ControllerScheme
{
    const string singleName = 'تبدیل بسته‌بندی';
    const string pluralName = 'تبدیل‌های بسته‌بندی';
    protected string $defaultModel = PackagingConversionModel::class;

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
            //'js/PackagingConversion/PackagingConversion'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                //vars
            ])->display('PackagingConversion/PackagingConversion.tpl');
    }

    public function addIndex(?int $proformaInvoiceId = null): void
    {
        if ($proformaInvoiceId !== null) {
            ProformaInvoiceModel::query()
                ->findOrFail($proformaInvoiceId);
        }

        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);

        view->ui([
            'js/PackagingConversion/add-PackagingConversion'
        ], [], [
            'warehouseData' => WarehousesModel::query()->get(),
            'proformaInvoiceId' => $proformaInvoiceId
        ])->display('PackagingConversion/add-PackagingConversion.tpl');
    }

    public function editIndex($id)
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        //name this model
        view->setModel();
        view->ui([
            //'js/PackagingConversion/edit-PackagingConversion'
        ], [], [
            //var
        ])->display('PackagingConversion/edit-PackagingConversion.tpl');
    }

    public function inventoryInquiryForm(): void
    {
        csrf->csrfValidate();

        $data = $this->requestArray();
        $output = $this->defaultOutput();

        $needle = [
            'warehouse_id',
            'product_id',
            'product_child_id'
        ];

        header('Content-Type: application/json; charset=utf-8');

        try {

            if (!validator->validateRequestsData($needle)) {
                throw new InvalidArgumentException(
                    'اطلاعات استعلام کامل نیست.'
                );
            }

            $warehouseId = (int)$data['warehouse_id'];
            $productId = (int)$data['product_id'];

            $productChildId = $this->normalizeChildId(
                $data['product_child_id']
            );

            if (!WarehousesModel::query()->find($warehouseId)) {
                throw new InvalidArgumentException(
                    'انبار موردنظر یافت نشد.'
                );
            }

            $inventory = (new WarehouseInventory())->inventoryInquiry(
                $productId,
                [$warehouseId],
                $productChildId
            );

            if (empty($inventory['selected_inventory'])) {
                throw new InvalidArgumentException(
                    'اطلاعات موجودی محصول یافت نشد.'
                );
            }

            $selected = $inventory['selected_inventory'];

            $output = [
                'status' => 'success',
                'message' => 'استعلام موجودی با موفقیت انجام شد.',
                'data' => [
                    'total_entry' => $selected['total_entry'],
                    'total_exit' => $selected['total_exit'],
                    'total_reserved' => $selected['total_reserved'],

                    'physical_inventory' =>
                        $selected['total_entry'] - $selected['total_exit'],

                    'available_inventory' =>
                        max(0, $selected['total_remaining']),

                    'convert_ratio' => $selected['convert_ratio']
                ]
            ];

        } catch (InvalidArgumentException $exception) {

            $output = [
                'status' => 'error',
                'message' => $exception->getMessage()
            ];

        }

        echo json_encode($output, JSON_UNESCAPED_UNICODE);
    }

    private function normalizeChildId(mixed $value): ?int
    {
        if (
            $value === null ||
            $value === '' ||
            $value === 0 ||
            $value === '0'
        ) {
            return null;
        }

        $id = filter_var($value, FILTER_VALIDATE_INT, [
            'options' => [
                'min_range' => 1
            ]
        ]);

        if ($id === false) {
            throw new InvalidArgumentException(
                'شناسه بسته‌بندی معتبر نیست.'
            );
        }

        return $id;
    }

    public function calculateConversion(
        int  $productId,
        ?int $sourceProductChildId,
        ?int $targetProductChildId,
        int  $sourceAmount
    ): array
    {
        if ($sourceAmount <= 0) {
            throw new InvalidArgumentException(
                'مقدار تبدیل باید بزرگ‌تر از صفر باشد.'
            );
        }

        if ($sourceProductChildId === $targetProductChildId) {
            throw new InvalidArgumentException(
                'بسته‌بندی مبدأ و مقصد نمی‌توانند یکسان باشند.'
            );
        }

        $product = ProductModel::query()
            ->with('productChildren')
            ->find($productId);

        if (!$product) {
            throw new InvalidArgumentException(
                'محصول موردنظر یافت نشد.'
            );
        }

        $sourceChild = null;
        $targetChild = null;

        // دریافت بسته‌بندی مبدأ
        if ($sourceProductChildId !== null) {

            $sourceChild = $product->productChildren
                ->firstWhere('id', $sourceProductChildId);

            if (!$sourceChild) {
                throw new InvalidArgumentException(
                    'بسته‌بندی مبدأ متعلق به این محصول نیست.'
                );
            }
        }

        // دریافت بسته‌بندی مقصد
        if ($targetProductChildId !== null) {

            $targetChild = $product->productChildren
                ->firstWhere('id', $targetProductChildId);

            if (!$targetChild) {
                throw new InvalidArgumentException(
                    'بسته‌بندی مقصد متعلق به این محصول نیست.'
                );
            }
        }

        // نرخ تبدیل واحد اصلی همیشه برابر یک است
        $sourceRatio = (string)($sourceChild?->convert_ratio ?? 1);
        $targetRatio = (string)($targetChild?->convert_ratio ?? 1);

        foreach ([$sourceRatio, $targetRatio] as $ratio) {

            if (
                !preg_match('/^\d{1,12}(?:\.\d{1,8})?$/D', $ratio) ||
                bccomp($ratio, '0', 8) <= 0
            ) {
                throw new InvalidArgumentException(
                    'نرخ تبدیل بسته‌بندی معتبر نیست.'
                );
            }
        }

        // تبدیل مقدار مبدأ به واحد اصلی محصول
        $baseAmount = bcmul(
            (string)$sourceAmount,
            $sourceRatio,
            8
        );

        // بررسی امکان تبدیل کامل
        $remainder = bcmod(
            $baseAmount,
            $targetRatio,
            8
        );

        if (bccomp($remainder, '0', 8) !== 0) {
            throw new InvalidArgumentException(
                'مقدار انتخاب‌شده به صورت کامل قابل تبدیل به بسته‌بندی مقصد نیست.'
            );
        }

        // محاسبه مقدار نهایی بسته‌بندی مقصد
        $targetAmount = bcdiv(
            $baseAmount,
            $targetRatio,
            0
        );

        // محدودیت ستون DECIMAL(20,6)
        $maxAmount = '99999999999999';

        if (
            bccomp((string)$sourceAmount, $maxAmount, 0) > 0 ||
            bccomp($targetAmount, $maxAmount, 0) > 0 ||
            bccomp($targetAmount, (string)PHP_INT_MAX, 0) > 0 ||
            bccomp($targetAmount, '0', 0) <= 0
        ) {
            throw new InvalidArgumentException(
                'مقدار تبدیل خارج از محدوده مجاز است.'
            );
        }

        // محاسبه نرخ نهایی تبدیل
        $convertRatio = bcdiv(
            $sourceRatio,
            $targetRatio,
            12
        );

        if (
            bccomp($convertRatio, '0', 12) <= 0 ||
            bccomp($convertRatio, '1000000000000000000', 12) >= 0
        ) {
            throw new InvalidArgumentException(
                'ضریب نهایی خارج از ظرفیت ستون نرخ تبدیل است.'
            );
        }

        return [
            'product_id' => $product->id,
            'unit_id' => $product->measurement_unit_id,

            'source_product_child_id' => $sourceChild?->id,
            'target_product_child_id' => $targetChild?->id,

            'source_amount' => $sourceAmount,
            'target_amount' => (int)$targetAmount,

            'source_convert_ratio' => $sourceRatio,
            'target_convert_ratio' => $targetRatio,
            'convert_ratio' => $convertRatio
        ];
    }

    /**
     * @throws \Throwable
     */
    public function addConversion(
        int    $warehouseId,
        int    $productId,
        ?int   $sourceProductChildId,
        ?int   $targetProductChildId,
        int    $sourceAmount,
        ?int   $proformaInvoiceId = null,
        string $description = ''
    ): PackagingConversionModel
    {
        return $this->defaultModel::query()
            ->getConnection()
            ->transaction(function () use (
                $warehouseId,
                $productId,
                $sourceProductChildId,
                $targetProductChildId,
                $sourceAmount,
                $proformaInvoiceId,
                $description
            ) {

                $warehouse = WarehousesModel::query()
                    ->find($warehouseId);

                if (!$warehouse) {
                    throw new InvalidArgumentException(
                        'انبار موردنظر یافت نشد.'
                    );
                }

                $product = ProductModel::query()
                    ->lockForUpdate()
                    ->find($productId);

                if (!$product) {
                    throw new InvalidArgumentException(
                        'محصول موردنظر یافت نشد.'
                    );
                }

                if ($proformaInvoiceId !== null) {

                    if (!ProformaInvoiceModel::query()->find(
                        $proformaInvoiceId
                    )) {
                        throw new InvalidArgumentException(
                            'پیش‌فاکتور موردنظر یافت نشد.'
                        );
                    }
                }

                $conversion = $this->calculateConversion(
                    $productId,
                    $sourceProductChildId,
                    $targetProductChildId,
                    $sourceAmount
                );

                $inventory = new WarehouseInventory()
                    ->inventoryInquiry(
                        $productId,
                        [$warehouseId],
                        $sourceProductChildId
                    );

                if (empty($inventory['selected_inventory'])) {
                    throw new InvalidArgumentException(
                        'اطلاعات موجودی محصول یافت نشد.'
                    );
                }

                $availableAmount = max(
                    0,
                    (float)$inventory['selected_inventory']['total_remaining']
                );

                // کنترل موجودی آزاد بسته‌بندی مبدأ
                if ($sourceAmount > $availableAmount) {
                    throw new InvalidArgumentException(
                        'مقدار تبدیل بیشتر از موجودی قابل تبدیل انبار است.'
                    );
                }

                $datetime = date('Y-m-d H:i:s');

                $title = sprintf(
                    'تبدیل بسته‌بندی محصول %s',
                    $product->label
                );

                if ($proformaInvoiceId !== null) {
                    $title .= " - پیش‌فاکتور {$proformaInvoiceId}";
                }

                $documentDescription = 'سند ایجادشده از فرایند تبدیل بسته‌بندی.';

                if (trim($description) !== '') {
                    $documentDescription .= "\n" . trim($description);
                }

                $exitWarehouse = new ExitWarehouse();
                $entryWarehouse = new EntryWarehouse();

                // ********************************
                // ثبت سند خروج بسته‌بندی مبدأ
                // ********************************

                $exitPackage = $exitWarehouse->addExitPackage(
                    $warehouseId,
                    $title,
                    null
                );

                if (!$exitPackage || !$exitPackage->exists) {
                    throw new RuntimeException(
                        'خطا در ثبت سند خروج از انبار.'
                    );
                }

                $exitProduct = $exitWarehouse->addExitProduct(
                    $exitPackage->id,
                    $productId,
                    $conversion['source_amount'],
                    $sourceProductChildId,
                    $datetime,
                    true
                );

                if (!$exitProduct || !$exitProduct->exists) {
                    throw new RuntimeException(
                        'خطا در ثبت ردیف خروج از انبار.'
                    );
                }

                // ********************************
                // ثبت سند ورود بسته‌بندی مقصد
                // ********************************

                $entryPackage = $entryWarehouse->addEntryPackage(
                    $title,
                    $warehouseId,
                    $documentDescription,
                    $datetime,
                    [],
                    []
                );

                if (!$entryPackage || !$entryPackage->exists) {
                    throw new RuntimeException(
                        'خطا در ثبت سند ورود به انبار.'
                    );
                }

                $entryProduct = $entryWarehouse->addEntryProduct(
                    $entryPackage->id,
                    $productId,
                    $conversion['target_amount'],
                    $targetProductChildId
                );

                if (!$entryProduct || !$entryProduct->exists) {
                    throw new RuntimeException(
                        'خطا در ثبت ردیف ورود به انبار.'
                    );
                }

                // ********************************
                // ثبت سند نهایی تبدیل بسته‌بندی
                // ********************************

                $add = $this->defaultModel::query()->create([
                    ...$conversion,

                    'warehouse_id' => $warehouseId,

                    'exit_package_id' => $exitPackage->id,
                    'exit_warehouse_id' => $exitProduct->id,

                    'entry_package_id' => $entryPackage->id,
                    'entry_warehouse_id' => $entryProduct->id,

                    'proforma_invoice_id' => $proformaInvoiceId,

                    'conversion_datetime' => $datetime,
                    'description' => trim($description),

                    'user_id' => userObject()->userId
                ]);

                if (!$add || !$add->exists) {
                    throw new RuntimeException(
                        'خطا در ثبت سند تبدیل بسته‌بندی.'
                    );
                }

                return $add;

            });
    }

    public function add(): void
    {
        csrf->csrfValidate();

        $data = $this->requestArray();

        header('Content-Type: application/json; charset=utf-8');

        $needle = [
            'warehouse_id',
            'product_id',
            'source_product_child_id',
            'target_product_child_id',
            'source_amount'
        ];

        try {

            if (!validator->validateRequestsData($needle)) {
                throw new InvalidArgumentException(
                    'اطلاعات فرم کامل نیست.'
                );
            }

            $sourceAmount = numberNormalizer->removePriceSeparator(
                $data['source_amount']
            );

            $sourceAmount = filter_var(
                $sourceAmount,
                FILTER_VALIDATE_INT,
                [
                    'options' => [
                        'min_range' => 1
                    ]
                ]
            );

            if ($sourceAmount === false) {
                throw new InvalidArgumentException(
                    'مقدار تبدیل باید عدد صحیح بزرگ‌تر از صفر باشد.'
                );
            }

            $warehouseId = filter_var(
                $data['warehouse_id'],
                FILTER_VALIDATE_INT,
                ['options' => ['min_range' => 1]]
            );

            $productId = filter_var(
                $data['product_id'],
                FILTER_VALIDATE_INT,
                ['options' => ['min_range' => 1]]
            );

            if ($warehouseId === false || $productId === false) {
                throw new InvalidArgumentException(
                    'انبار یا محصول انتخاب‌شده معتبر نیست.'
                );
            }

            $add = $this->addConversion(
                $warehouseId,
                $productId,

                $this->normalizeChildId(
                    $data['source_product_child_id']
                ),

                $this->normalizeChildId(
                    $data['target_product_child_id']
                ),

                $sourceAmount,

                $this->normalizeChildId(
                    $data['proforma_invoice_id'] ?? null
                ),

                trim($data['description'] ?? '')
            );

            $output = [
                'status' => 'success',
                'message' => 'تبدیل بسته‌بندی با موفقیت انجام شد.',
                'data' => [
                    'id' => $add->id,
                    'entry_package_id' => $add->entry_package_id,
                    'exit_package_id' => $add->exit_package_id
                ],
                'redirect' => '/PackagingConversion/main'
            ];

        } catch (InvalidArgumentException $exception) {

            http_response_code(422);

            $output = [
                'status' => 'error',
                'message' => $exception->getMessage()
            ];

        } catch (\Throwable $exception) {

            error_log((string)$exception);

            http_response_code(500);

            $output = [
                'status' => 'error',
                'message' => 'خطایی در فرایند ثبت تبدیل بسته‌بندی رخ داده است.'
            ];
        }

        echo json_encode($output, JSON_UNESCAPED_UNICODE);
    }
}
