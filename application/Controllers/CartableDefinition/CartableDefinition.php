<?php

namespace App\Controllers\CartableDefinition;

use App\Controllers\scheme\ControllerScheme;
use App\Models\CartableDefinitionLogModel\CartableDefinitionLogModel;
use App\Models\CartableDefinitionModel\CartableDefinitionModel;
use App\Models\RoleModel\RoleModel;
use App\Models\UserModel\UserModel;
use Exception;
use Packages\Cartable\Cartable;

class CartableDefinition extends ControllerScheme
{
    const string singleName = 'کارتابل';
    const string pluralName = 'کارتابل ها';
    protected string $defaultModel = CartableDefinitionModel::class;

    public function main()
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);

        view->setModel($this->defaultModel::query()->get());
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
            //'js/CartableDefinition/CartableDefinition'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                //vars
            ])->display('CartableDefinition/CartableDefinition.tpl');
    }

    public function addIndex()
    {
        $this->formIndex();
    }

    public function editIndex($id)
    {
        $this->formIndex($id);
    }

    private function formIndex($id = null): void
    {
        $definition = $id === null ? null : $this->defaultModel::query()->findOrFail($id);
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui(['js/CartableDefinition/addOrEdit-CartableDefinition'], [], [
            'definition' => $definition?->toArray() ?? [],
            'isEdit' => $definition !== null,
            'models' => getAllModels(),
            'schemaJson' => $definition?->cartable_schema ?? '[]',
        ])->display('CartableDefinition/addOrEdit-CartableDefinition.tpl');
    }

    public function getPermissionList(): void
    {
        $getAllStaff = RoleModel::all();
        echo json_encode(array_map(static function ($item) {
            return [
                'id' => $item['id'],
                'titlePersian' => $item['title'],
                'titleEnglish' => "-",
                'users' => (static function () use ($item) {
                    $permissionId = $item['id'];
                    $query = UserModel::query();

//                    if ($permissionId == 1) {
//                        $query->whereIn('role_id', [0, 1]);
//                    } else {
                    $query->where(['role_id' => $permissionId]);
//                    }
                    $users = $query->get();
                    $output = [];
                    foreach ($users as $row) {
                        $output[] = [
                            'userId' => $row->id,
                            'userFullName' => $row->full_name,
                        ];
                    }
                    return $output;
                })()
            ];
        }, $getAllStaff->toArray()), JSON_THROW_ON_ERROR);
    }

    public function add(): void
    {
        csrf->csrfValidate();
        try {
            $data = $this->requestArray();
            $model = (string)($data['cartable_model'] ?? '');
            if (!in_array($model, getAllModels(), true)) {
                throw new \RuntimeException('مدل معتبر نیست');
            }
            if ($this->defaultModel::withTrashed()->where('cartable_model', $model)->exists()) {
                throw new \RuntimeException('برای این مدل قبلاً کارتابل تعریف شده است');
            }
            $serviceName = preg_replace('/Model$/', '', substr($model, strrpos($model, '\\') + 1)) . 'Service';
            if (!preg_match('/^[A-Za-z_][A-Za-z0-9_]*$/D', $serviceName)) {
                throw new \RuntimeException('نام سرویس معتبر نیست');
            }
            $values = $this->definitionData($data);
            $namespace = "App\\Services\\{$serviceName}";
            $classPath = "App\\Services\\{$serviceName}\\{$serviceName}";
            $content = <<<PHP
                <?php

                namespace $namespace;

                use App\core\Service\ProcessType;
                use App\core\Service\ServiceSchema;

                class {$serviceName} extends ServiceSchema
                {
                    private mixed \$getData;

                    public function __construct(\$getData)
                    {
                        \$this->getData = \$getData;
                    }

                }

                PHP;
            $directory = __SOURCE__ . "/application/Services/{$serviceName}";
            $filename = "{$serviceName}.php";
            $fullPath = $directory . "/" . $filename;
            if (!file_exists($fullPath)) {
                if (!is_dir($directory)) {
                    if (!mkdir($directory, 0775, true) && !is_dir($directory)) {
                        throw new \RuntimeException('خطا در ساخت مسیر سرویس');
                    }
                }
                if (file_put_contents($fullPath, $content, LOCK_EX) === false) {
                    throw new \RuntimeException('خطا در ساخت سرویس');
                }
            }
            $values['cartable_model'] = $model;
            $values['service_address'] = $classPath;
            $values['user_id'] = userObject()->userId;
            $this->defaultModel::query()->create($values);
            $this->successCallBack('/CartableDefinition/main', 'کارتابل با موفقیت ثبت شد');
        } catch (\Throwable $e) {
            $this->failedCallBack('/CartableDefinition/addIndex', $e->getMessage());
        }
    }

    public function edit($id): void
    {
        csrf->csrfValidate();
        try {
            $values = $this->definitionData($this->requestArray());
            $this->defaultModel::query()->getConnection()->transaction(function () use ($id, $values) {
                $definition = $this->defaultModel::query()->lockForUpdate()->findOrFail($id);
                $before = $definition->getAttributes();
                $definition->fill($values);
                if (!$definition->isDirty()) {
                    return;
                }
                $definition->update([
                    'updated_at' => date('Y-m-d H:i:s')
                ]);
                if (!$definition->save()) {
                    throw new \RuntimeException('خطا در ویرایش کارتابل');
                }
                CartableDefinitionLogModel::query()->create([
                    'cartable_definition_id' => $definition->id,
                    'old_data' => json_encode($before, JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE),
                    'new_data' => json_encode($definition->getAttributes(), JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE),
                    'user_id' => userObject()->userId
                ]);
            });
            $this->successCallBack('/CartableDefinition/main', 'کارتابل با موفقیت ویرایش شد');
        } catch (\Throwable $e) {
            $this->failedCallBack('/CartableDefinition/editIndex/' . $id, $e->getMessage());
        }
    }

    private function definitionData(array $data): array
    {
        $this->checkRequired([
            'form_persian_title' => 'عنوان فارسی وارد نشده است',
            'form_english_title' => 'عنوان لاتین وارد نشده است',
            'cartable_schema' => 'مراحل کارتابل وارد نشده است',
        ], $data);
        $schema = [];
        foreach ($data['cartable_schema'] as $step) {
            $title = trim((string)($step['step_title'] ?? ''));
            $role = (string)($step['permission_id'] ?? '');
            $user = (string)($step['user_permission_id'] ?? '');
            if ($title === '' || !ctype_digit($role) || !RoleModel::query()->whereKey($role)->exists() ||
                ($user !== 'variable' && (!ctype_digit($user) || !UserModel::query()->whereKey($user)->where('role_id', $role)->exists()))) {
                throw new \RuntimeException('اطلاعات یکی از مراحل کارتابل معتبر نیست');
            }
            $schema[] = ['step_title' => $title, 'permission_id' => $role, 'user_permission_id' => $user];
        }
        if (!$schema) {
            throw new \RuntimeException('حداقل یک مرحله لازم است');
        }
        return [
            'form_persian_title' => trim($data['form_persian_title']),
            'form_english_title' => trim($data['form_english_title']),
            'view_address' => $data['view_address'] ?? '',
            'reference_schema' => $data['reference_schema'] ?? '',
            'cartable_schema' => json_encode($schema, JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE),
        ];
    }

    /**
     * @throws Exception
     */
    public function getAllCartableData(): array
    {
        $get = $this->defaultModel::all();
        $output = [];

        foreach ($get as $item) {
            if (class_exists($item->cartable_model)) {
                $newInstance = new $item->cartable_model;
                $cartable = new Cartable($newInstance);

                $output[$item->id] = [
                    'definitionData' => $item->toArray(),
                    'data' => $cartable->getCartableByUser()
                ];
            } else {
                throw new Exception("Model Class $item->cartable_model not Found!");
            }
        }

        return $output;
    }

}