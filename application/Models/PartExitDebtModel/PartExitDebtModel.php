<?php

namespace App\Models\PartExitDebtModel;

use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class PartExitDebtModel extends Model
{
    protected $table = 'PartExitDebt';
    protected $primaryKey = 'id';
    public $timestamps = true;
    
    use SoftDeletes;

    protected $fillable = [
        'product_exit_part_id',
        'debt_amount',
        'status',
        'user_id',
        'updated_at',
        'deleted_at'
    ];

}