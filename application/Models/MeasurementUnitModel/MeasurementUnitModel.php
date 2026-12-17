<?php

namespace App\Models\MeasurementUnitModel;

use App\Models\ProductModel\ProductModel;
use App\Models\UserModel\UserModel;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class MeasurementUnitModel extends Model
{
    protected $table = 'measurement_units';
    protected $primaryKey = 'id';
    public $timestamps = true;

    use SoftDeletes;

    protected $fillable = [
        "label",
        "user_id",
        "create_at",
        "update_at",
        "deleted_at",
    ];

    public function userData(): HasOne
    {
        return $this->hasOne(UserModel::class, 'id', 'user_id');
    }

    public function products(): HasMany
    {
        return $this->hasMany(ProductModel::class, 'product_group_id', 'id');
    }
}