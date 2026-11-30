<?php
//require dirname(__DIR__) . '/vendor/autoload.php';

class CLI
{
    public function makeController($name): void
    {
        $folderPath = __DIR__ . "/application/Controllers/$name";
        $fileName = "$name.php";
        $filePath = $folderPath . '/' . $fileName;
        $content = <<<PHP
<?php
namespace App\Controllers\\$name;
use App\Controllers\scheme\ControllerScheme;
class $name extends ControllerScheme{
        const string singleName = '';
        const string pluralName = '';
        protected string \$defaultModel = {$name}Model::class;
        
        public function main() : void{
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
            //'js/$name/$name'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
            //vars
                ])->display('$name/$name.tpl');
    }
    
        public function addIndex() : void{
                view->setPageTitle(self::pluralName);
                view->setSingleName(self::singleName);
                view->setPluralName(self::pluralName);
                view->ui([
                    //'js/$name/add-$name'
                ], [],
                    [//vars
                    ]
                )->display('$name/add-$name.tpl');
            }
            
        public function editIndex(\$id) : void{
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        //name this model
        view->setModel();
        view->ui([
            //'js/$name/edit-$name'
        ],[], [
        //var
        ])->display('$name/edit-$name.tpl');
    }
}

PHP;
        if (!is_dir($folderPath)) {
            if (mkdir($folderPath, 0777, true)) {
                echo "Folder created: $name\n";
            } else {
                die("Failed to create folder: $name\n");
            }
        } else {
            echo "Folder already exists: $name\n";
        }
        if (file_put_contents($filePath, $content) !== false) {
            echo "File created successfully: $name\n";
        } else {
            echo "Failed to create file: $name\n";
        }
    }

    public function makeModel($name): void
    {
        $modelName = $name . 'Model';
        $folderPath = __DIR__ . "/application/Models/$modelName";
        $fileName = "$modelName.php";
        $filePath = $folderPath . '/' . $fileName;
        $content = <<<PHP
<?php

namespace App\Models\\{$modelName};

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class $modelName extends Model
{
    protected \$table = "";
    protected \$primaryKey = 'id';
    public \$timestamps = false;
    
    use SoftDeletes;

    protected \$fillable = [
        //col Name
    ];

}
PHP;
        if (!is_dir($folderPath)) {
            if (mkdir($folderPath, 0777, true)) {
                echo "Model created: $modelName\n";
            } else {
                die("Failed to create folder: $modelName\n");
            }
        } else {
            echo "Model already exists: $modelName\n";
        }
        if (file_put_contents($filePath, $content) !== false) {
            echo "File created successfully: $modelName\n";
        } else {
            echo "Failed to create file: $modelName\n";
        }
    }

    public function makeRoute($name): void
    {
        $filePath = __DIR__ . "/application/core/route.php";
        $contentToAppend = <<<PHP
\$router->mount('/$name', function () use (\$router) {
    dynamicRoute(\$router, App\Controllers\\$name\\$name::class);
});

PHP;

        if (file_put_contents($filePath, $contentToAppend, FILE_APPEND) !== false) {
            echo "rote append success.\n";
        } else {
            echo "route append has error.\n";
        }


    }

    public function makeAll($name): void
    {
        if ($name) {
            $this->makeController($name);
            $this->makeModel($name);
            $this->makeRoute($name);
            $this->makeAllView($name);
        } else
            echo " name not valid\n";
    }


    public function makeService($name): void
    {
        if (!$name || !preg_match('/^[A-Z][a-zA-Z0-9]*$/', $name)) {
            echo "name not valid\n";
            return;
        }

        $namespace = "App\\Services\\{$name}Service";

        $content = <<<PHP
<?php

namespace {$namespace};

use App\core\Service\ProcessType;
use App\core\Service\ServiceSchema;

class {$name}Service extends ServiceSchema
{
    private mixed \$getData;

    public function __construct(\$getData)
    {
        \$this->getData = \$getData;
    }
}
PHP;

        $directory = __DIR__ . "/application/Services/{$name}Service";
        $filename = "{$name}Service.php";
        $fullPath = $directory . "/" . $filename;

        if (!file_exists($fullPath)) {
            if (!is_dir($directory)) {
                mkdir($directory, 0777, true);
            }

            file_put_contents($fullPath, $content);
            echo "service append success.\n";
        }
    }

    public function makeMainSample($name): void
    {
        if (!$name || !preg_match('/^[a-zA-Z][a-zA-Z0-9_-]*$/', $name)) {
            echo "name not valid\n";
            return;
        }

        $content = <<<'TPL'
{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<div class="app-content content">
    <div class="content-overlay"></div>
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="card shadow">
                    <div class="card-header">
                        <h4 class="card-title">{$pluralName}</h4>
                        <div class="heading-elements">
                            {$buttonHelper->refreshAndAddButton({$singleName})}
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-12">
                <div class="card shadow" style="margin-top: 3px">
                    <div class="card-content">
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table table-hover table-striped text-center" id="table"
                                       style="background-color: #fff;border-radius: 5px;">
                                    <thead class="thead-dark">
                                    <tr>
                                        <th class="border">#</th>
                                        <th class="border">-</th>
                                        <th class="border">-</th>
                                        <th class="border">-</th>
                                        <th class="border">-</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                    <div class="card-footer border-top d-flex justify-content-center">
                        <small class="font-size-xsmall">لیست اطلاعات {$pluralName}</small>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>


{include 'sections/footer.tpl'}
TPL;

        $directory = __DIR__ . "/view/{$name}";
        $filename = "{$name}.tpl";
        $fullPath = $directory . "/" . $filename;

        if (!file_exists($fullPath)) {
            if (!is_dir($directory)) {
                mkdir($directory, 0777, true);
            }

            file_put_contents($fullPath, $content);
            echo "view (main) append success.\n";
        }
    }

    public function makeAddSample($name): void
    {
        if (!$name || !preg_match('/^[a-zA-Z][a-zA-Z0-9_-]*$/', $name)) {
            echo "name not valid\n";
            return;
        }

        $content = <<<'TPL'
{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<div class="app-content content">
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="card shadow">
                    <div class="card-header">
                        <h4 class="card-title" style="float: right">افزودن {$singleName} جدید</h4>
                        {$buttonHelper->refreshAndBackButton()}
                    </div>
                </div>
            </div>
            <div class="col-md-12">
                <form action="" enctype="multipart/form-data">
                    {$csrf->csrfTokenInput()}
                    <div class="card shadow" style="margin-top: 3px">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="row">

                                </div>
                            </div>
                        </div>
                        <div class="card-footer border-top d-flex justify-content-end">
                            <button type="submit"
                                    class="btn btn-primary btn-sm glow">
                                ثبت {$singleName}</button>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>
{include 'sections/footer.tpl'}
TPL;

        $directory = __DIR__ . "/view/{$name}";
        $filename = "add-{$name}.tpl";
        $fullPath = $directory . "/" . $filename;

        if (!file_exists($fullPath)) {
            if (!is_dir($directory)) {
                mkdir($directory, 0777, true);
            }

            file_put_contents($fullPath, $content);
            echo "view (add) append success.\n";
        }
    }

    public function makeEditSample($name): void
    {
        if (!$name || !preg_match('/^[a-zA-Z][a-zA-Z0-9_-]*$/', $name)) {
            echo "name not valid\n";
            return;
        }
        $content = <<<'TPL'
{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<div class="app-content content">
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="card shadow">
                    <div class="card-header">
                        <h4 class="card-title" style="float: right">افزودن {$singleName} جدید</h4>
                        {$buttonHelper->refreshAndBackButton()}
                    </div>
                </div>
            </div>
            <div class="col-md-12">
                <form action="" enctype="multipart/form-data">
                    {$csrf->csrfTokenInput()}
                    <div class="card shadow" style="margin-top: 3px">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="row">

                                </div>
                            </div>
                        </div>
                        <div class="card-footer border-top d-flex justify-content-end">
                            <button type="submit"
                                    class="btn btn-primary btn-sm glow">
                                ثبت {$singleName}</button>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>
{include 'sections/footer.tpl'}
TPL;

        $directory = __DIR__ . "/view/{$name}";
        $filename = "edit-{$name}.tpl";
        $fullPath = $directory . "/" . $filename;
        if (!file_exists($fullPath)) {
            if (!is_dir($directory)) {
                mkdir($directory, 0777, true);
            }
            file_put_contents($fullPath, $content);
            echo "view (edit) append success.\n";
        }
    }

    public function makeAllView($name): void
    {
        $this->makeMainSample($name);
        $this->makeAddSample($name);
        $this->makeEditSample($name);
    }


    public function help(): void
    {
        echo "Available commands:\n";
        echo " - make:controller [name]\n";
        echo " - make:model [name]\n";
        echo " - make:route [name] / make route and append to end of route file\n";
        echo " - make:all [name] / make model and controller\n";
        echo " - make:service [name] / make service\n";
        echo " - make:allView [name] / make views tpl\n";
        echo " - make:mainView [name] / make just main views tpl\n";
        echo " - make:addView [name] / make just add views tpl\n";
        echo " - make:editView [name] / make just edit views tpl\n";
    }
}

if (php_sapi_name() === 'cli') {
    $cli = new CLI();
    $command = $argv[1] ?? null;
    $name = $argv[2] ?? null;
    if (!$command) {
        $cli->help();
        exit;
    }
    $map = [
        'make:controller' => 'makeController',
        'make:model' => 'makeModel',
        'make:all' => 'makeAll',
        'make:route' => 'makeRoute',
        'make:service' => 'makeService',
        'make:allView' => 'makeAllView',
        'make:mainView' => 'makeMainSample',
        'make:addView' => 'makeAddSample',
        'make:editView' => 'makeEditSample',
    ];

    if (isset($map[$command])) {
        $method = $map[$command];
        $cli->$method($name);
    } else {
        echo "Command not found: $command\n";
        $cli->help();
    }
}