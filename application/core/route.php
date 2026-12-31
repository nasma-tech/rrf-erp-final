<?php

use App\Controllers\auth\auth;
use App\Controllers\CartableDefinition\cities\cities;
use App\Controllers\colors\colors;
use App\Controllers\countries\countries;
use App\Controllers\CustomerContactInformation\CustomerContactInformation;
use App\Controllers\dashboard\dashboard;
use App\Controllers\login\login;
use App\Controllers\login\MenuList\MenuList;
use App\Controllers\roles\roles;
use App\Controllers\states\states;
use App\Controllers\Units\Units;
use App\Controllers\users\users;
use App\Controllers\WarehouseInventory\WarehouseInventory;
use App\Controllers\WorkGroups\WorkGroups;
use Packages\View\handleHttpErrorView;

$router = new \Bramus\Router\Router();


//baseRoute

$router->before('GET|POST|PUT|PATCH|DELETE', '/.*', function () {
    $uri = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH) ?? '/';
    $uri = strtolower('/' . trim($uri, '/'));
    $freeRoutes = ['/login', '/auth/authentication'];
    $isFreeRoute = in_array($uri, $freeRoutes, true);
    $isApiRoute = ($uri === '/webapi' || str_starts_with($uri, '/webapi/'));
    if ($isFreeRoute || $isApiRoute) {
        return;
    }
    $isAuthenticated = (isset($_SESSION['userId']) && is_numeric($_SESSION['userId']) && (int)$_SESSION['userId'] > 0);

    if (!$isAuthenticated) {
        $isAjax = isAjaxRequest();
        if ($isAjax) {
            http_response_code(401);
            header('Content-Type: application/json; charset=utf-8');
            echo json_encode([
                'success' => false,
                'error' => 'unauthorized',
                'message' => 'Authentication required.'
            ], JSON_UNESCAPED_UNICODE);

        } else {
            header('Location: /login', true, 302);
        }
        exit();
    }
});

$router->get('/', function () {
    header('location: /dashboard/main');
});
$router->set404(function () {
    if (isAjaxRequest()) {
        http_response_code(404);
    } else {
        handleHttpErrorView::handle(404);
    }
});
$router->get('/login', function () {
    $main = new login();
    $main->main();
});
$router->get('/logout', function () {
    session_destroy();
    header('location:/login');
});
$router->get('/notAccess', function () {
    handleHttpErrorView::handle(403);
});
$router->get('/Profile', function () {
    view->ui([], [
        'css/profile/profile'
    ])->display('view/Profile/Profile.tpl');
});

