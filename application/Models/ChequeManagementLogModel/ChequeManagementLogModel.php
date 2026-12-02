<?php

namespace App\Models\ChequeManagementLogModel;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class ChequeManagementLogModel extends Model
{
    protected $table = "ChequeManagementLog";
    protected $primaryKey = 'id';
    public $timestamps = true;
    
    use SoftDeletes;

    protected $fillable = [
        'cheque_management_id',
        'json_data',
        'user_id',
        'updated_at',
        'deleted_at'
    ];

}