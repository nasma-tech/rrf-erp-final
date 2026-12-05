<?php

namespace App\Models\ProformaInvoiceSettings_logModel;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class ProformaInvoiceSettings_logModel extends Model
{
    protected $table = "ProformaInvoiceSettings_log";
    protected $primaryKey = 'id';
    public $timestamps = false;

    use SoftDeletes;

    protected $fillable = [
        //col Name
        "ProformaInvoiceSettings_id",
        "brand_id",
        "custom_brand_logo",
        "custom_brand_name",
        "phones",
        "address",
        "top_invoice_text",
        "bottom_invoice_text",
        "payment_terms",
        "show_unit_price_column",
        "show_discount_column",
        "template_invoice_src",
        "invoice_signature_src",
        "invoice_signature_name",
        "charges_deductions_order",
        "down_payment_percentage",
        "user_id",
        "created_at",
        "updated_at",
        "deleted_at",
    ];

}