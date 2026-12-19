<?php

namespace App\Models\RoleDataScopesModel;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class RoleDataScopesModel extends Model
{
    use SoftDeletes;
    protected $table = 'RoleDataScopes';
    protected $primaryKey = 'id';
    public $timestamps = true;
    protected $fillable = [
        'role_id',
        'module_key',
        'scope',
    ];
}
