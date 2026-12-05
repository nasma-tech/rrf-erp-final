<?php

namespace App\Models\ChequeManagementModel;

use App\Models\ChequeManagementStatusModel\ChequeManagementStatusModel;
use App\Models\PaymentManagementModel\PaymentManagementModel;
use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class ChequeManagementModel extends Model
{
    protected $table = 'ChequeManagement';
    protected $primaryKey = 'id';
    public $timestamps = false;
    use SoftDeletes;

    protected $fillable = [
        'cheque_deposit_date',
        'cheque_number',
        'cheque_amount',
        'cheque_owner_name',
        'sayad_id',
        'cheque_owner_name',
        'cheque_document',
        'cheque_description',
        'cheque_passed_status',
        'user_id',
        'updated_at',
        'deleted_at',
    ];

    public function paymentManagement(): HasOne
    {
        return $this->hasOne(PaymentManagementModel::class,'cheque_management_id','id');
    }

    public function chequeStatus(): hasOne
    {
        return $this->hasOne(ChequeManagementStatusModel::class,'cheque_management_id','id');
    }

    public function createdDate(): Attribute
    {
        return Attribute::make(get: fn() => jdate("Y/m/d", strtotime($this->created_at)));
    }

    public function depositDate(): Attribute
    {
        return Attribute::make(get: fn() => jdate("Y/m/d", $this->cheque_deposit_date));
    }


}