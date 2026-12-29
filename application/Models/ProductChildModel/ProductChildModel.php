<?php

namespace App\Models\ProductChildModel;

use App\Models\MeasurementUnitModel\MeasurementUnitModel;
use App\Models\ProductModel\ProductModel;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class ProductChildModel extends Model
{
    protected $table = 'productChildren';
    protected $primaryKey = 'id';
    public $timestamps = false;

    use SoftDeletes;

    protected $fillable = [
        "product_id",
        "serial_number",
        "label",
        "unit_id",
        "convert_ratio",
        "cost_price",
        "sale_price",
        "customer_price",
        "saleable",
        "user_id",
        "created_at",
        "updated_at",
        "deleted_at",
    ];

    public function measurementUnit(): BelongsTo
    {
        return $this->belongsTo(MeasurementUnitModel::class, 'unit_id');
    }

    public function product(): HasOne
    {
        return $this->hasOne(ProductModel::class,'product_id','id');
    }

}