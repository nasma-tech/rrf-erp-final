<?php

namespace App\Models\PaymentAllocationPartModel;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class PaymentAllocationPartModel extends Model
{
    protected $table = "PaymentAllocationPart";
    protected $primaryKey = 'id';
    public $timestamps = true;
    
    use SoftDeletes;

    protected $fillable = [
        'payment_allocation_id',
        'product_exit_part_id',
        'debt_id',
        'amount',
        'user_id',
        'updated_at',
        'deleted_at'
    ];

}