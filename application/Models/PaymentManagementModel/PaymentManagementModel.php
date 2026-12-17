<?php

namespace App\Models\PaymentManagementModel;

use App\Models\BankAccountModel\BankAccountModel;
use App\Models\ChequeManagementModel\ChequeManagementModel;
use App\Models\CustomerContactInformationModel\CustomerContactInformationModel;
use App\Models\PaymentAllocationModel\PaymentAllocationModel;
use App\Models\PaymentMethodModel\PaymentMethodModel;
use App\Models\UserModel\UserModel;
use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class PaymentManagementModel extends Model
{
    protected $table = 'PaymentManagement';
    protected $primaryKey = 'id';
    public $timestamps = false;

    use SoftDeletes;

    protected $fillable = [
        'contact_id',
        'payment_method_id',
        'bank_account_id',
        'cheque_management_id',
        'reference_no',
        'date_deposit',
        'amount_paid',
        'payment_description',
        'payment_documents',
        'payment_status',
        'cartable_definition_id',
        'cartable_circulation',
        'schema_work_group',
        'process_log',
        'process_status',
        'change_schema_log',
        'user_id',
        'updated_at',
        'deleted_at',

    ];


    public function bankAccountData(): HasOne
    {
        return $this->hasOne(BankAccountModel::class, 'id', 'bank_account_id');
    }

    public function paymentMethodData(): HasOne
    {
        return $this->hasOne(PaymentMethodModel::class, 'id', 'payment_method_id');
    }

    public function chequeData(): HasOne
    {
        return $this->hasOne(ChequeManagementModel::class, 'id', 'cheque_management_id');
    }

    public function userData()
    {
        return $this->belongsTo(UserModel::class, 'user_id', 'id');
    }

    public function scopeByPermission($query)
    {
        if (userObject()->roleId == 0) {
            return $query->with([
                'bankAccountData',
                'paymentMethodData',
                'chequeData',
            ])->orderByDesc('id');
        } else {
            return $query->with([
                'bankAccountData',
                'paymentMethodData',
                'chequeData',
            ])->where([
                'user_id' => userObject()->userId
            ])->orderByDesc('id');
        }
    }

    public function paymentAllocation(): HasMany
    {
        return $this->hasMany(PaymentAllocationModel::class, 'payment_management_id', 'id');
    }

    public function paymentdateDeposit(): Attribute
    {
        return Attribute::make(get: fn() => jdate("Y/m/d", $this->date_deposit));
    }

    public function contact(): HasOne
    {
        return $this->hasOne(CustomerContactInformationModel::class, 'id', 'contact_id');
    }


}