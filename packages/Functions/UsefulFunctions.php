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
//    /*
//     * ثبت خودکار Route های کنترلر
//     */
//    foreach ($methods as $method) {
//
//        $methodName = $method->getName();
//
//        // متدهای متعلق به والد یا متدهای غیرقابل ثبت
//        if (
//            in_array($methodName, $excludedMethods, true) ||
//            $method->isConstructor() ||
//            $method->isDestructor() ||
//            $method->isStatic()
//        ) {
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
//
//        if ($httpMethod === null) {
//            continue;
//        }
//
//        $params = $method->getParameters();
//
//        $paramPattern = count($params) > 0
//            ? str_repeat('/(\d+)', count($params))
//            : '';
//
//        $routes[] = [
//            'method' => $httpMethod,
//            'path' => "/{$methodName}{$paramPattern}",
//            'action' => $methodName,
//            'public' => false,
//            'custom' => false
//        ];
//
//        if (str_starts_with($methodName, 'edit')) {
//            $routes[] = [
//                'method' => $httpMethod,
//                'path' => "/editIndex/edit{$paramPattern}",
//                'action' => $methodName,
//                'public' => false,
//                'custom' => false
//            ];
//        }
//
//        if (str_starts_with($methodName, 'delete')) {
//            $routes[] = [
//                'method' => $httpMethod,
//                'path' => "/deleteIndex/delete{$paramPattern}",
//                'action' => $methodName,
//                'public' => false,
//                'custom' => false
//            ];
//        }
//    }
//
//    /*
//     * Custom Routes
//     *
//     * مسیرهای اختصاصی بدون بررسی مجوز خودکار منو ثبت می‌شوند.
//     * هیچ فیلد اضافی مانند public اجباری نیست.
//     */
//    if (is_array($customRoutes)) {
//
//        foreach ($customRoutes as $custom) {
//
//            if (
//                !is_array($custom) ||
//                empty($custom['method']) ||
//                empty($custom['path']) ||
//                empty($custom['action'])
//            ) {
//                continue;
//            }
//
//            $routes[] = [
//                'method' => strtoupper($custom['method']),
//                'path' => $custom['path'],
//                'action' => $custom['action'],
//                'public' => true,
//                'custom' => true
//            ];
//        }
//    }
//
//    /*
//     * ثبت و اجرای Route ها
//     */
//    foreach ($routes as $route) {
//
//        $router->match(
//            $route['method'],
//            $route['path'],
//
//            function (...$params) use ($controllerClass, $route) {
//
//                /*
//                 * Custom Route مستقیماً اجرا می‌شود.
//                 * هیچ بررسی مجوز منو روی آن انجام نمی‌شود.
//                 */
//                if (!($route['custom'] ?? false)) {
//
//                    $currentPath = strtolower(
//                        rtrim(
//                            parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH) ?: '/',
//                            '/'
//                        )
//                    );
//
//                    $segments = explode('/', trim($currentPath, '/'));
//
//                    $menuEnglishName = $segments[0] ?? '';
//
//                    $action = strtolower($route['action']);
//
//                    $freePermissionRoutes = [
//                        '/dashboard/main',
//                        '/auth/authentication'
//                    ];
//
//                    $isFreePermissionRoute = in_array(
//                        $currentPath,
//                        $freePermissionRoutes,
//                        true
//                    );
//
//                    $permissionAction = match (true) {
//                        str_starts_with($action, 'add') => 'create',
//                        str_starts_with($action, 'edit') => 'edit',
//                        str_starts_with($action, 'delete') => 'delete',
//                        default => null
//                    };
//
//                    if (!$isFreePermissionRoute) {
//
//                        $menu = MenuModel::query()
//                            ->where('menu_english_name', $menuEnglishName)
//                            ->first();
//
//                        if (!$menu) {
//                            handleHttpErrorView::handle(403);
//                        }
//
//                        $menuId = (int) $menu->id;
//
//                        if (!PermissionHelper::can('menu', $menuId)) {
//                            handleHttpErrorView::handle(403);
//                        }
//
//                        if ($permissionAction !== null &&!PermissionHelper::can($permissionAction, $menuId)) {
//                            handleHttpErrorView::handle(403);
//                        }
//                    }
//                }
//
//                /*
//                 * اجرای کنترلر
//                 */
//                $controller = new $controllerClass();
//
//                if (!method_exists($controller, $route['action'])) {
//                    handleHttpErrorView::handle(404);
//                }
//
//                call_user_func_array(
//                    [$controller, $route['action']],
//                    $params
//                );
//            }
//        );
//    }
//}


