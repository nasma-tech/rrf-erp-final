<?php
namespace App\Models\UserDataScopesModel;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class UserDataScopesModel extends Model
{
    use SoftDeletes;
    protected $table = 'UserDataScopes';
    protected $primaryKey = 'id';
    public $timestamps = true;
    protected $fillable = [
        'user_id',
        'module_key',
        'scope',
    ];
}
