<?php

namespace App\Models\PackagingConversionModel;

use App\Models\EntryWarehouseModel\EntryWarehouseModel;
use App\Models\EntryWarehousePackageModel\EntryWarehousePackageModel;
use App\Models\ExitWarehouseModel\ExitWarehouseModel;
use App\Models\ExitWarehousePackageModel\ExitWarehousePackageModel;
use App\Models\ProductModel\ProductModel;
use App\Models\ProductChildModel\ProductChildModel;
use App\Models\MeasurementUnitModel\MeasurementUnitModel;
use App\Models\ProformaInvoiceModel\ProformaInvoiceModel;
use App\Models\WarehousesModel\WarehousesModel;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

class PackagingConversionModel extends Model
{
    use SoftDeletes;

    protected $table = 'packagingConversions';
    protected $primaryKey = 'id';

    public $timestamps = false;

    protected $fillable = [
        'warehouse_id',
        'product_id',
        'unit_id',
        'source_product_child_id',
        'target_product_child_id',
        'source_amount',
        'target_amount',
        'source_convert_ratio',
        'target_convert_ratio',
        'convert_ratio',
        'exit_package_id',
        'exit_warehouse_id',
        'entry_package_id',
        'entry_warehouse_id',
        'proforma_invoice_id',
        'conversion_datetime',
        'description',
        'user_id',
        'updated_at',
        'deleted_at'
    ];

    protected $casts = [
        'source_amount' => 'decimal:6',
        'target_amount' => 'decimal:6',
        'source_convert_ratio' => 'decimal:8',
        'target_convert_ratio' => 'decimal:8',
        'convert_ratio' => 'decimal:12',
        'conversion_datetime' => 'datetime'
    ];

    public function warehouse(): BelongsTo
    {
        return $this->belongsTo(
            WarehousesModel::class,
            'warehouse_id'
        );
    }

    public function product(): BelongsTo
    {
        return $this->belongsTo(
            ProductModel::class,
            'product_id'
        );
    }

    public function measurementUnit(): BelongsTo
    {
        return $this->belongsTo(
            MeasurementUnitModel::class,
            'unit_id'
        );
    }

    public function sourceProductChild(): BelongsTo
    {
        return $this->belongsTo(
            ProductChildModel::class,
            'source_product_child_id'
        );
    }

    public function targetProductChild(): BelongsTo
    {
        return $this->belongsTo(
            ProductChildModel::class,
            'target_product_child_id'
        );
    }

    public function exitPackage(): BelongsTo
    {
        return $this->belongsTo(
            ExitWarehousePackageModel::class,
            'exit_package_id'
        );
    }

    public function exitWarehouse(): BelongsTo
    {
        return $this->belongsTo(
            ExitWarehouseModel::class,
            'exit_warehouse_id'
        );
    }

    public function entryPackage(): BelongsTo
    {
        return $this->belongsTo(
            EntryWarehousePackageModel::class,
            'entry_package_id'
        );
    }

    public function entryWarehouse(): BelongsTo
    {
        return $this->belongsTo(
            EntryWarehouseModel::class,
            'entry_warehouse_id'
        );
    }

    public function proformaInvoice(): BelongsTo
    {
        return $this->belongsTo(
            ProformaInvoiceModel::class,
            'proforma_invoice_id'
        );
    }

    public function sourceUnit(): ?MeasurementUnitModel
    {
        if ($this->source_product_child_id !== null) {
            return $this->sourceProductChild?->measurementUnit;
        }

        return $this->measurementUnit;
    }

    public function targetUnit(): ?MeasurementUnitModel
    {
        if ($this->target_product_child_id !== null) {
            return $this->targetProductChild?->measurementUnit;
        }

        return $this->measurementUnit;
    }
}