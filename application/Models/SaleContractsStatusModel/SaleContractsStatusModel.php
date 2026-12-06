<?php

namespace App\Models\SaleContractsStatusModel;

use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class SaleContractsStatusModel extends Model
{
    protected $table = "SaleContractsStatus";
    protected $primaryKey = 'id';
    public $timestamps = true;
    
    use SoftDeletes;

    protected $fillable = [
        'sale_contract_id',
        'status',
        'user_id',
        'updated_at',
        'deleted_at'
    ];

    public function actionDate(): Attribute
    {
        return Attribute::make(get:fn()=>jdate("Y/m/d",strtotime($this->created_at)));
    }
}