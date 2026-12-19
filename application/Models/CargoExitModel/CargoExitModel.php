<?php

namespace App\Models\CargoExitModel;

use App\Models\AddressAnnouncementModel\AddressAnnouncementModel;
use App\Models\CargoExitCarInfoModel\CargoExitCarInfoModel;
use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class CargoExitModel extends Model
{
    protected $table = 'CargoExit';
    protected $primaryKey = 'id';
    public $timestamps = false;
    
    use SoftDeletes;

    protected $fillable = [
        'address_announcement_id',
        'exit_status',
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

    public function cargoExitInfo(): HasMany
    {
        return $this->hasMany(CargoExitCarInfoModel::class,'cargo_exit_id','id');
    }

    public function addressAnnouncement(): HasOne
    {
        return $this->hasOne(AddressAnnouncementModel::class,'id','address_announcement_id');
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