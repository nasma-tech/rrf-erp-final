<?php

namespace App\Controllers\MarketersCommissionReport;

use App\Controllers\scheme\ControllerScheme;
use App\Models\marketersModel\marketersModel;
use App\Models\PriceSuggestionModel\PriceSuggestionModel;
use App\Models\PriceSuggestionProductModel\PriceSuggestionProductModel;
use App\Models\ProformaInvoiceModel\ProformaInvoiceModel;
use App\Models\SaleContractsModel\SaleContractsModel;
use App\Models\YearModel\YearModel;

class MarketersCommissionReport extends ControllerScheme
{
    const string singleName = 'گزارش کمیسیون بازاریاب';
    const string pluralName = 'گزارش کمیسیون بازاریابان';
    private array $extraData = [];
    protected string $defaultModel = ProformaInvoiceModel::class;

    public function main(): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            'vendors/js/tables/datatable/datatables.min',
            'vendors/js/tables/datatable/dataTables.bootstrap4.min',
            'vendors/js/tables/datatable/dataTables.buttons.min',
            'vendors/js/tables/datatable/buttons.html5.min',
            'vendors/js/tables/datatable/buttons.print.min',
            'vendors/js/tables/datatable/buttons.bootstrap.min',
            'vendors/js/tables/datatable/jszip.min',
            'vendors/js/tables/datatable/pdfmake.min',
            'vendors/js/tables/datatable/vfs_fonts',
            'vendors/js/tables/datatable/buttons.colVis.min',
            'js/MarketersCommissionReport/MarketersCommissionReport'
        ],
            [
                'vendors/css/tables/datatable/datatables.min',
                'css/MarketersCommissionReport/MarketersCommissionReport'
            ],
            array_merge(
                [
                    'year' => YearModel::query()->orderByDesc('id')->get(),
                    'marketers' => marketersModel::query()->get(),
                    'sortBy' => [
                        'priceSuggestion' => 'پیشنهاد قیمت',
                        'invoice' => 'پیشفاکتور',
                        'contract' => 'قرارداد',
                    ]
                ], $this->extraData
            )
        )->display('MarketersCommissionReport/MarketersCommissionReport.tpl');
    }

    public function getReportMethod($data): \Illuminate\Database\Eloquent\Collection
    {
        $startDate = date("Y-m-d", dateTimeHelper->getFirstDayOfMonth($data['firstMonth'], $data['year']));
        $endDate = date("Y-m-d", dateTimeHelper->getLastDayOfMonth($data['secondMonth'], $data['year']));
        switch ($data['dataBy']) {
            case "priceSuggestion":
                $get = PriceSuggestionModel::query();
                $get = dataVisibility()->apply($get,'PriceSuggestion','user_id');
                $marketerRelation = 'marketer';
                break;
            case "invoice":
                $get = ProformaInvoiceModel::query();
                $get = dataVisibility()->apply($get,'ProformaInvoice','user_id');
                $marketerRelation = 'marketer';
                break;
            case "contract":
                $get = SaleContractsModel::query();
                $get = dataVisibility()->apply($get,'SaleContracts','user_id')->with([
                    'proformaInvoice.marketer'
                ])->whereHas('proformaInvoice');
                $marketerRelation = 'proformaInvoice.marketer';
                break;
        }
        $get->when($data['marketer'] != 'all', function ($query) use ($data, $marketerRelation) {
            $query->whereHas($marketerRelation, function ($q) use ($data) {
                $q->where('id', $data['marketer']);
            });
        });
        $get->whereDate('created_at', '>=', $startDate)
            ->whereDate('created_at', '<=', $endDate);
        $get->orderByDesc('created_at');
        return $get->get();
    }

    public function makeResultReport($data): array
    {
        
        $get = $this->getReportMethod($data);
        $output = [];
        switch ($data['dataBy']) {
            case "priceSuggestion":
                foreach ($get as $item) {
                    $output[] = [
                        'id' => $item->id,
                        'documentNumber' => $item->price_suggestion_number,
                        'customer' => $item->contactData->contactFullName,
                        'marketer' => $item?->marketer?->marketer_full_name,
                        'createdAt' => $item->createSuggestionDate,
                        'price' => (function () use ($item) {
                            $sum = 0;
                            foreach ($item->priceSuggestionProducts as $row) {
                                $sum += (($row->total_product_price) ?: 0);
                            }
                            return $sum;
                        })(),
                        'discount' => (function () use ($item) {
                            $sum = 0;
                            foreach ($item->priceSuggestionProducts as $row) {
                                $sum += (($row->discount_amount) ?: 0);
                            }
                            return $sum;
                        })(),
                    ];
                }
                break;
            case "invoice":
                foreach ($get as $item) {
                    $output[] = [
                        'id' => $item->id,
                        'documentNumber' => $item->invoice_number,
                        'customer' => $item->contact->contactFullName,
                        'marketer' => $item->marketer?->marketer_full_name,
                        'createdAt' => $item->createInvoiceDate,
                        'price' => $item->invoiceDetail?->invoice_sum_total,
                        'discount' => $item->invoiceDetail?->invoice_sum_discount
                    ];
                }
                break;
            case "contract":
                foreach ($get as $item) {
                    $output[] = [
                        'id' => $item->id,
                        'documentNumber' => $item->proformaInvoice->invoice_number,
                        'customer' => $item->proformaInvoice->contact->contactFullName,
                        'marketer' => $item->proformaInvoice->marketer?->marketer_full_name,
                        'createdAt' => $item->createContractDate,
                        'price' => $item->proformaInvoice->invoiceDetail?->invoice_sum_total,
                        'discount' => $item->proformaInvoice->invoiceDetail?->invoice_sum_discount
                    ];
                }
                break;
        }
        return $output;
    }

    public function getReport(): void
    {
        $data = $this->requestArray();
        $this->extraData['reportData'] = $this->makeResultReport($data);
        $this->extraData['marketerSelect'] = $data['marketer'];
        $this->extraData['yearSelect'] = $data['year'];
        $this->extraData['firstMonthSelect'] = $data['firstMonth'];
        $this->extraData['secondMonthSelect'] = $data['secondMonth'];
        $this->extraData['dataBySelect'] = $data['dataBy'];
        $this->extraData['allMonth'] = dateTimeHelper->makeMonth();
        $this->main();
    }
}
