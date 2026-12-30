<?php

namespace App\Controllers\Officialinvoices;

use App\Controllers\scheme\ControllerScheme;
use App\Models\OfficialInvoicesActionsModel\OfficialInvoicesActionsModel;
use App\Models\OfficialinvoicesModel\OfficialinvoicesModel;
use App\Models\ProductExitPartItemsModel\ProductExitPartItemsModel;
use App\Models\ProductExitPartsModel\ProductExitPartsModel;
use Matrix\Exception;
use Packages\Http\Response;

class Officialinvoices extends ControllerScheme
{
    const string singleName = 'فاکتور رسمی';
    const string pluralName = 'فاکتورهای رسمی';
    protected string $defaultModel = OfficialinvoicesModel::class;


    public function main(): void
    {
        $_ENV['APP_DEBUG'] = 1;
        $query = ProductExitPartsModel::query()
            ->whereHas('addressAnnouncement.cargoExit')
            ->get();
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
            'js/Officialinvoices/Officialinvoices'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                'list' => $query,
            ])->display('Officialinvoices/Officialinvoices.tpl');
    }

    public function taxCodeSubmit(): void
    {


        $data = $this->requestArray();

        try {

            $this->checkRequired([
                'statusType' => 'نوع کد را انتخاب کنید',
                'inputCode' => 'کد موردنظر را وارد کنید',
                'exitId' => 'شناسه خروج کالا الزامی است',
            ], $data);

            $field = match ((string)$data['statusType']) {
                '1' => 'trade_comprehensive_code',
                '2' => 'tax_code',
                default => null,
            };

            if (!$field) {
                Response::error('نوع کد نامعتبر است');
            }

            ProductExitPartsModel::query()->findOrFail($data['exitId']);

            $exists = OfficialInvoicesActionsModel::query()
                ->where($field, $data['inputCode'])
                ->where('product_exit_part_id', '!=', $data['exitId'])
                ->exists();

            if ($exists) {
                Response::error('این کد قبلاً برای خروج کالای دیگری ثبت شده است');
            }
            OfficialInvoicesActionsModel::query()->updateOrCreate(
                [
                    'product_exit_part_id' => $data['exitId'],
                ],
                [
                    'user_id' => userObject()->userId,
                    $field => $data['inputCode'],
                ]
            );
            Response::success(message: 'اطلاعات با موفقیت ثبت شد');
        } catch (Exception $exception) {
            Response::error($exception);
        }


    }
}
