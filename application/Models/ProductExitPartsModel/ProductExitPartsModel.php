<?php

namespace App\Models\ProductExitPartsModel;

use App\Models\AddressAnnouncementModel\AddressAnnouncementModel;
use App\Models\ExitPartsExceptionModel\ExitPartsExceptionModel;
use App\Models\OfficialInvoicesActionsModel\OfficialInvoicesActionsModel;
use App\Models\PartExitDebtModel\PartExitDebtModel;
use App\Models\PaymentAllocationPartModel\PaymentAllocationPartModel;
use App\Models\ProductExitPartItemsModel\ProductExitPartItemsModel;
use App\Models\ProductPartModel\ProductPartModel;
use App\Models\ProformaInvoiceModel\ProformaInvoiceModel;
use App\Models\UserModel\UserModel;
use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class ProductExitPartsModel extends Model
{
    protected $table = 'ProductExitParts';
    protected $primaryKey = 'id';
    public $timestamps = false;

    use SoftDeletes;

    protected $fillable = [
        'proforma_invoice_id',
        'product_part_id',
        'total_sum_part',
        'status',
        'document',
        'user_id',
        'updated_at',
        'deleted_at'
    ];

    public function proformaInvoice(): hasOne
    {
        return $this->hasOne(ProformaInvoiceModel::class,'id', 'proforma_invoice_id');
    }

    public function productParts(): HasOne
    {
        return $this->hasOne(ProductPartModel::class, 'id', 'product_part_id');
    }

    public function addressAnnouncement(): HasOne
    {
        return $this->hasOne(AddressAnnouncementModel::class, 'product_exit_part_id', 'id');
    }

    public function productExitPartItems(): HasMany
    {
        return $this->hasMany(ProductExitPartItemsModel::class, 'product_exit_part_id', 'id');
    }

    public function paymentPartAllocation(): HasMany
    {
        return $this->hasMany(PaymentAllocationPartModel::class, 'product_exit_part_id', 'id');
    }

    public function partDebt(): HasOne
    {
        return $this->hasOne(PartExitDebtModel::class, 'product_exit_part_id', 'id');
    }

    public function debtCalculate()
    {
        return PaymentAllocationPartModel::query()
            ->where('product_exit_part_id', $this->id)
            ->where('debt_id', '>', 0)
            ->sum('amount');
    }

    public function exitDate(): Attribute
    {
        return Attribute::make(get:fn()=>jdate("Y/m/d",strtotime($this->created_at)));
    }

    public function expert(): HasOne
    {
        return $this->hasOne(UserModel::class,'id','user_id');
    }

    public function exitException(): HasOne
    {
        return $this->hasOne(ExitPartsExceptionModel::class,'product_exit_part_id','id');
    }

    public function OfficialInvoicesAction(): HasOne
    {
        return $this->hasOne(OfficialInvoicesActionsModel::class,'product_exit_part_id','id');
    }

    public function actionCreatedDate(): Attribute
    {
        return Attribute::make(get:fn()=>jdate("Y/m/d",strtotime($this->created_at)));
    }
    public function actionCreatedTime(): Attribute
    {
        return Attribute::make(get:fn()=>jdate("H:i",strtotime($this->created_at)));
    }

}