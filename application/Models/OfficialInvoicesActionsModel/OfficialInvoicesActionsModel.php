<?php

namespace App\Models\OfficialInvoicesActionsModel;

use App\Models\ProductExitPartsModel\ProductExitPartsModel;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class OfficialInvoicesActionsModel extends Model
{
    protected $table = "OfficialInvoicesActions";
    protected $primaryKey = 'id';
    public $timestamps = true;

    use SoftDeletes;

    protected $fillable = [
        'product_exit_part_id',
        'trade_comprehensive_code',
        'tax_code',
        'user_id',
        'updated_at',
        'deleted_at'
    ];

    public function productExitPart(): HasOne
    {
        return $this->hasOne(ProductExitPartsModel::class,'product_exit_part_id','id');
    }

}