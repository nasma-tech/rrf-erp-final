<?php

namespace App\Services\PaymentManagementService;

use App\core\Service\ProcessType;
use App\core\Service\ServiceSchema;

class PaymentManagementService extends ServiceSchema
{
    private mixed $getData;

    public function __construct($getData)
    {
        $this->cartableProcessAction(
            ProcessType::Finish,
            fn() => $this->finish()
        );
        $this->cartableProcessAction(
            ProcessType::Cancel,
            fn() => $this->cancel()
        );

        $this->getData = $getData;
    }

    public function finish(): void
    {
        $this->getData->update([
           'payment_status'=>1
        ]);
    }

}
