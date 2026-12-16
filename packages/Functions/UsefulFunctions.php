<?php

use App\Controllers\users\users;
use App\Models\MenuModel\MenuModel;
use JetBrains\PhpStorm\NoReturn;
use Packages\Helpers\PermissionHelper;
use Packages\View\handleHttpErrorView;

function userObject($showKeys = false): object|array
{
    $user = new users();
    if ($showKeys) {
        $array = [];
        foreach (get_object_vars($user::userObject()) as $key => $item) {
            $array[] = $key;
        }
        return $array;
    } else {
        return $user::userObject();
    }
}

function var_print($value): void
{
    echo "<pre>";
    print_r($value);
    echo "</pre>";
}



//function dynamicRoute($router, string $controllerClass, ?array $customRoutes = null): void
//{
//    if (!class_exists($controllerClass)) {
//        throw new Exception("Controller class '{$controllerClass}' not found.");
//    }
//
//    $reflection = new ReflectionClass($controllerClass);
//    $methods = $reflection->getMethods(ReflectionMethod::IS_PUBLIC);
//
//    $routes = [];
//
//    $excludedMethods = [
//        '__construct',
//        '__call',
//        'getModel',
//        'setModel',
//        'jsonResponseSuccess',
//        'jsonResponseFailed',
//        'requestArray',
//        'handleFileUpload',
//        'changeRequestValues',
//        'getModelInstance',
//        'runMigrate',
//        'validateCSRF'
//    ];
//
//    foreach ($methods as $method) {
//
//        $methodName = $method->getName();
//
//        if (in_array($methodName, $excludedMethods, true)) {
//            continue;
//        }
//
//        $httpMethod = match (true) {
//            str_starts_with($methodName, 'main') => 'GET',
//            str_starts_with($methodName, 'addIndex') => 'GET',
//            str_starts_with($methodName, 'editIndex') => 'GET',
//            str_starts_with($methodName, 'viewIndex') => 'GET',
//
//            str_starts_with($methodName, 'add') => 'POST',
//            str_starts_with($methodName, 'edit') => 'POST',
//            str_starts_with($methodName, 'delete') => 'POST',
//
//            default => null
//        };
//        if ($httpMethod === null) {
//            continue;
//        }
//        $params = $method->getParameters();
//        $paramPattern = '';
//        if (count($params) > 0) {
//            $paramPattern = str_repeat('/(\d+)', count($params));
//        }
//        $routes[] = [
//            'method' => $httpMethod,
//            'path' => "/{$methodName}{$paramPattern}",
//            'action' => $methodName
//        ];
//        if (str_starts_with($methodName, 'edit')) {
//            $routes[] = [
//                'method' => $httpMethod,
//                'path' => "/editIndex/edit{$paramPattern}",
//                'action' => $methodName
//            ];
//        }
//        if (str_starts_with($methodName, 'delete')) {
//            $routes[] = [
//                'method' => $httpMethod,
//                'path' => "/deleteIndex/delete{$paramPattern}",
//                'action' => $methodName
//            ];
//        }
//    }
//
//    if (!empty($customRoutes)) {
//        foreach ($customRoutes as $custom) {
//            $routes[] = [
//                'method' => $custom['method'],
//                'path' => $custom['path'],
//                'action' => $custom['action']
//            ];
//        }
//    }
//
//    foreach ($routes as $route) {
//
//        $router->match(
//            $route['method'],
//            $route['path'],
//
//            function (...$params) use ($controllerClass, $route) {
//                $currentPath = trim(
//                    parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH),
//                    '/'
//                );
//
//                $segments = explode('/', $currentPath);
//
//                $menuEnglishName = $segments[0] ?? '';
//                $menu = MenuModel::query()
//                    ->where('menu_english_name', $menuEnglishName)
//                    ->first();
//                if (!$menu) {
//                    handleHttpErrorView::handle(403);
//                }
//
//                $menuId = (int)$menu->id;
//
//                /*
//                 * 4. بررسی دسترسی به خود منو
//                 */
//                if (!PermissionHelper::can('menu', $menuId)) {
//                    handleHttpErrorView::handle(403);
//                }
//
//                /*
//                 * 5. تشخیص نوع عملیات
//                 */
//                $method = $route['action'];
//
//                $permissionAction = match (true) {
//
//                    str_starts_with($method, 'add') => 'create',
//
//                    str_starts_with($method, 'edit') => 'edit',
//
//                    str_starts_with($method, 'delete') => 'delete',
//
//                    default => null
//                };
//
//                /*
//                 * 6. بررسی مجوز عملیات
//                 */
//                if ($permissionAction !== null && !PermissionHelper::can($permissionAction, $menuId)) {
//                    handleHttpErrorView::handle(403);
//                }
//
//                /*
//                 * 7. اجرای کنترلر فقط بعد از تأیید دسترسی
//                 */
//                $controller = new $controllerClass();
//
//                call_user_func_array(
//                    [$controller, $method],
//                    $params
//                );
//            }
//        );
//    }
//}





