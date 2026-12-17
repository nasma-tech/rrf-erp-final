<?php

namespace App\Controllers\CartableManagement;

use App\Controllers\scheme\ControllerScheme;
use App\Models\CartableDefinitionModel\CartableDefinitionModel;
use Packages\Cartable\Cartable;

class CartableManagement extends ControllerScheme
{
    const string singleName = '';
    const string pluralName = '';
    protected string|bool $defaultModel = false;

    public function main()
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
            //'js/CartableManagement/CartableManagement'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                //vars
            ])->display('CartableManagement/CartableManagement.tpl');
    }

    public function addIndex()
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            //'js/CartableManagement/add-CartableManagement'
        ], [],
            [//vars
            ]
        )->display('CartableManagement/add-CartableManagement.tpl');
    }

    public function editIndex($id)
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        //name this model
        view->setModel();
        view->ui([
            //'js/CartableManagement/edit-CartableManagement'
        ], [], [
            //var
        ])->display('CartableManagement/edit-CartableManagement.tpl');
    }

    /**
     * @throws \Exception
     */
    public function submitCartableForm(): void
    {
        csrf->csrfValidate();
        $output = $this->defaultOutput();
        $data = $this->requestArray();

        $needle = [
            "definitionId",
            "requestId"
        ];

        if (validator->validateRequestsData($needle)) {
            $output = $this->submitCartable($data['requestId'], $data['definitionId'], $data['description'] ?? '');
        }
        echo json_encode($output, JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE);
    }

    /**
     * @throws \Exception
     * submit cartable
     */
    public function submitCartable(
        int     $requestId,
        int     $definitionId,
        ?string $description
    ): array
    {
        $output = $this->defaultOutput();

        $getDefinitionData = CartableDefinitionModel::query()->find($definitionId);

        if ($getDefinitionData) {
            $cartable = new Cartable(new $getDefinitionData->cartable_model(), $requestId);

            $cartable->submitCartable(trim($description));

            $output = $this->successOutput('ارسال به کارتابل با موفقیت انجام شد');
        }
        return $output;
    }

    /**
     * @throws \Exception
     */
    public function actionCartableForm(): void
    {
        csrf->csrfValidate();
        $output = $this->defaultOutput();
        $data = $this->requestArray();

        $needle = [
            "action",
            "definitionId",
            "requestId"
        ];

        if (validator->validateRequestsData($needle)) {
            $output = $this->actionCartable($data['requestId'], $data['definitionId'], $data['action'], $data['description'] ?? '');
        }
        echo json_encode($output, JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE);
    }

    /**
     * @throws \Exception
     */
    public function actionCartable(
        int     $requestId,
        int     $definitionId,
        string  $action,
        ?string $description
    ): array
    {

        $output = $this->defaultOutput();

        $getDefinitionData = CartableDefinitionModel::query()->find($definitionId);

        if ($getDefinitionData) {

            $cartable = new Cartable(new $getDefinitionData->cartable_model(), $requestId);

            $getCartableCirculationLog = $cartable->getCartableCirculationLog();

            $lastLog = $getCartableCirculationLog['lastLog'] ?? [];

            if ($lastLog['userId'] === userObject()->userId) {

                $status = match ($action) {
                    "approve" => boolval($cartable->confirmCartable($description)),
                    'reject' => boolval($cartable->unConfirmCartable($description)),
                    default => throw new \Exception('action not found'),
                };

                if ($status) {
                    $output = $this->successOutput('عملیات با موفقیت انجام شد');
                }
            } else {
                $output['message'] = 'عملیات برای شخص مورد نظر در دسترس نیست';
            }

        }

        return $output;
    }
}
