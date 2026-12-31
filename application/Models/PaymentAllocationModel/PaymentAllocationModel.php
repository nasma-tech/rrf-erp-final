<?php

namespace App\Models\PaymentAllocationModel;

use App\Models\PaymentAllocationPartModel\PaymentAllocationPartModel;
use App\Models\PaymentAllocationTypeModel\PaymentAllocationTypeModel;
use App\Models\PaymentManagementModel\PaymentManagementModel;
use App\Models\ProformaInvoiceDetailsModel\ProformaInvoiceDetailsModel;
use App\Models\ProformaInvoiceModel\ProformaInvoiceModel;
use App\Models\UserModel\UserModel;
use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class PaymentAllocationModel extends Model
{
    protected $table = 'PaymentAllocation';
    protected $primaryKey = 'id';
    public $timestamps = false;
    
    use SoftDeletes;

    protected $fillable = [
        'payment_management_id',
        'payment_allocation_type_id',
        'invoice_id',
        'payment_amount',
        'allocation_document',
        'status',
        'cartable_definition_id',
        'schema_work_group',
        'cartable_circulation',
        'process_status',
        'process_log',
        'change_schema_log',
        'user_id',
        'updated_at',
        'deleted_at'
    ];

//    public function payment():BelongsTo
//    {
//        return $this->belongsTo(PaymentManagementModel::class, 'payment_management_id');
//    }

    public function payment(): HasOne
    {
        return $this->hasOne(PaymentManagementModel::class,'id','payment_management_id');
    }

    public function proformaInvoice(): HasOne
    {
        return $this->hasOne(ProformaInvoiceModel::class,'id','invoice_id');
    }

    public function userAllocation(): HasOne
    {
        return $this->hasOne(UserModel::class,'id','user_id');
    }

    public function allocationDate(): Attribute
    {
        return Attribute::make(get:fn()=>jdate("Y/m/d",strtotime($this->created_at)));
    }

    public function paymentPartAllocation(): HasMany
    {
        return $this->hasMany(PaymentAllocationPartModel::class,'payment_allocation_id','id');
    }

    public function allocationType(): hasOne
    {
        return $this->hasOne(PaymentAllocationTypeModel::class,'id','payment_allocation_type_id');
    }
}