<?php

namespace App\Controllers\TotalSalesReport;

use App\Controllers\salesTeam\salesTeam;
use App\Controllers\scheme\ControllerScheme;
use App\Models\SaleContractsModel\SaleContractsModel;
use App\Models\SalesTeamModel\SalesTeamModel;
use App\Models\YearModel\YearModel;


class TotalSalesReport extends ControllerScheme
{
    const string singleName = 'گزارش فروش';
    const string pluralName = 'گزارش فروش';
    private array $extraData = [];
    protected string $defaultModel = SaleContractsModel::class;

    public function main(): void
    {
        $saleTeam = new salesTeam();
        $userSalesTeam = array_keys($saleTeam->getUserSaleTeams(userObject()->userId));
        $saleTeam = SalesTeamModel::query();
        if (userObject()->roleId != 0) {
            $saleTeam = $saleTeam->whereIn('id', $userSalesTeam);
        }
        $saleTeam = $saleTeam->get();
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
            'js/TotalSalesReport/TotalSalesReport'
        ],
            [
                'vendors/css/tables/datatable/datatables.min',
                'css/TotalSalesReport/TotalSalesReport'
            ],
            array_merge([
                'saleTeam' => $saleTeam,
                'year' => YearModel::query()->orderByDesc('id')->get()
            ], $this->extraData)
        )->display('TotalSalesReport/TotalSalesReport.tpl');
    }

    public function getReportMethod($data): \Illuminate\Database\Eloquent\Collection
    {
        $startDate = date("Y-m-d", dateTimeHelper->getFirstDayOfMonth($data['firstMonth'], $data['year']));
        $endDate = date("Y-m-d", dateTimeHelper->getLastDayOfMonth($data['secondMonth'], $data['year']));
        $get = SaleContractsModel::query();
        $get = dataVisibility()->apply($get, 'SaleContracts', 'user_id')
            ->whereHas('proformaInvoice', function ($query) {
                $query->where('sample_invoice', 0);
            })
            ->with([
                'proformaInvoice',
                'proformaInvoice.invoiceDetail',
                'proformaInvoice.brand',
                'proformaInvoice.contact',
                'proformaInvoice.paymentAllocation' => function ($query) {
                    $query->where('status', 1);
                },
                'proformaInvoice.expert',
            ])
            ->whereDate('created_at', '>=', $startDate)
            ->whereDate('created_at', '<=', $endDate);
        if ($data['saleTeam'] != 'allTeam') {
            $get->whereHas('proformaInvoice', function ($query) use ($data) {
                $query->where('sale_team_id', $data['saleTeam']);
            });
        }
        return $get->orderByDesc('id')->get();
    }

    public function makeResultReport($data): array
    {
        $resultReport = $this->getReportMethod($data);
        $output = [];
        foreach ($resultReport as $item) {
            $userId = $item->proformaInvoice->user_id;
            if (!isset($output[$userId])) {
                $output[$userId] = [
                    'userImage' => userHelper->getUserImage($userId),
                    'userId' => $userId,
                    'expertName' => $item->proformaInvoice->expert->full_name,
                    'contractCount' => 0,
                    'proformaCount' => 0,
                    'data' => [],
                ];
            }
            $output[$userId]['contractCount']++;
            $output[$userId]['data'][] = [
                'customer' => $item->proformaInvoice->contact->first_name . ' ' . $item->proformaInvoice->contact->last_name,
                'customerCompany' => $item->proformaInvoice?->company?->company_name,
                'brand' => $item->proformaInvoice->brand->label,
                'contractIds' => $item->id,
                'invoiceId' => $item->proformaInvoice->id,
                'invoiceNumber' => $item->proformaInvoice->invoice_number,
                'invoiceDate' => jdate("Y/m/d", strtotime($item->proformaInvoice->created_at)),
                'contractDate' => jdate("Y/m/d", strtotime($item->created_at)),
                'contractPrice' => round($item->proformaInvoice->invoiceDetail->invoice_sum_total),
                'paid' => (function () use ($item) {
                    $sum = 0;
                    foreach ($item->proformaInvoice->paymentAllocation->toArray() as $row) {
                        $sum += $row['payment_amount'];
                    }
                    return $sum;
                })(),
            ];
        }
        foreach ($output as &$expert) {
            $expert['proformaCount'] = collect($expert['data'])
                ->pluck('invoiceIds')
                ->unique()
                ->count();
        }
        return $output;
    }

    public function getReport(): void
    {
        $data = $this->requestArray();
        $this->extraData['yearSelect'] = $data['year'];
        $this->extraData['firstMonth'] = $data['firstMonth'];
        $this->extraData['secondMonth'] = $data['secondMonth'];
        $this->extraData['saleTeamSelect'] = $data['saleTeam'];
        $this->extraData['allMonth'] = dateTimeHelper->makeMonth();
        $this->extraData['reportData'] = $this->makeResultReport($data);
        $this->main();
    }
}
