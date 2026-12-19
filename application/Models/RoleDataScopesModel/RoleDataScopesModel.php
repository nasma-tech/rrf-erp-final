<?php

namespace App\Models\RoleDataScopesModel;

use App\Models\RoleModel\RoleModel;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class RoleDataScopesModel extends Model
{
    protected $table = "RoleDataScopes";
    protected $primaryKey = 'id';
    public $timestamps = true;
    
    use SoftDeletes;

    protected $fillable = [
        'role_id',
        'module_key',
        'scope',
    ];

    public function role(): HasOne
    {
        return $this->hasOne(RoleModel::class,'id','role_id');
    }

}