<?php

namespace App\Controllers\dashboard;

use App\Controllers\CartableDefinition\CartableDefinition;
use App\Controllers\ProformaInvoice\ProformaInvoice;
use App\Controllers\salesTeam\salesTeam;
use App\Models\AddressAnnouncementModel\AddressAnnouncementModel;
use App\Models\ChequeManagementModel\ChequeManagementModel;
use App\Models\ContactProjectsFollowUpModel\ContactProjectsFollowUpModel;
use App\Models\CustomerContactInformationModel\CustomerContactInformationModel;
use App\Models\PriceSuggestionModel\PriceSuggestionModel;
use App\Models\ProductExitPartsModel\ProductExitPartsModel;
use App\Models\ProductPartModel\ProductPartModel;
use App\Models\ProformaInvoiceDetailsModel\ProformaInvoiceDetailsModel;
use App\Models\ProformaInvoiceModel\ProformaInvoiceModel;
use App\Models\RoleModel\RoleModel;
use App\Models\SaleContractsModel\SaleContractsModel;
use App\Models\SalesTeamModel\SalesTeamModel;
use App\Models\UserModel\UserModel;
use Packages\DataVisibility\DataVisibility;
use SmartyException;
use Exception;

class dashboard
{

    const string singleName = 'داشبورد';
    const string pluralName = 'داشبورد';
    public array $allowShowDashboardRoles = [0, 2, 9];

