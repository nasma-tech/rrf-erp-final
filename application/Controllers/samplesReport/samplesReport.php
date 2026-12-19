<?php

namespace App\Controllers\samplesReport;

use App\Controllers\scheme\ControllerScheme;
use App\Models\brandsModel\brandsModel;
use App\Models\CustomerContactInformationModel\CustomerContactInformationModel;
use App\Models\ProformaInvoiceModel\ProformaInvoiceModel;
use App\Models\SalesTeamModel\SalesTeamModel;
use App\Models\YearModel\YearModel;

class samplesReport extends ControllerScheme
{
    const string singleName = 'گزارش نمونه';
    const string pluralName = 'گزارش نمونه ها';
    private array $extraData = [];
    protected string $defaultModel = ProformaInvoiceModel::class;

    public function main(): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui(
            [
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
                'js/samplesReport/samplesReport'
            ],
            [
                'vendors/css/tables/datatable/datatables.min',
                'css/samplesReport/samplesReport'
            ],
            array_merge([
                'years' => YearModel::query()->orderByDesc('year_value')->get(),
                'contacts' => CustomerContactInformationModel::query()->get(),
                'salesTeam' => SalesTeamModel::query()->get(),
                'brands' => brandsModel::query()->get(),
            ], $this->extraData)
        )->display('samplesReport/samplesReport.tpl');
    }

    public function getReportMethod($data): \Illuminate\Database\Eloquent\Collection
    {
        $startData = date("Y-m-d", dateTimeHelper->getFirstDayOfMonth($data['firstMonth'], $data['year']));
        $endDate = date("Y-m-d", dateTimeHelper->getLastDayOfMonth($data['secondMonth'], $data['year']));
        $get = ProformaInvoiceModel::query();
        $get = dataVisibility()->apply($get,'ProformaInvoice','user_id')
            ->whereHas('invoiceProduct')
            ->where('sample_invoice', 1)
            ->whereDate('created_at', '>=', $startData)
            ->whereDate('created_at', '<=', $endDate);
        if ($data['contact'] != 'all') {
            $get->whereHas('contact', function ($query) use ($data) {
                $query->where('contact_id', $data['contact']);
            });
        }
        if ($data['saleTeam'] != 'all') {
            $get->whereHas('saleTeam', function ($query) use ($data) {
                $query->where('sale_team_id', $data['saleTeam']);
            });
        }
        if ($data['brand'] != 'all') {
            $get->whereHas('brand', function ($query) use ($data) {
                $query->where('brand_id', $data['brand']);
            });
        }
        return $get->get();
    }

    public function makeResultReport($data): array
    {
        $get = $this->getReportMethod($data);
        $output = [];
        foreach ($get as $item) {
            $output[] = [
                'invoiceNumber' => $item['invoice_number'],
                'customer' => $item->contact->contactFullName,
                'company' => $item?->company?->company_name,
                'expert' => $item->expert->full_name,
                'salesTeam' => $item->saleTeam->team_title,
                'brand' => $item->brand->label,
                'createdAt' => $item->createInvoiceDate,
                'products' => (function () use ($item) {
                    $output = [];
                    foreach ($item->invoiceProduct as $row) {
                        $output[] = [
                            'invoiceProductId' => $row->id,
                            'productId' => $row->product_id,
                            'title' => $row->product->label,
                            'amount'=>$row->amount,
                            'unit'=>$row->product->measurementUnit->label
                        ];
                    }
                    return $output;
                })()
            ];
        }
        return $output;
    }

    public function getReport(): void
    {
        $data = $this->requestArray();
        $this->extraData['reportData'] = $this->makeResultReport($data);
        $this->extraData['yearSelect'] = $data['year'];
        $this->extraData['firstMonthSelect'] = $data['firstMonth'];
        $this->extraData['secondMonthSelect'] = $data['secondMonth'];
        $this->extraData['contactSelect'] = $data['contact'];
        $this->extraData['saleTeamSelect'] = $data['saleTeam'];
        $this->extraData['brandSelect'] = $data['brand'];
        $this->extraData['allMonth'] = dateTimeHelper->makeMonth();
        $this->main();
    }

}
