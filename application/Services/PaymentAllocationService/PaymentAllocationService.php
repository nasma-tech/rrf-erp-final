<?php

namespace App\Services\PaymentAllocationService;

use App\core\Service\ProcessType;
use App\core\Service\ServiceSchema;

class PaymentAllocationService extends ServiceSchema
{
    private mixed $getData;

    public function __construct($getData)
    {
        $this->cartableProcessAction(
            ProcessType::Finish,
            fn() => $this->finish()
        );
        $this->getData = $getData;
    }

    public function finish(): void
    {
        $this->getData->update([
            'status'=>1
        ]);
    }

}
