<?php

namespace App\Models\PriceSuggestionModel;

use App\Models\brandsModel\brandsModel;
use App\Models\CityModel\CityModel;
use App\Models\ContactProjectsFollowUpModel\ContactProjectsFollowUpModel;
use App\Models\CustomerContactInformationModel\CustomerContactInformationModel;
use App\Models\marketersModel\marketersModel;
use App\Models\PriceSuggestionProductModel\PriceSuggestionProductModel;
use App\Models\ProformaInvoiceModel\ProformaInvoiceModel;
use App\Models\StateModel\StateModel;
use App\Models\UserModel\UserModel;
use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class PriceSuggestionModel extends Model
{
    protected $table = 'PriceSuggestion';
    protected $primaryKey = 'id';
    public $timestamps = false;

    use SoftDeletes;

    protected $fillable = [
        'price_suggestion_number',
        'contact_id',
        'contact_project_id',
        'contact_project_followup_id',
        'brand_id',
        'sale_team_id',
        'country_id',
        'state_id',
        'city_id',
        'marketer_id',
        'charges_deductions',
        'description',
        'priceSuggestionConditions',
        'invoice_sum_tax_details',
        'PriceSuggestion',
        'day_validity',
        'day_validity_timestamp',
        'user_id',
        'updated_at',
        'deleted_at'
    ];

    public function contactData(): HasOne
    {
        return $this->hasOne(CustomerContactInformationModel::class,'id','contact_id');
    }

    public function priceSuggestionProducts(): HasMany
    {
        return $this->hasMany(PriceSuggestionProductModel::class,'price_suggestion_id','id');
    }

    public function followUpData(): HasOne
    {
        return $this->hasOne(ContactProjectsFollowUpModel::class,'id','contact_project_followup_id');
    }

    public function proformaInvoice(): HasOne
    {
        return $this->hasOne(ProformaInvoiceModel::class,'price_suggestion_id','id');
    }

    public function marketer(): BelongsTo
    {
        return $this->belongsTo(marketersModel::class, 'marketer_id', 'id');
    }

    public function createSuggestionDate(): Attribute
    {
        return Attribute::make(get: fn() => jdate("Y/m/d", strtotime($this->created_at)));
    }

    public function state(): BelongsTo
    {
        return $this->belongsTo(StateModel::class, 'state_id');
    }

    public function city(): BelongsTo
    {
        return $this->belongsTo(CityModel::class, 'city_id');
    }

    public function brand(): BelongsTo
    {
        return $this->belongsTo(brandsModel::class, 'brand_id');
    }

    public function expert(): BelongsTo
    {
        return $this->belongsTo(UserModel::class, 'user_id');
    }
}