//baseRoute
$router->mount('/auth', function () use ($router) {
    dynamicRoute($router, auth::class, [
        [
            'method' => 'POST',
            'path' => '/authentication',
            'action' => 'authentication'
        ]
    ]);
});
$router->mount('/dashboard', function () use ($router) {
    dynamicRoute($router, dashboard::class);
});
$router->mount('/users', function () use ($router) {
    dynamicRoute($router, users::class, [
        [
            'method' => 'GET',
            'path' => '/getUsersForm',
            'action' => 'getUsersForm'
        ],
        [
            'method' => 'POST',
            'path' => '/getUsersForm',
            'action' => 'getUsersForm'
        ]
    ]);
});
$router->mount('/roles', function () use ($router) {
    dynamicRoute($router, roles::class);
});
$router->mount('/MenuList', function () use ($router) {
    dynamicRoute($router, MenuList::class, [
        [
            'method' => 'POST',
            'path' => 'getIconsList',
            'action' => 'getIconsList'
        ]
    ]);
});
$router->mount('/countries', function () use ($router) {
    dynamicRoute($router, countries::class, [
        [
            'method' => 'GET',
            'path' => '/getCountryData(/\d+)',
            'action' => 'getCountryData'
        ],
    ]);
});
$router->mount('/states', function () use ($router) {
    dynamicRoute($router, states::class, [
        [
            'method' => 'GET',
            'path' => '/getMapInfo',
            'action' => 'getMapInfo'
        ],
        [
            'method' => 'GET',
            'path' => '/getStates(/\d+)',
            'action' => 'getStates'
        ],
        [
            'method' => 'GET',
            'path' => '/getStatesFilterByCountry',
            'action' => 'getStatesFilterByCountry'
        ]
    ]);
});
$router->mount('/cities', function () use ($router) {
    dynamicRoute($router, cities::class, [
        [
            'method' => 'POST',
            'path' => '/getFilterCities',
            'action' => 'getFilterCities'
        ],
        [
            'method' => 'GET',
            'path' => '/getFilterCities',
            'action' => 'getFilterCities'
        ],
        [
            'method' => 'GET',
            'path' => '/getMapInfo',
            'action' => 'getMapInfo'
        ]
    ]);
});
$router->mount('/Units', function () use ($router) {
    dynamicRoute($router, Units::class, [
        [
            'method' => 'GET',
            'path' => "/findOneFilterUnit",
            'action' => 'findOneFilterUnit'
        ],
        [
            'method' => 'GET',
            'path' => "/getUnits",
            'action' => 'getUnits'
        ]
    ]);
});
$router->mount('/colors', function () use ($router) {
    dynamicRoute($router, colors::class);
});
$router->mount('/CartableDefinition', function () use ($router) {
    dynamicRoute($router, App\Controllers\CartableDefinition\CartableDefinition::class, [
        [
            'method' => 'POST',
            'path' => '/getPermissionList',
            'action' => 'getPermissionList'
        ]
    ]);
});
$router->mount('/CartableManagement', function () use ($router) {
    dynamicRoute($router, App\Controllers\CartableManagement\CartableManagement::class, [
        [
            'method' => 'POST',
            'path' => '/submitCartableForm',
            'action' => 'submitCartableForm'
        ],
        [
            'method' => 'POST',
            'path' => '/actionCartableForm',
            'action' => 'actionCartableForm'
        ]
    ]);
});
//baseRoute


