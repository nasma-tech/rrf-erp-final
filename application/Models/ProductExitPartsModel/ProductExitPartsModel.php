<?php

namespace App\Models\ProductExitPartsModel;

use App\Models\AddressAnnouncementModel\AddressAnnouncementModel;
use App\Models\PartExitDebtModel\PartExitDebtModel;
use App\Models\PaymentAllocationPartModel\PaymentAllocationPartModel;
use App\Models\ProductExitPartItemsModel\ProductExitPartItemsModel;
use App\Models\ProductPartModel\ProductPartModel;
use App\Models\ProformaInvoiceModel\ProformaInvoiceModel;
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
        'user_id',
        'updated_at',
        'deleted_at'
    ];

    public function proformaInvoice(): BelongsTo
    {
        return $this->belongsTo(ProformaInvoiceModel::class, 'proforma_invoice_id');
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

}