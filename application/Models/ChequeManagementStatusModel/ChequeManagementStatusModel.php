<?php

namespace App\Models\ChequeManagementStatusModel;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class ChequeManagementStatusModel extends Model
{
    protected $table = "ChequeManagementStatus";
    protected $primaryKey = 'id';
    public $timestamps = true;

    use SoftDeletes;

    protected $fillable = [
        'cheque_management_id',
        'cheque_status',
        'status_date',
        'bank_reference',
        'return_reason',
        'user_id',
        'updated_at',
        'deleted_at'
    ];

}