$router->mount('/IssuingPlace', function () use ($router) {
    dynamicRoute($router, App\Controllers\IssuingPlace\IssuingPlace::class, [
        [
            'method' => 'GET',
            'path' => '/filter',
            'action' => 'filter'
        ]
    ]);
});
$router->mount('/UserContactTypes', function () use ($router) {
    dynamicRoute($router, App\Controllers\UserContactTypes\UserContactTypes::class);
});
$router->mount('/Products', function () use ($router) {
    dynamicRoute($router, App\Controllers\Products\Products::class, [
        [
            'method' => 'GET',
            'path' => '/getProductData',
            'action' => 'getProductData'
        ],
        [
            'method' => 'POST',
            'path' => '/getProductsFilterForm',
            'action' => 'getProductsFilterForm'
        ],
        [
            'method' => 'GET',
            'path' => '/getProductDataFilterByBrand',
            'action' => 'getProductDataFilterByBrand'
        ],
        [
            'method' => 'POST',
            'path' => '/createOrChange',
            'action' => 'createOrChange'
        ],
    ]);
});
$router->mount('/ProductGroup', function () use ($router) {
    dynamicRoute($router, App\Controllers\ProductGroup\ProductGroup::class);
});
$router->mount('/ProductGrad', function () use ($router) {
    dynamicRoute($router, App\Controllers\ProductGrad\ProductGrad::class, [
        [
            'method' => 'GET',
            'path' => '/edit',
            'action' => 'edit'
        ]
    ]);
});
$router->mount('/brands', function () use ($router) {
    dynamicRoute($router, App\Controllers\brands\brands::class, [
        [
            'method' => 'GET',
            'path' => '/getBrandData/(\d+)',
            'action' => 'getBrandData'
        ]
    ]);
});
$router->mount('/ProductQualities', function () use ($router) {
    dynamicRoute($router, App\Controllers\ProductQualities\ProductQualities::class);
});
$router->mount('/ProductsPriceList', function () use ($router) {
    dynamicRoute($router, App\Controllers\ProductsPriceList\ProductsPriceList::class);
});
$router->mount('/ProformaInvoice', function () use ($router) {
    dynamicRoute($router, \App\Controllers\ProformaInvoice\ProformaInvoice::class, [
        [
            'method' => 'GET',
            'path' => "/process(/\d+)?",
            'action' => 'process'
        ],
        [
            'method' => 'GET',
            'path' => '/createProformaInvoice(/\d+)',
            'action' => 'createProformaInvoice'
        ],
        [
            'method' => 'POST',
            'path' => '/addExitDocument(/\d+)',
            'action' => 'addExitDocument'
        ],
        [
            'method' => 'POST',
            'path' => '/AddressAnnouncement(/\d+)',
            'action' => 'AddressAnnouncement'
        ], [
            'method' => 'POST',
            'path' => '/outboundConfirmFile',
            'action' => 'outboundConfirmFile'
        ],
        [
            'method' => 'POST',
            'path' => '/removeProductRow',
            'action' => 'removeProductRow'
        ],
        [
            'method' => 'POST',
            'path' => '/inventoryInquiryByInvoiceForm',
            'action' => 'inventoryInquiryByInvoiceForm'
        ],
        [
            'method' => 'POST',
            'path' => '/addProductPartForm(/\d+)',
            'action' => 'addProductPartForm'
        ],
        [
            'method' => 'GET',
            'path' => '/ExportInvoice(/\d+)',
            'action' => 'ExportInvoice'
        ],
        [
            'method' => 'GET',
            'path' => '/getInvoiceList',
            'action' => 'getInvoiceList'
        ],
        [
            'method' => 'POST',
            'path' => "/quickPackagingConversionForm",
            'action' => 'quickPackagingConversionForm'
        ],
        [
            'method' => 'POST',
            'path' => "/approveInvoice",
            'action' => 'approveInvoice'
        ]
    ]);
});
$router->mount('/Companies', function () use ($router) {
    dynamicRoute($router, App\Controllers\Companies\Companies::class, [
        [
            'method' => 'POST',
            'path' => '/addCompanies',
            'action' => 'addCompanies'
        ],
        [
            'method' => 'GET',
            'path' => '/findCompanies',
            'action' => 'findCompanies'
        ],
        [
            'method' => 'GET',
            'path' => '/getCompanies',
            'action' => 'getCompanies'
        ]
    ]);
});
$router->mount('/ProductCategories', function () use ($router) {
    dynamicRoute($router, App\Controllers\ProductCategories\ProductCategories::class);
});
$router->mount('/MeasurementUnit', function () use ($router) {
    dynamicRoute($router, App\Controllers\MeasurementUnit\MeasurementUnit::class);
});
$router->mount('/ContactPhoneLabel', function () use ($router) {
    dynamicRoute($router, App\Controllers\ContactPhoneLabel\ContactPhoneLabel::class, [
        [
            'method' => 'GET',
            'path' => "/getContactPhoneLabel",
            'action' => 'getContactPhoneLabel'
        ]
    ]);
});
$router->mount('/IndustryType', function () use ($router) {
    dynamicRoute($router, App\Controllers\IndustryType\IndustryType::class);
});
$router->mount('/CustomerContactInformation', function () use ($router) {
    dynamicRoute($router, CustomerContactInformation::class, [
        [
            'method' => 'GET',
            'path' => '/contactDetail(/\d+)?',
            'action' => 'contactDetail'
        ],
        [
            'method' => 'GET',
            'path' => '/contactDetailCall(/\w+)?',
            'action' => 'contactDetailCall'
        ],
        [
            'method' => 'GET',
            'path' => '/contactsList',
            'action' => 'contactsList'
        ]
    ]);
});
$router->mount('/CarsGroup', function () use ($router) {
    dynamicRoute($router, App\Controllers\CarsGroup\CarsGroup::class, [
        [
            'method' => 'GET',
            'path' => "/getCarGroups",
            'action' => 'getCarGroups'
        ]
    ]);
});
$router->mount('/CarsBrand', function () use ($router) {
    dynamicRoute($router, App\Controllers\CarsBrand\CarsBrand::class, [
        [
            'method' => 'GET',
            'path' => "/getCarBrands",
            'action' => 'getCarBrands'
        ]
    ]);
});
$router->mount('/CarsModel', function () use ($router) {
    dynamicRoute($router, App\Controllers\CarsModel\CarsModel::class, [
        [
            'method' => 'GET',
            'path' => "/getCarModel",
            'action' => 'getCarModel'
        ]
    ]);
});
$router->mount('/CarsTip', function () use ($router) {
    dynamicRoute($router, App\Controllers\CarsTip\CarsTip::class, [
        [
            'method' => 'GET',
            'path' => "/getCarTips",
            'action' => 'getCarTips'
        ]
    ]);
});
$router->mount('/FollowUpActionsTitle', function () use ($router) {
    dynamicRoute($router, App\Controllers\FollowUpActionsTitle\FollowUpActionsTitle::class);
});
$router->mount('/FollowUpActionsTitle', function () use ($router) {
    dynamicRoute($router, App\Controllers\FollowUpActionsTitle\FollowUpActionsTitle::class);
});
$router->mount('/ContactPhones', function () use ($router) {
    dynamicRoute($router, App\Controllers\ContactPhones\ContactPhones::class, [
        [
            'method' => 'POST',
            'path' => "/checkNumberInput",
            'action' => 'checkNumberInput'
        ]
    ]);
});
$router->mount('/Companies', function () use ($router) {
    dynamicRoute($router, App\Controllers\Companies\Companies::class, [
        [
            'method' => 'POST',
            'path' => "/addCompanies",
            'action' => 'addCompanies'
        ]
    ]);
});
$router->mount('/ContactProjects', function () use ($router) {
    dynamicRoute($router, App\Controllers\ContactProjects\ContactProjects::class, [
        [
            'method' => 'GET',
            'path' => "/ContactProjectDetail(/\d+)",
            'action' => 'ContactProjectDetail'
        ]
    ]);
});
$router->mount('/ContactProjectsFollowUp', function () use ($router) {
    dynamicRoute($router, App\Controllers\ContactProjectsFollowUp\ContactProjectsFollowUp::class, [
        [
            'method' => 'POST',
            'path' => '/followUpActionSubmit',
            'action' => 'followUpActionSubmit'
        ]
    ]);
});
$router->mount('/SocialNetworksList', function () use ($router) {
    dynamicRoute($router, App\Controllers\SocialNetworksList\SocialNetworksList::class, [
        [
            'method' => 'GET',
            'path' => "/getSocialNetworkList",
            'action' => 'getSocialNetworkList'
        ]
    ]);
});
$router->mount('/ContactsGroup', function () use ($router) {
    dynamicRoute($router, App\Controllers\ContactsGroup\ContactsGroup::class, [
        [
            'method' => 'GET',
            'path' => "/getContactsGroup",
            'action' => 'getContactsGroup'
        ]
    ]);
});
$router->mount('/ContactAcquisitionSources', function () use ($router) {
    dynamicRoute($router, App\Controllers\ContactAcquisitionSources\ContactAcquisitionSources::class, [
        [
            'method' => 'GET',
            'path' => "/getContactAcquisitionSources",
            'action' => 'getContactAcquisitionSources'
        ]
    ]);
});
$router->mount('/WorkGroups', function () use ($router) {
    dynamicRoute($router, WorkGroups::class, [
        [
            'method' => 'GET',
            'path' => '/getWorkGroupsIndex',
            'action' => 'getWorkGroupsIndex'
        ],
        [
            'method' => 'POST',
            'path' => '/getWorkGroupsIndex',
            'action' => 'getWorkGroupsIndex'
        ]
    ]);
});
$router->mount('/Warehouses', function () use ($router) {
    dynamicRoute($router, App\Controllers\Warehouses\Warehouses::class, [
        [
            'method' => 'POST',
            'path' => "/getWarehouseKeepers",
            'action' => 'getWarehouseKeepers'
        ],
        [
            'method' => 'POST',
            'path' => "/addTeam",
            'action' => 'addTeam'
        ],
    ]);
});
$router->mount('/PriceSuggestion', function () use ($router) {
    dynamicRoute($router, App\Controllers\PriceSuggestion\PriceSuggestion::class, [
        [
            'method' => 'GET',
            'path' => "/createPriceSuggestion/(\d+)/(\d+)",
            'action' => 'createPriceSuggestion'
        ],
        [
            'method' => 'GET',
            'path' => "/editPriceSuggestion/(\d+)",
            'action' => 'editPriceSuggestion'
        ],
        [
            'method' => 'POST',
            'path' => "/updatePriceSuggestion/(\d+)",
            'action' => 'updatePriceSuggestion'
        ],
        [
            'method' => 'POST',
            'path' => "/removeProductRow",
            'action' => 'removeProductRow'
        ],
        [
            'method' => 'GET',
            'path' => '/ExportSuggestion(/\d+)',
            'action' => 'ExportSuggestion'
        ],
        [
            'method' => 'GET',
            'path' => "/GetChargesDeductionsList/(\d+)",
            'action' => 'GetChargesDeductionsList'
        ]
    ]);
});
$router->mount('/ChargesDeductions', function () use ($router) {
    dynamicRoute($router, App\Controllers\ChargesDeductions\ChargesDeductions::class);
});
$router->mount('/ProformaInvoiceSettings', function () use ($router) {
    dynamicRoute($router, App\Controllers\ProformaInvoiceSettings\ProformaInvoiceSettings::class, [
        [
            'method' => 'GET',
            'path' => "/getChargesDeductionsSetting",
            'action' => 'getChargesDeductionsSetting'
        ],
        [
            'method' => 'GET',
            'path' => "/getProformaInvoiceSettings",
            'action' => 'getProformaInvoiceSettings'
        ]
    ]);
});
$router->mount('/salesTeam', function () use ($router) {
    dynamicRoute($router, App\Controllers\salesTeam\salesTeam::class, [
        [
            'method' => 'GET',
            'path' => "/permissions/(\d+)",
            'action' => 'permissionIndex'
        ],
        [
            'method' => 'GET',
            'path' => "/getSalesTeamPermissionBradsByteam/(\d+)",
            'action' => 'getSalesTeamPermissionBradsByteam'
        ],
        [
            'method' => 'POST',
            'path' => "/getSalePermissionBrands",
            'action' => 'getSalePermissionBrands'
        ],
        [
            'method' => 'POST',
            'path' => "/getSalePermissionProducts",
            'action' => 'getSalePermissionProducts'
        ],
        [
            'method' => 'POST',
            'path' => "/getSalePermissionProductsForTeam",
            'action' => 'getSalePermissionProductsForTeam'
        ],
        [
            'method' => 'GET',
            'path' => "/addGroupIndex",
            'action' => 'addGroupIndex'
        ],
        [
            'method' => 'POST',
            'path' => "/addGroup",
            'action' => 'addGroup'
        ],
        [
            'method' => 'GET',
            'path' => "/getGroupData/(\d+)",
            'action' => 'getGroupData'
        ],
        [
            'method' => 'GET',
            'path' => "/addTeamIndex/(\d+)",
            'action' => 'addTeamIndex'
        ],
        [
            'method' => 'POST',
            'path' => "/addTeam",
            'action' => 'addTeam'
        ],
        [
            'method' => 'POST',
            'path' => "/deleteSalesTeam",
            'action' => 'deleteSalesTeam'
        ],
        [
            'method' => 'POST',
            'path' => "/saveSalePermissions",
            'action' => 'saveSalePermissions'
        ],
        [
            'method' => 'GET',
            'path' => "/checkGroupTeam/(\d+)",
            'action' => 'checkGroupTeam'
        ],
        [
            'method' => 'GET',
            'path' => "/deleteGroup/(\d+)",
            'action' => 'deleteGroup'
        ],
        [
            'method' => 'GET',
            'path' => "/editGroupIndex/(\d+)",
            'action' => 'editGroupIndex'
        ],
        [
            'method' => 'GET',
            'path' => "/teamSetting/(\d+)",
            'action' => 'teamSetting'
        ],
        [
            'method' => 'GET',
            'path' => "/addSalesTeamSetting/(\d+)",
            'action' => 'addSalesTeamSetting'
        ],
        [
            'method' => 'POST',
            'path' => "/discountPolicy",
            'action' => 'discountPolicy'
        ]
    ]);
});
$router->mount('/PaymentManagement', function () use ($router) {
    dynamicRoute($router, App\Controllers\PaymentManagement\PaymentManagement::class, [
        [
            'method' => 'GET',
            'path' => '/getPayments',
            'action' => 'getPayments'
        ],
        [
            'method' => 'GET',
            'path' => '/getRemainingPayment',
            'action' => 'getRemainingPayment'
        ],
        [
            'method' => 'GET',
            'path' => '/viewIndex/(\d+)',
            'action' => 'viewIndex'
        ],
        [
            'method' => 'GET',
            'path' => '/getPaymentType',
            'action' => 'getPaymentType'
        ]
    ]);
});
$router->mount('/BankAccount', function () use ($router) {
    dynamicRoute($router, App\Controllers\BankAccount\BankAccount::class, [
        [
            'method' => 'GET',
            'path' => "/getAllBankAccountList",
            'action' => 'getAllBankAccountList'
        ]
    ]);
});
$router->mount('/PaymentMethod', function () use ($router) {
    dynamicRoute($router, App\Controllers\PaymentMethod\PaymentMethod::class, [
        [
            'method' => 'GET',
            'path' => "/getPaymentMethod",
            'action' => 'getPaymentMethod'
        ]
    ]);
});
$router->mount('/BankList', function () use ($router) {
    dynamicRoute($router, App\Controllers\BankList\BankList::class);
});
$router->mount('/WarehouseUsageTypes', function () use ($router) {
    dynamicRoute($router, App\Controllers\WarehouseUsageTypes\WarehouseUsageTypes::class);
});
$router->mount('/PaymentAllocation', function () use ($router) {
    dynamicRoute($router, App\Controllers\PaymentAllocation\PaymentAllocation::class, [
        [
            'method' => 'POST',
            'path' => '/submitPaymentAllocation',
            'action' => 'submitPaymentAllocation'
        ],
        [
            'method' => 'POST',
            'path' => '/allocationPaymentInPaymentManagement',
            'action' => 'allocationPaymentInPaymentManagement'
        ]
    ]);
});
$router->mount('/EntryWarehouse', function () use ($router) {
    dynamicRoute($router, App\Controllers\EntryWarehouse\EntryWarehouse::class, [
        [
            'method' => 'POST',
            'path' => '/EntryWarehouseEdit/(\d+)',
            'action' => 'EntryWarehouseEdit'
        ], [
            'method' => 'GET',
            'path' => '/getPackageByProduct/(\d+)',
            'action' => 'getPackageByProduct'
        ],
        [
            'method' => 'POST',
            'path' => '/EntryWarehouseDelete/(\d+)',
            'action' => 'EntryWarehouseDelete'
        ], [
            'method' => 'POST',
            'path' => "/FindAllProduct",
            'action' => 'FindAllProduct'
        ],
    ]);
});
$router->mount('/ExitWarehouse', function () use ($router) {
    dynamicRoute($router, App\Controllers\ExitWarehouse\ExitWarehouse::class);
});
$router->mount('/WarehouseInventory', function () use ($router) {
    dynamicRoute($router, App\Controllers\WarehouseInventory\WarehouseInventory::class, [
        [
            'method' => 'POST',
            'path' => "/checkProductAvailabilityForm",
            'action' => 'checkProductAvailabilityForm'
        ],
        [
            'method' => 'POST',
            'path' => "/main",
            'action' => 'getReportForm'
        ]
    ]);
});
$router->mount('/marketers', function () use ($router) {
    dynamicRoute($router, App\Controllers\marketers\marketers::class, [
        [
            'method' => 'GET',
            'path' => "/MarketerData",
            'action' => 'MarketerData'
        ], [
            'method' => 'POST',
            'path' => "/addMarketerGroup",
            'action' => 'addMarketerGroup'
        ], [
            'method' => 'GET',
            'path' => "/editMarketeGroup/(\d+)",
            'action' => 'editMarketeGroup'
        ]
    ]);
});
$router->mount('/SaleContracts', function () use ($router) {
    dynamicRoute($router, App\Controllers\SaleContracts\SaleContracts::class, [
        [
            'method' => 'POST',
            'path' => '/convertToContract',
            'action' => 'convertToContract'
        ],
        [
            'method' => 'POST',
            'path' => '/closeContract',
            'action' => 'closeContract'
        ],
        [
            'method' => 'GET',
            'path' => '/saleContractDetail/(\d+)',
            'action' => 'saleContractDetail'
        ]
    ]);
});
$router->mount('/AddendumSaleContracts', function () use ($router) {
    dynamicRoute($router, App\Controllers\AddendumSaleContracts\AddendumSaleContracts::class);
});
$router->mount('/ProductPart', function () use ($router) {
    dynamicRoute($router, App\Controllers\ProductPart\ProductPart::class, [
        [
            'method' => 'POST',
            'path' => '/removeProductPartForm/(\d+)',
            'action' => 'removeProductPartForm'
        ]
    ]);
});
$router->mount('/ProductExitParts', function () use ($router) {
    dynamicRoute($router, App\Controllers\ProductExitParts\ProductExitParts::class, [
        [
            'method' => 'POST',
            'path' => '/settlement',
            'action' => 'settlement'
        ],
        [
            'method' => 'POST',
            'path' => '/exitPartsException',
            'action' => 'exitPartsException'
        ]
    ]);
});
$router->mount('/CancelledSaleContracts', function () use ($router) {
    dynamicRoute($router, App\Controllers\CancelledSaleContracts\CancelledSaleContracts::class);
});
$router->mount('/CargoExit', function () use ($router) {
    dynamicRoute($router, App\Controllers\CargoExit\CargoExit::class, [
        [
            'method' => 'POST',
            'path' => '/removeCargoExitInfo',
            'action' => 'removeCargoExitInfo'
        ]
    ]);
});
$router->mount('/PackagingConversion', function () use ($router) {
    dynamicRoute($router, App\Controllers\PackagingConversion\PackagingConversion::class, [
        [
            'method' => 'GET',
            'path' => '/addIndex',
            'action' => 'addIndex'
        ],
        [
            'method' => 'POST',
            'path' => '/inventoryInquiryForm',
            'action' => 'inventoryInquiryForm'
        ],
    ]);
});
$router->mount('/TotalSalesReport', function () use ($router) {
    dynamicRoute($router, App\Controllers\TotalSalesReport\TotalSalesReport::class, [
        [
            'method' => 'POST',
            'path' => '/getReport',
            'action' => 'getReport'
        ]
    ]);
});
$router->mount('/samplesReport', function () use ($router) {
    dynamicRoute($router, App\Controllers\samplesReport\samplesReport::class, [
        [
            'method' => 'POST',
            'path' => '/getReport',
            'action' => 'getReport'
        ]
    ]);
});
$router->mount('/MarketersCommissionReport', function () use ($router) {
    dynamicRoute($router, App\Controllers\MarketersCommissionReport\MarketersCommissionReport::class, [
        [
            'method' => 'POST',
            'path' => '/getReport',
            'action' => 'getReport'
        ]
    ]);
});
$router->mount('/PriceSuggestionSetting', function () use ($router) {
    dynamicRoute($router, App\Controllers\PriceSuggestionSetting\PriceSuggestionSetting::class);
});
$router->mount('/Officialinvoices', function () use ($router) {
    dynamicRoute($router, App\Controllers\Officialinvoices\Officialinvoices::class, [
        [
            'method' => 'POST',
            'path' => '/taxCodeSubmit',
            'action' => 'taxCodeSubmit'
        ]
    ]);
});
$router->mount('/ChequeManagement', function () use ($router) {
    dynamicRoute($router, App\Controllers\ChequeManagement\ChequeManagement::class, [
        [
            'method' => 'POST',
            'path' => '/updateCheque/(\d+)',
            'action' => 'updateCheque'
        ],
        [
            'method' => 'POST',
            'path' => '/updateChequeStatus/(\d+)',
            'action' => 'updateChequeStatus'
        ],
        [
            'method' => 'POST',
            'path' => '/destinationBank/(\d+)',
            'action' => 'destinationBank'
        ],
        [
            'method' => 'GET',
            'path' => '/overdueList',
            'action' => 'overdueList'
        ]
    ]);
});
$router->mount('/CargoExit', function () use ($router) {
    dynamicRoute($router, App\Controllers\CargoExit\CargoExit::class);
});
$router->mount('/AddressAnnouncement', function () use ($router) {
    dynamicRoute($router, App\Controllers\AddressAnnouncement\AddressAnnouncement::class, [
        [
            'method' => 'POST',
            'path' => '/addressDelete/(\d+)',
            'action' => 'addressDelete'
        ]
    ]);
});
$router->mount('/PaymentAllocation', function () use ($router) {
    dynamicRoute($router, App\Controllers\PaymentAllocation\PaymentAllocation::class);
});
$router->mount('/RoleDataScopes', function () use ($router) {
    dynamicRoute($router, App\Controllers\RoleDataScopes\RoleDataScopes::class);
});
