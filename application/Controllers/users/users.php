<?php

namespace App\Controllers\users;

use App\Controllers\scheme\ControllerScheme;
use App\Models\BloodTypeModel\BloodTypeModel;
use App\Models\MaritalStatusTypeModel\MaritalStatusTypeModel;
use App\Models\MilitaryStatusTypeModel\MilitaryStatusTypeModel;
use App\Models\RoleModel\RoleModel;
use App\Models\UserContactTypeModel\UserContactTypeModel;
use App\Models\UserIdentityModel\UserIdentityModel;
use App\Models\UserModel\UserModel;
use App\Models\UserContactModel\UserContactModel;
use App\Models\UserAddressModel\UserAddressModel;
use Packages\Helpers\FileHelper;


class users extends ControllerScheme
{
    const string singleName = 'کاربر';
    const string pluralName = 'کاربران';
    protected string $defaultModel = UserModel::class;

    //user object
    public static function userObject(): object
    {
        return (object)$_SESSION;
    }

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
//            'js/appSettings/users/users'
        ],
            ['vendors/css/tables/datatable/datatables.min'], [
                'list' => UserModel::all()
            ])->display('users/users.tpl');
    }

    public function addIndex()
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui(['js/users/add-users'], ['css/users/users'], [
            'userRole' => RoleModel::all(),
            "militaryStatusTypes" => MilitaryStatusTypeModel::all(),
            "bloodTypes" => BloodTypeModel::all(),
            "maritalStatusTypes" => MaritalStatusTypeModel::all(),
            "userContactTypes" => UserContactTypeModel::query()->where([
                'is_required' => 1
            ])->get()
        ])->display('users/add-users.tpl');
    }
    public function add()
    {
        csrf->csrfValidate();
        $data = $this->requestArray();

        if (!$data['identify']['national_id']) {
            $this->failedCallBack('addIndex', 'کد ملی راپر کنید');
        }

        $check = UserIdentityModel::query()->where(['national_id' => $data['identify']['national_id']])->first();

        if ($check) {
            $this->failedCallBack('addIndex', 'کاربر قبلا ثبت شده است');
        }

        $makeUserData = [
            'first_name' => trim($data['users']['first_name']),
            'last_name' => trim($data['users']['last_name']),
            'gender' => $data['users']['gender'],
            'full_name' => trim($data['users']['first_name']) . " " . trim($data['users']['last_name']),
            'username' => $data['users']['username'],
            'password_hash' => sha1(md5($data['users']['password'])),
            'role_id' => $data['users']['role'],
            'user_id' => userObject()->userId
        ];

        $addUser = UserModel::query()->create($makeUserData);

        if (!$addUser) {
            $this->failedCallBack('addIndex', 'خطا در ثبت کاربر');
        }

        $fileHelper = new FileHelper();

        $addUser->update(['avatar' => $fileHelper->fileUpload('Users', 'avatar', $addUser->id)]);

        $addIdentifyData = [
            'user_account_id' => $addUser->id,
            'is_iranian' => $data['identify']['is_iranian'],
            'national_id' => $data['identify']['national_id'],
            'passport_number' => $data['identify']['passport_number'],
            'father_name' => trim($data['identify']['father_name']),
            'birth_date' => dateTimeHelper->convertDateToTimestamp($data['identify']['birth_date']),
            'birth_place' => $data['identify']['birth_place'],
            'military_status_type_id' => $data['identify']['military_status_type_id'],
            'blood_type_id' => $data['identify']['blood_type_id'],
            'marital_status_type_id' => $data['identify']['marital_status_type_id'],
            'user_id' => userObject()->userId
        ];

        $addIdentify = UserIdentityModel::query()->create($addIdentifyData);
        if (!$addIdentify){
            $this->failedCallBack('addIndex', 'خطا در ثبت اطلاعات شخصی');
        }
        foreach ($data['user_contact'] ?? [] as $contact) {
            UserContactModel::query()->create([
                'user_identity_id' => $addIdentify->id,
                'contact_type_id' => $contact['type'],
                'value' => $contact['value'],
                'user_id' => userObject()->userId,
            ]);
        }
        foreach ($data['userAddress'] ?? [] as $address) {
            UserAddressModel::query()->create([
                'user_identity_id' => $addIdentify->id,
                'is_default' => $address['is_default'] ?? 0,
                'city_id' => $address['city_id'],
                'main_street' => $address['main_street'],
                'side_street' => $address['side_street'],
                'alley_name' => $address['alley_name'],
                'plaque' => $address['plaque'],
                'unit' => $address['unit'],
                'complete_address' => $address['complete_address'],
                'postal_code' => $address['postal_code'],
                'area_code' => $address['area_code'],
                'landline_number' => $address['landline_number'],
                'user_id' => userObject()->userId,
            ]);
        }

        $this->successCallBack('addIndex','کاربر با موفقیت ثبت شد');
    }

    public function editIndex($id)
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->setModel(UserModel::query()
            ->with(['userIdentities'])
            ->find($id));
        view->ui([
            'js/users/edit-users',
            'css/users/users.css'
        ], [], [
            'userRole' => RoleModel::all(),
            "militaryStatusTypes" => MilitaryStatusTypeModel::all(),
            "bloodTypes" => BloodTypeModel::all(),
            "maritalStatusTypes" => MaritalStatusTypeModel::all(),
            "userContactTypes" => UserContactTypeModel::query()->where([
                'is_required' => 1
            ])->get()
        ])->display('users/edit-users.tpl');

    }

    public function edit($id)
    {
        $this->changeRequestValues('password', sha1(md5($this->requestArray()['password'])));

        if (!empty($_FILES['user_img']['name'])) {
            $image = fileHelper->fileUpload('Users', 'user_img', $id);
            UserModel::query()->where(['id' => $id])->update(['image_address' => $image]);
        }
        return parent::edit($id);
    }

    public function getUsersForm(): void
    {
        echo json_encode($this->getUsers(), JSON_UNESCAPED_UNICODE);
    }

    public function getUsers(): array
    {
        $get = UserModel::query()
            ->with([
                'roleData'
            ])
            ->get();
//        var_print($get->toArray());
//        die();
        return array_map(function ($item) {
            return [
                'id' => $item['id'],
                'fullname' => $item['full_name'],
                'avatar' => userHelper->getUserImage($item['id']),
                'position' => (($item['role_data']) ? $item['role_data']['title'] : ' - '),
            ];
        }, $get->toArray());
    }

    public function getUserOptions()
    {
        $output = ['<option value="" selected disabled>لطفا یک مورد را انتخاب کنید</option>'];
        foreach (UserModel::all() as $user) {
            if ($user->id != self::userObject()->userId) {
                $output[] = '<option value="' . $user->id . '">' . $user->full_name . '</option>';
            }
        }
        echo implode($output);
    }
}