function dynamicRoute($router, string $controllerClass, ?array $customRoutes = null): void
{
    if (!class_exists($controllerClass)) {
        throw new Exception("Controller class '{$controllerClass}' not found.");
    }

    $reflection = new ReflectionClass($controllerClass);
    $methods = $reflection->getMethods(ReflectionMethod::IS_PUBLIC);

    $routes = [];

    $excludedMethods = [
        '__construct',
        '__call',
        'getModel',
        'setModel',
        'jsonResponseSuccess',
        'jsonResponseFailed',
        'requestArray',
        'handleFileUpload',
        'changeRequestValues',
        'getModelInstance',
        'runMigrate',
        'validateCSRF'
    ];

    foreach ($methods as $method) {

        $methodName = $method->getName();

        if (in_array($methodName, $excludedMethods, true)) {
            continue;
        }

        $httpMethod = match (true) {
            str_starts_with($methodName, 'main') => 'GET',
            str_starts_with($methodName, 'addIndex') => 'GET',
            str_starts_with($methodName, 'editIndex') => 'GET',
            str_starts_with($methodName, 'viewIndex') => 'GET',

            str_starts_with($methodName, 'add') => 'POST',
            str_starts_with($methodName, 'edit') => 'POST',
            str_starts_with($methodName, 'delete') => 'POST',

            default => null
        };

        if ($httpMethod === null) {
            continue;
        }

        $params = $method->getParameters();

        $paramPattern = count($params) > 0
            ? str_repeat('/(\d+)', count($params))
            : '';

        $routes[] = [
            'method' => $httpMethod,
            'path' => "/{$methodName}{$paramPattern}",
            'action' => $methodName,
            'public' => false
        ];

        if (str_starts_with($methodName, 'edit')) {
            $routes[] = [
                'method' => $httpMethod,
                'path' => "/editIndex/edit{$paramPattern}",
                'action' => $methodName,
                'public' => false
            ];
        }

        if (str_starts_with($methodName, 'delete')) {
            $routes[] = [
                'method' => $httpMethod,
                'path' => "/deleteIndex/delete{$paramPattern}",
                'action' => $methodName,
                'public' => false
            ];
        }
    }

    // مسیرهای اختصاصی
    if (!empty($customRoutes)) {
        foreach ($customRoutes as $custom) {
            $routes[] = [
                'method' => $custom['method'],
                'path' => $custom['path'],
                'action' => $custom['action'],
                'public' => $custom['public'] ?? false
            ];
        }
    }

    foreach ($routes as $route) {

        $router->match(
            $route['method'],
            $route['path'],

            function (...$params) use ($controllerClass, $route) {

                $currentPath = strtolower(
                    rtrim(
                        parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH),
                        '/'
                    )
                );

                $segments = explode('/', trim($currentPath, '/'));

                $menuEnglishName = $segments[0] ?? '';
                $action = strtolower($route['action']);

                /*
                 * مسیرهای مستثنا از بررسی مجوز منو
                 */
                $freePermissionRoutes = [
                    '/dashboard/main',
                    '/auth/authentication'
                ];

                $isFreePermissionRoute = in_array(
                    $currentPath,
                    $freePermissionRoutes,
                    true
                );

                /*
                 * تشخیص عملیات
                 */
                $permissionAction = match (true) {
                    str_starts_with($action, 'add') => 'create',
                    str_starts_with($action, 'edit') => 'edit',
                    str_starts_with($action, 'delete') => 'delete',
                    default => null
                };

                /*
                 * درخواست AJAX خواندنی:
                 * مانند دریافت استان، شهر، اطلاعات کمکی و لیست‌ها
                 *
                 * این درخواست‌ها مجوز مستقل منو نمی‌خواهند.
                 * عملیات تغییردهنده همچنان محافظت می‌شوند.
                 */
                $isReadOnlyAjax = (
                    isAjaxRequest()
                    && $permissionAction === null
                );

                /*
                 * مسیرهای عمومی و AJAX خواندنی
                 */
                $isPublic = (
                    ($route['public'] ?? false)
                    || $isFreePermissionRoute
                    || $isReadOnlyAjax
                );

                /*
                 * بررسی مجوز برای سایر درخواست‌ها
                 */
                if (!$isPublic) {
                    $menu = MenuModel::query()
                        ->where('menu_english_name', $menuEnglishName)
                        ->first();
                    if (!$menu) {
                        handleHttpErrorView::handle(403);
                    }
                    $menuId = (int) $menu->id;

                    // مجوز دسترسی به منو
                    if (!PermissionHelper::can('menu', $menuId)) {
                        handleHttpErrorView::handle(403);
                    }

                    // مجوز عملیات
                    if (
                        $permissionAction !== null
                        && !PermissionHelper::can($permissionAction, $menuId)
                    ) {
                        handleHttpErrorView::handle(403);
                    }
                }

                /*
                 * اجرای کنترلر
                 */
                $controller = new $controllerClass();

                call_user_func_array(
                    [$controller, $route['action']],
                    $params
                );
            }
        );
    }
}





function isAjaxRequest(): bool
{
    return isset($_SERVER['HTTP_X_REQUESTED_WITH'])
        && strtolower($_SERVER['HTTP_X_REQUESTED_WITH']) === 'xmlhttprequest';
}

function getAllModels(): array
{
    $models = [];

    $path = $_SERVER['DOCUMENT_ROOT'] . '/application/Models';

    $iterator = new RecursiveIteratorIterator(
        new RecursiveDirectoryIterator($path, FilesystemIterator::SKIP_DOTS)
    );

    foreach ($iterator as $file) {
        if (!$file->isFile() || $file->getExtension() !== 'php') {
            continue;
        }

        $relativePath = substr($file->getPathname(), strlen($path) + 1);

        $class = 'App\\Models\\' . str_replace(
                ['/', '\\', '.php'],
                ['\\', '\\', ''],
                $relativePath
            );

        $models[] = $class;
    }

    return $models;
}

#[NoReturn]
function redirect(string $url, int $statusCode = 302): void
{
    header("Location: {$url}", true, $statusCode);
    exit;
}