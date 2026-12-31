<?php

namespace App\Models\CartableDefinitionLogModel;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class CartableDefinitionLogModel extends Model
{
    protected $table = "cartable_definition_logs";
    protected $primaryKey = 'id';
    public $timestamps = true;

    use SoftDeletes;

    protected $fillable = [
        "cartable_definition_id",
        "old_data",
        "new_data",
        "user_id",
        "updated_at",
    ];

}