    /**
     * @throws SmartyException
     * @throws Exception
     */
    public function main(): void
    {
        $invoiceController = new ProformaInvoice();
        $proformaInvoice = ProformaInvoiceModel::query()
            ->where('status', 0)->get();
        $invoiceList = [];
        foreach ($proformaInvoice as $item) {
            $getConfirmUsers = $invoiceController->checkDiscount($item->sale_team_id, $item->invoiceDetail->invoice_sum_discount, $item->invoiceDetail->invoice_sum);
            $createdAt = $item->created_at;
            $diff = time() - strtotime($createdAt);
            if ($diff < 60) {
                $timeAgo = 'همین الان';
            } elseif ($diff < 3600) {
                $timeAgo = floor($diff / 60) . ' دقیقه پیش';
            } elseif ($diff < 86400) {
                $timeAgo = floor($diff / 3600) . ' ساعت پیش';
            } elseif ($diff < 604800) {
                $timeAgo = floor($diff / 86400) . ' روز پیش';
            } else {
                $timeAgo = jdate('Y/m/d', strtotime($createdAt));
            }

            $invoiceList[$getConfirmUsers][] = [
                'title' => 'درخواست تخفیف پیشفاکتور',
                'invoiceId' => $item->id,
                'description' => 'یک پیشفاکتور جدید توسط واحد فروش ثبت شده است.',
                'url' => "/ProformaInvoice/process/$item->id",
                'timeAgo' => $timeAgo
            ];
        }
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        $cartable = new CartableDefinition();
        $dashboardStats = [
            'SalesFunnel' => [
                'followUpCount' => ContactProjectsFollowUpModel::query()->whereDate('created_at', '>=', date("Y/m/d", dateTimeHelper->getFirstDayOfMonth(jdate("m"), jdate("Y"))))->count(),
                'proposalCount' => PriceSuggestionModel::query()->whereDate('created_at', '>=', date("Y/m/d", dateTimeHelper->getFirstDayOfMonth(jdate("m"), jdate("Y"))))->count(),
                'proformaCount' => ProformaInvoiceModel::query()->whereDate('created_at', '>=', date("Y/m/d", dateTimeHelper->getFirstDayOfMonth(jdate("m"), jdate("Y"))))->count(),
                'contractCount' => SaleContractsModel::query()->whereDate('created_at', '>=', date("Y/m/d", dateTimeHelper->getFirstDayOfMonth(jdate("m"), jdate("Y"))))->count(),
            ],
            'today' => [
                'proposalCount' => PriceSuggestionModel::query()->whereDate('created_at', '>=', date("Y/m/d", strtotime('today')))->count(),
                'proformaCount' => ProformaInvoiceModel::query()->whereDate('created_at', '>=', date("Y/m/d", strtotime('today')))->count(),
                'contractCount' => SaleContractsModel::query()->whereDate('created_at', '>=', date("Y/m/d", strtotime('today')))->count(),
                'proformaAmount' => number_format(ProformaInvoiceDetailsModel::query()->whereDate('created_at', '>=', date("Y/m/d", strtotime('today')))->sum('invoice_sum_total')) . ' ریال',
                'contractAmount' => number_format(SaleContractsModel::query()
                        ->join('ProformaInvoice', 'ProformaInvoice.id', '=', 'SaleContracts.proforma_invoice_id')
                        ->join('ProformaInvoiceDetails', 'ProformaInvoiceDetails.proforma_invoice_id', '=', 'ProformaInvoice.id')
                        ->whereDate('SaleContracts.created_at', '>=', date("Y/m/d", strtotime('today')))
                        ->sum('ProformaInvoiceDetails.invoice_sum_total')) . ' ریال'
            ],
            'month' => [
                'proposalCount' => PriceSuggestionModel::query()->whereDate('created_at', '>=', date("Y/m/d", dateTimeHelper->getFirstDayOfMonth(jdate("m"), jdate("Y"))))->count(),
                'proformaCount' => ProformaInvoiceModel::query()->whereDate('created_at', '>=', date("Y/m/d", dateTimeHelper->getFirstDayOfMonth(jdate("m"), jdate("Y"))))->count(),
                'contractCount' => SaleContractsModel::query()->whereDate('created_at', '>=', date("Y/m/d", dateTimeHelper->getFirstDayOfMonth(jdate("m"), jdate("Y"))))->count(),
                'proformaAmount' => number_format(ProformaInvoiceDetailsModel::query()->whereDate('created_at', '>=', date("Y/m/d", dateTimeHelper->getFirstDayOfMonth(jdate("m"), jdate("Y"))))->sum('invoice_sum_total')) . ' ریال',
                'contractAmount' => number_format(SaleContractsModel::query()
                        ->join('ProformaInvoice', 'ProformaInvoice.id', '=', 'SaleContracts.proforma_invoice_id')
                        ->join('ProformaInvoiceDetails', 'ProformaInvoiceDetails.proforma_invoice_id', '=', 'ProformaInvoice.id')
                        ->whereDate('SaleContracts.created_at', '>=', date("Y/m/d", dateTimeHelper->getFirstDayOfMonth(jdate("m"), jdate("Y"))))
                        ->sum('ProformaInvoiceDetails.invoice_sum_total')) . ' ریال'
            ],
            'alarms' => [
                'invoiceValidityCount' => ProformaInvoiceModel::query()->whereDate('day_validity_timestamp', '=', strtotime('+1 day'))->count(),
                'contactFollowUpCount' => CustomerContactInformationModel::query()
                    ->whereHas('projectData')
                    ->whereDoesntHave('projectData.followUpData', function ($query) {
                        $query->whereDate('created_at', '>=', date("Y/m/d", strtotime('today')));
                    })->count(),
                'priceSuggestionUndecidedCount' => ContactProjectsFollowUpModel::query()
                    ->where('FollowUp_action_id', 8)
                    ->whereDoesntHave('followUpActionData')->count(),
                'overdueFollowUpsCount' => ContactProjectsFollowUpModel::query()
                    ->where('next_followUp_date', '<', strtotime('today'))
                    ->whereDoesntHave('followUpActionData')->count(),
            ],
            'cheque' => [
                'overdueCount' => ChequeManagementModel::query()
                    ->whereNotIn('id', function ($query) {
                        $query->select('cheque_management_id')->from('ChequeManagementStatus');
                    })
                    ->where('cheque_deposit_date', '<', strtotime('today'))->count(),
                'overdueSumAmount' => ChequeManagementModel::query()
                    ->whereNotIn('id', function ($query) {
                        $query->select('cheque_management_id')->from('ChequeManagementStatus');
                    })->where('cheque_deposit_date', '<', strtotime('today'))->sum('cheque_amount'),
                'overdueData' => ChequeManagementModel::query()
                    ->whereNotIn('id', function ($query) {
                        $query->select('cheque_management_id')->from('ChequeManagementStatus');
                    })
                    ->where('cheque_deposit_date', '<', strtotime('today'))->limit(3)->orderByDesc('id')->get(),
            ],
            'points' => [
                'noAllocation' => SaleContractsModel::query()
                    ->whereHas('proformaInvoice')
                    ->whereDoesntHave('proformaInvoice.productPart')
                    ->whereDoesntHave('contractStatus')
                    ->count(),
                'watingExit' => ProductPartModel::query()->whereDoesntHave('productExitPart')->count(),
                'watingAddress' => ProductExitPartsModel::query()
                    ->whereDoesntHave('addressAnnouncement')
                    ->count(),
                'watingCargoExit' => AddressAnnouncementModel::query()
                    ->whereDoesntHave('cargoExit')
                    ->count()
            ]
        ];
        $tabData = [
            [
                'persianTitle' => 'کارتابل من',
                'englishTitle' => 'cartable',
                'tabIcon' => 'bx-mail-send',
                'isActive' => true,
                'condition' => true,
                'tabHeaders' => [
                    'عنوان کارتابل',
                    'مرجع',
                    'وضعیت',
                    'درخواست دهنده',
                    'ارجاع دهنده',
                    'تاریخ ارجاع',
                    'ساعت ارجاع',
                    'عملیات',
                ],
                'data' => (function () use ($cartable) {
                    $cartables = $cartable->getAllCartableData();
                    $output = [];
                    foreach ($cartables as $cartableData) {
                        foreach ($cartableData['data'] as $cartableItem) {
                            $model = $cartableData['definitionData']['cartable_model'];

                            $requestModel = $model::query()->find(
                                $cartableItem['dataCartable']['requestId']
                            );

                            $output[] = [
                                'dateSend' => $cartableItem['dataCartable']['dateSend'],
                                'timeSend' => $cartableItem['dataCartable']['timeSend'],
                                'description' => $cartableItem['dataCartable']['description'],
                                'viewAddress' => $this->resolveCartableSchema(
                                    $cartableData['definitionData']['view_address'],
                                    $cartableItem['dataCartable']['requestData']
                                ),
                                'reference' => $this->resolveCartableSchema(
                                    $cartableData['definitionData']['reference_schema'],
                                    $requestModel
                                ),
                                'cartableData' => [
                                    'definitionId' => $cartableData['definitionData']['id'],
                                    'persianTitle' => $cartableData['definitionData']['form_persian_title'],
                                    'requestId' => $cartableItem['dataCartable']['requestId'],
                                ],
                                'statusData' => [
                                    'code' => $cartableItem['dataCartable']['statusCode'],
                                    'title' => $cartableItem['dataCartable']['statusName'],
                                ],
                                'senderData' => [
                                    'userId' => $cartableItem['dataCartable']['userSenderId'],
                                    'userFullName' => $cartableItem['dataCartable']['userSenderName'],
                                ],
                                'requesterData' => [
                                    'userId' => $cartableItem['dataCartable']['userRequestId'],
                                    'userFullName' => $cartableItem['dataCartable']['userRequestName'],
                                ],
                            ];
                        }
                    }
                    return $output;
                })()
            ],
            [
                'persianTitle' => 'خروج بار',
                'englishTitle' => 'exitCargoCartable',
                'tabIcon' => 'bx-car',
                'isActive' => false,
                'condition' => (function () {
                    $roleIds = [8];
                    if (in_array(userObject()->roleId, $roleIds)) {
                        return true;
                    }
                    return false;
                })(),
                'tabHeaders' => [
                    'عنوان کارتابل',
                    'وضعیت',
                    'درخواست دهنده',
                    'تاریخ ارجاع',
                    'ساعت ارجاع',
                    'عملیات',
                ],
                'data' => (function () use ($cartable) {
                    $cartables = $cartable->getAllCartableData();
                    $output = [];
//                    foreach ($cartables as $cartableData) {
//                        foreach ($cartableData['data'] as $cartableItem) {
//                            $output[] = [
//                                'dateSend' => $cartableItem['dataCartable']['dateSend'],
//                                'timeSend' => $cartableItem['dataCartable']['timeSend'],
//                                'description' => $cartableItem['dataCartable']['description'],
//                                'viewAddress' => preg_replace_callback(
//                                    '/\{(\w+)\}/',
//                                    fn($matches) => $cartableItem['dataCartable']['requestData'][$matches[1]] ?? $matches[0],
//                                    $cartableData['definitionData']['view_address']
//                                ),
//                                'cartableData' => [
//                                    'definitionId' => $cartableData['definitionData']['id'],
//                                    'persianTitle' => $cartableData['definitionData']['form_persian_title'],
//                                    'requestId' => $cartableItem['dataCartable']['requestId'],
//                                ],
//                                'statusData' => [
//                                    'code' => $cartableItem['dataCartable']['statusCode'],
//                                    'title' => $cartableItem['dataCartable']['statusName'],
//                                ],
//                                'senderData' => [
//                                    'userId' => $cartableItem['dataCartable']['userSenderId'],
//                                    'userFullName' => $cartableItem['dataCartable']['userSenderName'],
//                                ],
//                                'requesterData' => [
//                                    'userId' => $cartableItem['dataCartable']['userRequestId'],
//                                    'userFullName' => $cartableItem['dataCartable']['userRequestName'],
//                                ],
//                            ];
//                        }
//                    }
                    return $output;
                })()
            ]
        ];
        $contracts = SaleContractsModel::query()
            ->with([
                'proformaInvoice.company',
                'proformaInvoice.contact',
                'proformaInvoice.expert',
                'proformaInvoice.productPart',
                'proformaInvoice.exitProductData',
                'proformaInvoice.exitProductData.addressAnnouncement',
                'proformaInvoice.exitProductData.addressAnnouncement.cargoExit',
            ])
            ->orderByDesc('created_at')
            ->whereDoesntHave('contractStatus')
            ->limit(6)
            ->get();
        foreach ($contracts as $contract) {
            $proforma = $contract->proformaInvoice;
            $hasAllocation = $proforma && $proforma->productPart->isNotEmpty();
            $hasExitAnnouncement = $proforma && $proforma->exitProductData->isNotEmpty();
            $hasAddressAnnouncement = $proforma && $proforma->exitProductData->contains(fn($item) => $item->addressAnnouncement !== null);
            $hasCargoExit = $proforma && $proforma->exitProductData->contains(fn($item) => $item->addressAnnouncement?->cargoExit !== null);
            if ($hasCargoExit) {
                $contract->current_stage = 'خروج بار انجام شده';
                $contract->stage_color = 'success';
            } elseif ($hasAddressAnnouncement) {
                $contract->current_stage = 'در انتظار خروج بار';
                $contract->stage_color = 'info';
            } elseif ($hasExitAnnouncement) {
                $contract->current_stage = 'در انتظار اعلام آدرس';
                $contract->stage_color = 'warning';
            } elseif ($hasAllocation) {
                $contract->current_stage = 'در انتظار اعلام خروج';
                $contract->stage_color = 'warning';
            } else {
                $contract->current_stage = 'در انتظار تخصیص محصول';
                $contract->stage_color = 'danger';
            }
        }

//        var_print($tabData);
//        die();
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
            'vendors/js/charts/apexcharts4.min',
            'iranMap/jsMap/highmaps',
            'iranMap/jsMap/exporting',
            'js/dashboard/dashboard',
        ],
            [
                'iranMap/cssMap/mapStyle',
                'vendors/css/tables/datatable/datatables.min',
                'vendors/css/charts/apexcharts4.min',
                'css/topBar/topBar',
                'css/dashboard/dashboard',
            ],
            [
                'user' => UserModel::query()->find(userObject()->userId),
                'role' => RoleModel::query()->find(userObject()->userId),
                'tabData' => array_map(static function (array $item): array {
                    usort($item['data'], static fn($a, $b) => [$b['dateSend'], $b['timeSend']] <=> [$a['dateSend'], $a['timeSend']]
                    );

                    return $item;
                }, $tabData),
                'labelColorData' => [
                    0 => 'bg-rgba-info',
                    1 => 'bg-rgba-success',
                    2 => 'bg-rgba-danger',
                    3 => 'bg-rgba-warning',
                ],
                'dashboardStats' => $dashboardStats,
                'contracts' => $contracts,
                'allowShowDashboardRoles' => $this->allowShowDashboardRoles,
                'invoiceListNotification' => $invoiceList
            ]
        )->display('dashboard/dashboard.tpl');
    }

    private function resolveCartableSchema(?string $schema, mixed $data): string
    {
        return preg_replace_callback(
            '/\{(\w+(?:->\w+)*)\}/',
            static function ($matches) use ($data) {
                $value = $data;

                foreach (explode('->', $matches[1]) as $key) {
                    if (is_array($value)) {
                        $value = $value[$key] ?? null;
                    } elseif (is_object($value)) {
                        $value = $value->{$key} ?? null;
                    } else {
                        return '';
                    }

                    if (is_null($value)) {
                        return '';
                    }
                }

                return is_scalar($value) ? (string)$value : '';
            },
            $schema ?? ''
        );
    }
}