/**
 * @throws Exception
 */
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

    /*
     * ثبت خودکار Route های کنترلر
     */
    foreach ($methods as $method) {

        $methodName = $method->getName();

        if (
            in_array($methodName, $excludedMethods, true) ||
            $method->isConstructor() ||
            $method->isDestructor() ||
            $method->isStatic()
        ) {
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
            'public' => false,
            'custom' => false
        ];

        if (str_starts_with($methodName, 'edit')) {
            $routes[] = [
                'method' => $httpMethod,
                'path' => "/editIndex/edit{$paramPattern}",
                'action' => $methodName,
                'public' => false,
                'custom' => false
            ];
        }

        if (str_starts_with($methodName, 'delete')) {
            $routes[] = [
                'method' => $httpMethod,
                'path' => "/deleteIndex/delete{$paramPattern}",
                'action' => $methodName,
                'public' => false,
                'custom' => false
            ];
        }
    }

    /*
     * Custom Routes
     */
    if (is_array($customRoutes)) {

        foreach ($customRoutes as $custom) {

            if (
                !is_array($custom) ||
                empty($custom['method']) ||
                empty($custom['path']) ||
                empty($custom['action'])
            ) {
                continue;
            }

            $routes[] = [
                'method' => strtoupper($custom['method']),
                'path' => $custom['path'],
                'action' => $custom['action'],
                'public' => true,
                'custom' => true
            ];
        }
    }

    /*
     * ثبت و اجرای Route ها
     */
    foreach ($routes as $route) {

        $router->match(
            $route['method'],
            $route['path'],

            function (...$params) use ($controllerClass, $route) {

                /*
                 * Custom Route بدون بررسی مجوز منو
                 */
                if (!($route['custom'] ?? false)) {

                    $currentPath = strtolower(
                        rtrim(
                            parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH) ?: '/',
                            '/'
                        )
                    );

                    $segments = explode('/', trim($currentPath, '/'));

                    $menuEnglishName = $segments[0] ?? '';

                    $action = strtolower($route['action']);

                    $freePermissionRoutes = [
                        '/dashboard/main',
                        '/auth/authentication'
                    ];

                    $isFreePermissionRoute = in_array(
                        $currentPath,
                        $freePermissionRoutes,
                        true
                    );

                    $permissionAction = match (true) {
                        str_starts_with($action, 'add') => 'create',
                        str_starts_with($action, 'edit') => 'edit',
                        str_starts_with($action, 'delete') => 'delete',
                        default => null
                    };
                    if (!$isFreePermissionRoute) {

                        $menu = MenuModel::query()
                            ->where('menu_english_name', $menuEnglishName)
                            ->first();

                        if (!$menu) {
                            handleHttpErrorView::handle(403,"your account doesn't have any enough permission for this page");
                        }

                        $menuId = (int)$menu->id;

                        /*
                         * بررسی دسترسی منو یا مجوز مستقیم عملیات
                         */
                        $hasMenuPermission = PermissionHelper::can(
                            'menu',
                            $menuId
                        );

                        $hasActionPermission = $permissionAction !== null
                            && PermissionHelper::can(
                                $permissionAction,
                                $menuId
                            );

                        /*
                         * اگر مجوز عملیات وجود دارد،
                         * نداشتن مجوز منو مانع اجرای عملیات نمی‌شود.
                         */
                        if (!$hasMenuPermission && !$hasActionPermission) {
                            handleHttpErrorView::handle(403);
                        }

                        /*
                         * اگر مجوز منو وجود دارد ولی عملیات
                         * نیازمند مجوز اختصاصی است، آن را بررسی کن.
                         */
                        if (
                            $hasMenuPermission &&
                            $permissionAction !== null &&
                            !$hasActionPermission
                        ) {
                            handleHttpErrorView::handle(403);
                        }
                    }
                }

                /*
                 * اجرای کنترلر
                 */
                $controller = new $controllerClass();

                if (!method_exists($controller, $route['action'])) {
                    handleHttpErrorView::handle(404);
                }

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