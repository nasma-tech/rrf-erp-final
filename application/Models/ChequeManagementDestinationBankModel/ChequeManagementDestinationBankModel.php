<?php

namespace App\Models\ChequeManagementDestinationBankModel;

use App\Models\BankAccountModel\BankAccountModel;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

class ChequeManagementDestinationBankModel extends Model
{
    protected $table = "ChequeManagementDestinationBank";
    protected $primaryKey = 'id';
    public $timestamps = true;

    use SoftDeletes;

    protected $fillable = [
        'cheque_management_id',
        'bank_account_id',
        'destination_deposit_date',
        'destination_deposit_reference',
        'user_id',
        'updated_at',
        'deleted_at',
    ];

    public function bankAccount(): BelongsTo
    {
        return $this->belongsTo(BankAccountModel::class,'bank_account_id');
    }

}