<?php

namespace App\Controllers\RoleDataScopes;

use App\Controllers\scheme\ControllerScheme;
use App\Models\MenuModel\MenuModel;
use App\Models\RoleDataScopesModel\RoleDataScopesModel;
use App\Models\RoleModel\RoleModel;

class RoleDataScopes extends ControllerScheme
{
    const string singleName = 'سطح دسترسی اطلاعات';
    const string pluralName = 'سطح دسترسی اطلاعات';
    protected string $defaultModel = RoleDataScopesModel::class;

    private function surface(): array
    {
        return [
            'own' => 'خود',
            'subordinates' => 'خود و زیرمجموعه‌ها',
            'all' => 'همه',
        ];
    }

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
            //'js/RoleDataScopes/RoleDataScopes'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                'list' => RoleDataScopesModel::query()->get(),
                'surface' => $this->surface()
            ])->display('RoleDataScopes/RoleDataScopes.tpl');
    }

    private function tables(): array
    {
        $table = \Illuminate\Database\Capsule\Manager::select('SHOW TABLES');
        $tables = [];
        foreach ($table as $item) {
//            $tables[] = $item->Tables_in_RRF_FinalArasbOilERP_banana;
            $tables[] = $item->Tables_in_RRF_FinalArasbOilERP_develop;
        }
        return $tables;
    }

    public function addIndex(): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            'js/RoleDataScopes/add-RoleDataScopes'
        ], [
            'css/RoleDataScopes/addAndEditRoleDataScopes'
        ],
            [
                'role' => RoleModel::query()
                    ->select([
                        'id',
                        'title',
                    ])
                    ->get(),
                'table' => $this->tables(),
                'surface' => $this->surface()
            ]
        )->display('RoleDataScopes/add-RoleDataScopes.tpl');
    }

    public function editIndex($id): void
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        //name this model
        view->setModel($this->defaultModel::query()->find($id));
        view->ui([
        ], [
            'css/RoleDataScopes/addAndEditRoleDataScopes'
        ], [
            'role' => RoleModel::query()
                ->select([
                    'id',
                    'title',
                ])->get(),
            'table' => $this->tables(),
            'surface' => $this->surface()
        ])->display('RoleDataScopes/edit-RoleDataScopes.tpl');
    }

    public function add(): void
    {
        csrf->csrfValidate();
        $data = $this->requestArray();
        $this->checkRequired([
            'data' => 'لیست نمیتواند خالی باشد'
        ], $data);
        try {
            foreach ($data['data'] as $item) {
                $get = RoleDataScopesModel::query()
                    ->where('role_id', $item['role_id'])
                    ->where('module_key', $item['module_key'])
                    ->first();
                if (!$get) {
                    RoleDataScopesModel::query()->create($item);
                }
            }
            $this->successCallBack("/RoleDataScopes/addIndex");
        } catch (\Exception $exception) {
            $this->failedCallBack("/RoleDataScopes/addIndex", $exception->getMessage());
        }
    }
}
