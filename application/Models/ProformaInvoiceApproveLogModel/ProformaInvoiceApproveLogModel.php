<?php

namespace App\Models\ProformaInvoiceApproveLogModel;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class ProformaInvoiceApproveLogModel extends Model
{
    protected $table = "ProformaInvoiceApproveLog";
    protected $primaryKey = 'id';
    public $timestamps = true;

    use SoftDeletes;

    protected $fillable = [
        'proforma_invoice_id',
        'status',
        'user_id',
        'deleted_at',
    ];

}