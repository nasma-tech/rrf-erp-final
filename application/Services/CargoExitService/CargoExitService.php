<?php

namespace App\Services\CargoExitService;

use App\core\Service\ProcessType;
use App\core\Service\ServiceSchema;

class CargoExitService extends ServiceSchema
{
    private mixed $getData;

    public function __construct($getData)
    {
        $this->getData = $getData;
    }

}
