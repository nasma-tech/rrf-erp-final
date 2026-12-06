<?php

namespace App\Models\ExitPartsExceptionModel;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class ExitPartsExceptionModel extends Model
{
    protected $table = "ExitPartsException";
    protected $primaryKey = 'id';
    public $timestamps = true;
    
    use SoftDeletes;

    protected $fillable = [
        'product_exit_part_id',
        'user_id',
        'updated_at',
        'deleted_at'
    ];

}