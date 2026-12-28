<?php

namespace App\Controllers\Companies;

use App\Controllers\scheme\ControllerScheme;
use App\Models\CompaniesModel\CompaniesModel;

class Companies extends ControllerScheme
{
    const string singleName = 'شرکت';
    const string pluralName = 'شرکت ها';
    protected string $defaultModel = CompaniesModel::class;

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
            //'js/Companies/Companies'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                'list'=>CompaniesModel::query()->orderByDesc('id')->get()
            ])->display('Companies/Companies.tpl');
    }

    public function addIndex(): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            'js/Companies/addOrEditCompanies'
        ], [],
            [//vars
            ]
        )->display('Companies/addOrEditCompanies.tpl');
    }

    public function editIndex($id): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->setModel($this->defaultModel::query()->find($id));
        view->ui([
            //'js/Companies/edit-Companies'
        ], [], [
            //var
        ])->display('Companies/addOrEditCompanies.tpl');
    }

    public function findCompanies(): void
    {
        $companyNationalID = $this->requestArray('companyNationalID');
        $find = CompaniesModel::query()->where('national_ID', $companyNationalID)->first();
        if ($find) {
            $result = [
                'status' => true,
                'message' => 'با موفقیت یافت شد',
                'data' => [
                    'national_ID' => $find->national_ID,
                    'company_name' => $find->company_name,
                    'establishment_date' => $find->establishment_date,
                    'company_status' => $find->company_status,
                    'registration_number' => $find->registration_number,
                    'economic_code' => $find->economic_code,
                    'address' => $find->address,
                    'postal_code' => $find->postal_code,
                ]
            ];
        } else {
            $result = [
                'status' => false,
                'message' => 'یافت نشد',
                'data' => []
            ];
        }
        echo json_encode($result, JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE);
    }

    public function addCompanies(): void
    {
        csrf->csrfValidate();

        $data = $this->requestArray();

        $nationalID = persianTextNormalizer->persianNumberToEnglish($data['national_ID']);

        $makeRequest = [
            'national_ID' => $nationalID,
            'company_name' => $data['company_name'],
            'establishment_date' => $data['establishment_date'],
            'company_status' => $data['company_status'],
            'registration_number' => persianTextNormalizer->persianNumberToEnglish($data['registration_number']),
            'economic_code' => persianTextNormalizer->persianNumberToEnglish($data['economic_code']),
            'address' => $data['address'],
            'postal_code' => persianTextNormalizer->persianNumberToEnglish($data['postal_code']),
            'lat' => $data['lat'] ?? null,
            'lang' => $data['lang'] ?? null,
        ];

        $companiesAdd = CompaniesModel::query()->firstOrNew([
            'national_ID' => $nationalID
        ]);

        $companiesAdd->fill($makeRequest);
        $companiesAdd->save();

        echo json_encode([
            'status' => true,
            'id' => $companiesAdd->id,
            'companyName' => $companiesAdd->company_name,
            'nationalID' => $companiesAdd->national_ID,
            'message' => 'با موفقیت ثبت شد'
        ], JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE);
    }

    public function getCompanies()
    {
        $data = companiesModel::all()->toArray();
        $result = [];
        $result = array_map(function ($item){
            return [
                'id' => $item['id'],
                'company_name' => $item['company_name'],
            ];
        }, $data);
        echo json_encode($result, JSON_THROW_ON_ERROR);
    }
}
