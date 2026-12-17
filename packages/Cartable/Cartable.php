<?php

namespace Packages\Cartable;

use App\core\Service\ActionType;
use App\core\Service\ProcessType;
use App\core\Service\ServiceSchema;
use App\Models\CartableDefinitionModel\CartableDefinitionModel;
use App\Models\UserModel\UserModel;
use Illuminate\Database\Eloquent\Model;
use Exception;

class Cartable
{
    public mixed $tableName;
    public mixed $requestId;

    public readonly ServiceSchema $service;
    public Model $dataModel;

    /**
     * @throws Exception
     */
    public function __construct(
        Model $dataModel,
        ?int                               $requestId = null
    )
    {
        $this->setDataModel($dataModel);

        if (!is_null($requestId)) {
            $this->setRequestId($requestId);
            if (!is_null($this->getData()->cartable_definition_id)) {
                $getCartableDefinition = CartableDefinitionModel::query()->find($this->getData()->cartable_definition_id);

                if ($getCartableDefinition) {
                    if ($getCartableDefinition->service_address) {
                        $this->service = new $getCartableDefinition->service_address($this->getData());
                    } else {
                        throw new Exception('service_address is empty');
                    }
                } else {
                    throw new Exception('cartable definition not found');
                }
            }
        }
    }

    /**
     * @throws Exception
     */
    public function setDataModel($dataModel): void
    {
        $this->dataModel = $dataModel;
        $fillable = $dataModel->getFillable();
        $FieldsRequired = [
            'cartable_definition_id', //int آی دی تعریف کارتابل بر اساس tbl_CartableDefinition
            'schema_work_group', //نمونه گردش کارتابل که گردش کارتابل از این قسمت تبعیت میکند : json
            'cartable_circulation', //گردش کارتابل : json
            'process_status',// null: ارسال نشده0: فرآیند در گردش1:اتمام فرآیند2: لغو شده3: برگشت از کارتابل : tinyint(1)
            'process_log',//json : لاگ تغییرات کارتابل
            'change_schema_log'//لاگ تغییرات نمونه گردش کارتابل، ذخیره گردش قبلی به همراه نمونه آن json
        ];
        $difference = array_diff($FieldsRequired, $fillable);

        if ($difference) {
            throw new Exception(
                "required filed not valid in " . $dataModel->getTable()
            );
        }
    }

    public function getDataModel(): Model
    {
        return $this->dataModel;
    }

    /**
     * @param mixed $tableName
     */
    public function setTableName(mixed $tableName): void
    {
        $this->tableName = $tableName;
    }

    /**
     * @return mixed
     */
    public function getTableName(): mixed
    {
        return $this->tableName;
    }


    /**
     * @param mixed $requestId
     */
    public function setRequestId(int $requestId): void
    {
        $this->requestId = $requestId;
    }

    /**
     * @return mixed
     */
    public
    function getRequestId(): mixed
    {
        return $this->requestId;
    } //fixed

    public
    function cartableSchemeAndWorkGroup(array $schemeWorkGroup, string $description = '') //fixed
    {
        $getData = $this->getData();
        $getFirst = current($schemeWorkGroup);

        if ($getData->cartable_circulation) {
            $make = json_decode($getData->cartable_circulation, true, 512, JSON_THROW_ON_ERROR);

            foreach ($make['cartable'] as &$item) {
                if (isset($item[$getFirst['user_permission_id']])) {
                    $item[$getFirst['user_permission_id']]['confirmation'][] = [
                        'user' => userObject()->userId,
                        'confirm' => 0,
                        'dateTime' => time(),
                        'description' => $description
                    ];
                }
            }
        } else {
            $make = [];
            $make['public']['attachment'] = [];
            $make['public']['comment'] = [];
            $getFirst['confirmation'][] = [
                'user' => userObject()->userId,
                'confirm' => 0,
                'dateTime' => time(),
                'description' => $description
            ];
            $make['cartable'][][$getFirst['user_permission_id']] = $getFirst;
        }
        return $make;
    }

    public
    function getCartableByUser(int|null $userId = null): array
    {
        if (is_null($userId)) {
            $userId = userObject()->userId;
        }
        $Request = $this->getDataModel()
            ->whereIn("process_status", [0, 3])
            ->get();
        $makeData = [];
        foreach ($Request as $row) {
            $decode = json_decode($row->cartable_circulation, true, 512, JSON_THROW_ON_ERROR);
            if (isset($decode['cartable'])) {
                foreach ($decode['cartable'] as $item) {
                    if (isset($item[$userId])) {
                        $getConfirmation = $item[$userId]['confirmation'];
                        $lastConfirm = end($getConfirmation);
                        if ($lastConfirm['confirm'] == 0 || $lastConfirm['confirm'] == 3) {
                            $makeData[$row->id]['dataCartable'] = [
                                'requestId' => $row->id,
                                'userRequestId' => $row->user_id,
                                'userRequestName' => userHelper->getUserFullName($row->user_id),
                                'userSenderId' => $lastConfirm['user'],
                                'userSenderName' => userHelper->getUserFullName($lastConfirm['user']),
                                'dateSend' => jdate("Y/m/d", $lastConfirm['dateTime']),
                                'timeSend' => jdate("H:i", $lastConfirm['dateTime']),
                                'statusCode' => $lastConfirm['confirm'],
                                'statusName' => (function () use ($lastConfirm) {
                                    return match ($lastConfirm['confirm']) {
                                        1 => 'تایید شده',
                                        2 => 'عدم تایید',
                                        3 => 'بررسی مجدد',
                                        0 => 'در انتظار تایید',
                                        default => 'ناشناخته',
                                    };
                                })(),
                                'requestData' => $row->toArray(),
                                'description' => $lastConfirm['description']
                            ];
                            $makeData[$row->id]['publicCartableData'] = $decode['public'];
                        }
                    }
                }
            }
        }
        return $makeData;
    } //fixed

    private
    function sampleCartable($statusConfirm, $description = '', int $extraTime = 0): array //fixed
    {
        return [
            'user' => userObject()->userId,
            'confirm' => $statusConfirm,
            'dateTime' => time() + $extraTime,
            'description' => $description
        ];
    }

    public
    function confirmCartable($description = '', int|null $userId = null)
    {
        $request = $this->getData();
        $currentUser = ((is_null($userId) ? userObject()->userId : $userId));

        $getCartable = (($request->cartable_circulation) ? json_decode($request->cartable_circulation, true) : []);
        $workGroupSchema = json_decode($request->schema_work_group, true, 512, JSON_THROW_ON_ERROR);
        foreach ($getCartable['cartable'] as $key => $item) {
            if (isset($item[$currentUser])) {
                $getCartable['cartable'][$key][$currentUser]['confirmation'][] = $this->sampleCartable(1, $description);
                foreach ($workGroupSchema as $step => $schemaItem) {
                    if ($schemaItem['user_permission_id'] == $currentUser) {
                        if (isset($workGroupSchema[$step + 1])) {
                            $getCartable['cartable'][] = $this->insertToCartable($workGroupSchema[$step + 1], 0, $description, 1);
                        } else {
                            $request->update([
                                "process_status" => 1
                            ]);
                            $this->service->cartableProcessAction(ProcessType::Finish);
                        }
                    }
                }
            }
        }
        $update = $request->update([
            "cartable_circulation" => json_encode($getCartable, JSON_UNESCAPED_UNICODE)
        ]);
        $this->service->userAction($currentUser, ActionType::Approve);
        return $update;
    } //fixed

    /**
     * @throws Exception
     */
    public
    function unConfirmCartable($description = '', int|null $userId = null) //fixed
    {
        $request = $this->getData();

        $currentUser = ((is_null($userId) ? userObject()->userId : $userId));
        $getCartable = json_decode($request->cartable_circulation, true);
        $workGroupSchema = json_decode($request->schema_work_group, true);

        if (!isset($getCartable['cartable'])) {
            throw new Exception("schema is not valid");
        }

        foreach ($getCartable['cartable'] as $stepKey => &$cartableItem) {
            if (isset($cartableItem[$currentUser])) {
                $cartableItem[$currentUser]['confirmation'][] = $this->sampleCartable(2, $description);
                foreach ($workGroupSchema as $schemaIndex => $schemaItem) {
                    if ($schemaItem['user_permission_id'] == $currentUser) {
                        if (isset($workGroupSchema[$schemaIndex - 1])) {
                            $previousUserId = $workGroupSchema[$schemaIndex - 1]['user_permission_id'];
                            if (isset($getCartable['cartable'][$stepKey - 1][$previousUserId])) {
                                $getCartable['cartable'][$stepKey - 1][$previousUserId]['confirmation'][] = $this->sampleCartable(3, $description, 1);
                                $this->service->userAction($previousUserId, ActionType::Resend);
                            }
                        } else {
                            $request->update(['process_status' => 2]);
                            $this->service->cartableProcessAction(ProcessType::Cancel);
                        }
                        break 2;
                    }
                }
            }
        }

        $this->service->userAction($currentUser, ActionType::Reject);

        return $request->update([
            "cartable_circulation" => json_encode($getCartable, JSON_UNESCAPED_UNICODE)
        ]);
    }

    /**
     * @throws Exception
     */
    public
    function reConfirmCartable($description = '', int|null $userId = null)
    {
        $request = $this->getData();

        $currentUser = is_null($userId)
            ? userObject()->userId
            : $userId;

        $getCartable = json_decode(
            $request->cartable_circulation,
            true
        );

        if (!isset($getCartable['cartable'])) {
            throw new Exception('schema is not valid');
        }

        foreach ($getCartable['cartable'] as $key => &$cartableItem) {

            if (isset($cartableItem[$currentUser])) {

                $cartableItem[$currentUser]['confirmation'][] =
                    $this->sampleCartable(3, $description);

                break;
            }
        }

        $this->service->userAction(
            $currentUser,
            ActionType::Resend
        );

        return $request->update([
            'cartable_circulation' =>
                json_encode($getCartable, JSON_UNESCAPED_UNICODE)
        ]);
    }

    public
    function insertToCartable(array $schemeWorkGroup, $status = 0, string $description = '', int $extraTime = 0): array
    {
        $make = [];
        $getFirst = $schemeWorkGroup;
        $getFirst['confirmation'][] = [
            'user' => userObject()->userId,
            'confirm' => $status,
            'dateTime' => time() + $extraTime,
            'description' => $description
        ];
        $make[$getFirst['user_permission_id']] = $getFirst;
        return $make;
    }

    /**
     * @throws Exception
     */
    public
    function attachSchemaToCartable(int $cartableTypeId, array $variables = [])
    {
        $getData = $this->getData();
        $getCartableData = \App\Models\CartableDefinitionModel\CartableDefinitionModel::query()->find($cartableTypeId);

        if ($getCartableData) {
            $decode = json_decode($getCartableData->cartable_schema, true);

            foreach ($decode as &$item) {
                if (isset($variables[$item['permission_id']])) {
                    $item['user_permission_id'] = $variables[$item['permission_id']];
                }
            }

            return $getData->update([
                "schema_work_group" => json_encode($decode, JSON_UNESCAPED_UNICODE),
                'cartable_definition_id' => $getCartableData->id
            ]);
        } else {
            throw new Exception("invalid parameter");
        }
    }

    /**
     * @throws Exception
     */
    public
    function submitCartable(string $description = "بررسی کارتابل")
    {
        $getData = $this->getData();

        if (!in_array($getData->process_status, [null, 1, 2])) {
            throw new Exception("request already sent");
        }

        $decode = json_decode($getData->process_log, true);

        $processStatus = 0;
        switch ($getData->process_status) {
            case null:
                $decode[] = [
                    'datetime' => time(),
                    'userId' => userObject()->userId,
                    'status' => "submitCartable",
                    'description' => $description
                ];
                break;

            case 1:
                $decode[] = [
                    'datetime' => time(),
                    'userId' => userObject()->userId,
                    'status' => "returnCartable",
                    'description' => $description
                ];
                break;

            case 2:
                $processStatus = 3;
                $decode[] = [
                    'datetime' => time(),
                    'userId' => userObject()->userId,
                    'status' => "reSendCartable",
                    'description' => $description
                ];
                break;
        }

        $update = $getData->update([
            "cartable_circulation" => json_encode($this->cartableSchemeAndWorkGroup(json_decode($getData->schema_work_group, true), $description), JSON_UNESCAPED_UNICODE),
            "process_log" => json_encode($decode, JSON_UNESCAPED_UNICODE),
            "process_status" => $processStatus
        ]);

        if ($processStatus == 3) {
            $this->service->cartableProcessAction(ProcessType::Resend);
        }

        return $update;
    }

    public
    function getCartableCirculationLog(): array
    {
        $getData = $this->getData();
        $output = [
            'circle' => []
        ];

        if ($getData->cartable_circulation) {
            $decode = json_decode($getData->cartable_circulation, true);
            $decodeProcessLog = json_decode($getData->process_log, true);

            if ($decode && isset($decode['cartable'])) {
                foreach ($decode['cartable'] as $items) {
                    foreach ($items as $userId => $item) {
                        foreach (($item['confirmation'] ?? []) as $confirmationItem) {
                            $output['circle'][$confirmationItem['dateTime']][] = [
                                'userId' => $userId,
                                'isProcessLog' => false,
                                'defaultLabel' => '',
                                'confirmation' => $confirmationItem['confirm'],
                                'description' => $confirmationItem['description'],
                            ];
                        }
                    }
                }
            }

            foreach ($decodeProcessLog as $decodeProcessLogItem) {
                $output['circle'][$decodeProcessLogItem['datetime']][] = [
                    'userId' => $decodeProcessLogItem['userId'],
                    'isProcessLog' => true,
                    'defaultLabel' => match ($decodeProcessLogItem['status']) {
                        "submitCartable" => "ارسال کارتابل",
                        "returnCartable", "reSendCartable" => "برگشت کارتابل",
                        default => "نامشخص"
                    },
                    'confirmation' => 1,
                    'description' => $decodeProcessLogItem['description'] ?? 'نامشخص'
                ];
            }

        }

        if ($output['circle']) {
            krsort($output['circle']);
            $output['lastLog'] = $this->getLastStatusOfCirculationLog();
        }

        return $output;
    }

    public
    function getLastStatusOfCirculationLog()
    {
        $getData = $this->getData();

        if ($getData->schema_work_group) {
            $decodeSchema = json_decode($getData->schema_work_group, true);
            $decodeCirculation = json_decode($getData->cartable_circulation, true);
            $sortedCirculationLog = call_user_func(function () use ($decodeCirculation) {
                $result = [];

                foreach ($decodeCirculation['cartable'] as $item) {
                    $result += $item;
                }

                return $result;
            });

            if ($decodeSchema) {
                foreach ($decodeSchema as $schemaData) {
                    $userActivityLog = $sortedCirculationLog[$schemaData['user_permission_id']] ?? [];

                    if (!$userActivityLog) {
                        break;
                    }

                    $endActivity = end($userActivityLog['confirmation']);

                    if (in_array($endActivity['confirm'], [0, 3])) {

                        return [
                            "userId" => $schemaData['user_permission_id'],
                            "permissionId" => $schemaData['permission_id'],
                            "confirmation" => $endActivity['confirm'],
                        ];

                    }
                }
            }

        }
    }

    /**
     * @throws Exception
     */
//    public
//    function getActivityLogView(): string
//    {
//        $getData = $this->getData();
//        $getCartableCirculationLog = $this->getCartableCirculationLog();
//
//        $html = '';
//        $cartableDefinition = CartableDefinitionModel::query()->find($getData->cartable_definition_id);
//        if ($cartableDefinition) {
//            $statusDictionary = [
//                null => [
//                    'label' => 'در انتظار ارسال',
//                    'bs-color' => 'warning',
//                ],
//                0 => [
//                    'label' => 'در انتظار بررسی',
//                    'bs-color' => 'info',
//                ],
//                1 => [
//                    'label' => 'تایید نهایی',
//                    'bs-color' => 'success',
//                ],
//                2 => [
//                    'label' => 'عدم تایید',
//                    'bs-color' => 'danger',
//                ],
//                3 => [
//                    'label' => 'در انتظار بررسی مجدد',
//                    'bs-color' => 'warning',
//                ],
//            ];
//
//            $processDictionary = [
//                null => [
//                    'label' => 'در انتظار ارسال',
//                    'bs-color' => 'warning',
//                ],
//                0 => [
//                    'label' => 'در حال گردش',
//                    'bs-color' => 'info',
//                ],
//                1 => [
//                    'label' => 'اتمام فرآیند',
//                    'bs-color' => 'success',
//                ],
//                2 => [
//                    'label' => 'لغو فرآیند',
//                    'bs-color' => 'danger',
//                ],
//                3 => [
//                    'label' => 'برگشت از کارتابل',
//                    'bs-color' => 'warning',
//                ],
//            ];
//
//            $cycleElement = '';
//
//            foreach ($getCartableCirculationLog['circle'] as $timestamp => $items) {
//                foreach ($items as $item) {
//
//                    $datetime = jdate("Y/m/d H:i:s", $timestamp);
//                    $userFullName = userHelper->getUserFullName($item['userId']);
//                    $userImage = userHelper->getUserImage($item['userId']);
//                    $label = (($item['isProcessLog']) ? $item['defaultLabel'] : $statusDictionary[$item['confirmation']]['label']);
//                    $cycleElement .= <<<HTML
//                <li class="timeline-items timeline-icon-{$statusDictionary[$item['confirmation']]['bs-color']} active">
//                    <div class="timeline-time" dir="ltr">
//                        {$datetime}
//                    </div>
//
//                    <p class="timeline-text">
//                        {$label}
//                        توسط
//                        {$userFullName}
//                    </p>
//
//                    <div class="timeline-content mb-1">
//                        <img src="{$userImage}"
//                             alt="userImage"
//                             width="36"
//                             height="36"
//                             class="mr-50 rounded-circle">
//
//                        توضیحات: {$item['description']}
//                    </div>
//                </li>
//            HTML;
//                }
//            }
//
//            $lastLog = $getCartableCirculationLog['lastLog'] ?? [];
//            $confirmation = $lastLog['confirmation'] ?? null;
//            $actionButtons = '';
//
//            if ($getData->process_status == 1) {
//                $confirmation = 1;
//            }
//
//            if ($lastLog) {
//                $userId = $lastLog['userId'] ?? 0;
//
//                $userName = userHelper->getUserFullName($userId);
//                $userImage = userHelper->getUserImage($userId);
//                $permissionName = permissionHelper->getUserPermissionName($lastLog['permissionId'] ?? 0);
//
//                if ($userId == userObject()->userId) {
//                    $actionButtons = <<<HTML
//            <button class="btn btn-icon btn-light-success mb-1 actionCartable"
//                    data-definition-id="{$cartableDefinition->id}"
//                    data-request-id="{$getData->id}"
//                    data-action="approve"
//                    data-toggle="tooltip"
//                    data-placement="bottom"
//                    data-original-title="تایید نهایی">
//                <i class="cursor-pointer bx bx-check m-0"></i>
//            </button>
//
//            <button class="btn btn-icon btn-light-danger mb-1 actionCartable"
//                    data-definition-id="{$cartableDefinition->id}"
//                    data-request-id="{$getData->id}"
//                    data-action="reject"
//                    data-toggle="tooltip"
//                    data-placement="bottom"
//                    data-original-title="عدم تایید">
//                <i class="cursor-pointer bx bx-x m-0"></i>
//            </button>
//        HTML;
//                }
//
//            } else {
//                $userId = $getData->user_id;
//                $getUser = UserModel::query()->find($userId);
//
//                $userName = userHelper->getUserFullName($userId);
//                $userImage = userHelper->getUserImage($userId);
//                $permissionName = permissionHelper->getUserPermissionName($getUser->permission_id);
//
//                if ($userId == userObject()->userId) {
//                    $actionButtons = match ($getData->process_status) {
//                        null => <<<HTML
//                                <button class="btn btn-icon btn-light-info mb-1 submitCartable"
//                                        data-definition-id="{$cartableDefinition->id}"
//                                        data-request-id="{$getData->id}"
//                                        data-toggle="tooltip"
//                                        data-placement="bottom"
//                                        data-original-title="ارسال کارتابل">
//                                    <i class="cursor-pointer bx bx-send m-0"></i>
//                                </button>
//                            HTML,
//                        2 => <<<HTML
//                                <button class="btn btn-icon btn-light-warning mb-1 submitCartable"
//                                        data-definition-id="{$cartableDefinition->id}"
//                                        data-request-id="{$getData->id}"
//                                        data-toggle="tooltip"
//                                        data-placement="bottom"
//                                        data-original-title="ارسال مجدد کارتابل">
//                                    <i class="cursor-pointer bx bx-send m-0"></i>
//                                </button>
//                            HTML,
//                        default => ''
//                    };
//                }
//
//            }
//
//            $html = <<<HTML
//        <div class="row">
//            <div class="col-12">
//                <div class="card collapse-header">
//
//                    <div id="headingCollapse1" class="card-header">
//
//                        <div class="row border">
//
//                            <div class="col-12 p-1 col-sm-3 text-center">
//                                <img src="{$userImage}"
//                                     class="rounded"
//                                     alt="group image"
//                                     width="120"
//                                     height="120">
//                            </div>
//
//                            <div class="col-12 pt-1 px-0 col-sm-6">
//
//                                <div class="row">
//
//                                    <div class="col-12 text-center text-sm-left">
//                                        <h6 class="media-heading mb-0 primary-font">
//                                            {$userName}
//
//                                            <div class="badge badge-light-{$statusDictionary[$confirmation]['bs-color']}">
//                                                {$statusDictionary[$confirmation]['label']}
//                                            </div>
//                                        </h6>
//
//                                        <small class="text-muted align-top line-height-2">
//                                            {$permissionName}
//                                        </small>
//                                    </div>
//
//                                    <div class="col-12 text-center text-sm-left">
//
//                                        <div class="mb-1 mt-50 line-height-2">
//                                            <small>آخرین بازدید: -</small>
//                                        </div>
//
//                                        {$actionButtons}
//
//                                    </div>
//
//                                </div>
//
//                            </div>
//
//                            <div class="col-12 col-sm-3 mt-1">
//
//                                <h6 class="text-center">مشخصات کارتابل</h6>
//
//                                <p>عنوان: {$cartableDefinition->form_persian_title}</p>
//
//                                <span>وضعیت:</span>
//
//                                <div class="badge badge-light-{$processDictionary[$getData->process_status]['bs-color']}">
//                                    {$processDictionary[$getData->process_status]['label']}
//                                </div>
//
//                            </div>
//
//                            <div class="col-12 pb-1 text-center">
//
//                                <section id="collapsible">
//                                    <div class="collapsible">
//                                        <button type="button"
//                                                class="btn btn-sm p-0"
//                                                data-toggle="collapse"
//                                                role="button"
//                                                data-target="#collapse_{$cartableDefinition->form_english_title}"
//                                                aria-expanded="true"
//                                                aria-controls="collapse_{$cartableDefinition->form_english_title}">
//
//                                            مشاهده جزئیات
//                                            <i class="bx bx-down-arrow"></i>
//
//                                        </button>
//                                    </div>
//                                </section>
//
//                            </div>
//
//                        </div>
//
//                    </div>
//
//                    <div id="collapse_{$cartableDefinition->form_english_title}"
//                         class="collapse border"
//                         role="tabpanel"
//                         aria-labelledby="headingCollapse1"
//                         style="overflow-y:auto;max-height:60vh">
//
//                        <div class="card-content p-1">
//
//                            <ul class="widget-timeline">
//                                <div class="col-12">
//                                    {$cycleElement}
//                                </div>
//                            </ul>
//
//                        </div>
//
//                    </div>
//
//                </div>
//            </div>
//        </div>
//    HTML;
//
//        }
//        return $html;
//    }



    public function getActivityLogView(): string
    {
        $getData = $this->getData();

        if (!$getData) {
            return '';
        }

        $getCartableCirculationLog = $this->getCartableCirculationLog();

        $cartableDefinition = CartableDefinitionModel::query()
            ->find($getData->cartable_definition_id);

        if (!$cartableDefinition) {
            return '';
        }

        /*
         * Escape helper
         */
        $escape = static function ($value): string {
            return htmlspecialchars(
                (string)($value ?? ''),
                ENT_QUOTES | ENT_SUBSTITUTE,
                'UTF-8'
            );
        };

        /*
         * Status dictionaries
         */
        $statusDictionary = [
            '' => [
                'label' => 'در انتظار ارسال',
                'bs-color' => 'warning',
                'icon' => 'bx-time-five',
            ],
            0 => [
                'label' => 'در انتظار بررسی',
                'bs-color' => 'info',
                'icon' => 'bx-hourglass',
            ],
            1 => [
                'label' => 'تأیید نهایی',
                'bs-color' => 'success',
                'icon' => 'bx-check-circle',
            ],
            2 => [
                'label' => 'عدم تأیید',
                'bs-color' => 'danger',
                'icon' => 'bx-x-circle',
            ],
            3 => [
                'label' => 'در انتظار بررسی مجدد',
                'bs-color' => 'warning',
                'icon' => 'bx-refresh',
            ],
        ];

        $processDictionary = [
            '' => [
                'label' => 'در انتظار ارسال',
                'bs-color' => 'warning',
                'icon' => 'bx-time-five',
            ],
            0 => [
                'label' => 'در حال گردش',
                'bs-color' => 'info',
                'icon' => 'bx-git-branch',
            ],
            1 => [
                'label' => 'اتمام فرآیند',
                'bs-color' => 'success',
                'icon' => 'bx-check-circle',
            ],
            2 => [
                'label' => 'لغو فرآیند',
                'bs-color' => 'danger',
                'icon' => 'bx-x-circle',
            ],
            3 => [
                'label' => 'برگشت از کارتابل',
                'bs-color' => 'warning',
                'icon' => 'bx-undo',
            ],
        ];

        /*
         * Normalize logs
         */
        $circle = $getCartableCirculationLog['circle'] ?? [];
        $lastLog = $getCartableCirculationLog['lastLog'] ?? [];

        if (!is_array($circle)) {
            $circle = [];
        }

        if (!is_array($lastLog)) {
            $lastLog = [];
        }

        /*
         * Request information
         */
        $requestId = (int)$getData->id;
        $definitionId = (int)$cartableDefinition->id;

        $collapseId = 'cc_activity_' . $definitionId . '_' . $requestId;

        $currentUserId = (int)(userObject()->userId ?? 0);

        $processStatus = $getData->process_status ?? null;

        /*
         * Confirmation status
         * If process is completed, confirmation is final.
         */
        $confirmation = $lastLog['confirmation']
            ?? $getData->confirmation_status
            ?? null;

        if ((int)$processStatus === 1) {
            $confirmation = 1;
        }

        $confirmationKey = $confirmation === null || $confirmation === ''
            ? ''
            : (int)$confirmation;

        $processKey = $processStatus === null || $processStatus === ''
            ? ''
            : (int)$processStatus;

        $currentStatus = $statusDictionary[$confirmationKey]
            ?? $statusDictionary[''];

        $currentProcess = $processDictionary[$processKey]
            ?? $processDictionary[''];

        /*
         * Last activity user
         */
        $userId = 0;
        $userName = '';
        $userImage = '';
        $permissionName = '';

        if (!empty($lastLog)) {

            $userId = (int)($lastLog['userId'] ?? 0);

            $permissionId = (int)($lastLog['permissionId'] ?? 0);

        } else {

            $userId = (int)($getData->user_id ?? 0);

            $getUser = UserModel::query()->find($userId);

            $permissionId = (int)($getUser->permission_id ?? 0);
        }

        if ($userId > 0) {
            $userName = userHelper->getUserFullName($userId);
            $userImage = userHelper->getUserImage($userId);

            $permissionName = permissionHelper->getUserPermissionName(
                $permissionId
            );
        }

        /*
         * Action buttons
         */
        $actionButtons = '';

        if (!empty($lastLog)) {

            if ($userId === $currentUserId) {

                $actionButtons .=
                    '<button type="button"
                    class="cc-activity-btn cc-activity-btn-success actionCartable"
                    data-definition-id="' . $definitionId . '"
                    data-request-id="' . $requestId . '"
                    data-action="approve"
                    data-toggle="tooltip"
                    data-placement="bottom"
                    title="تأیید نهایی">
                    <i class="bx bx-check"></i>
                    <span>تأیید نهایی</span>
                </button>';

                $actionButtons .=
                    '<button type="button"
                    class="cc-activity-btn cc-activity-btn-danger actionCartable"
                    data-definition-id="' . $definitionId . '"
                    data-request-id="' . $requestId . '"
                    data-action="reject"
                    data-toggle="tooltip"
                    data-placement="bottom"
                    title="عدم تأیید">
                    <i class="bx bx-x"></i>
                    <span>عدم تأیید</span>
                </button>';
            }

        } else {

            if ($userId === $currentUserId) {

                if ($processStatus === null) {

                    $actionButtons =
                        '<button type="button"
                        class="cc-activity-btn cc-activity-btn-primary submitCartable"
                        data-definition-id="' . $definitionId . '"
                        data-request-id="' . $requestId . '"
                        data-toggle="tooltip"
                        data-placement="bottom"
                        title="ارسال به کارتابل">
                        <i class="bx bx-send"></i>
                        <span>ارسال به کارتابل</span>
                    </button>';

                } elseif ((int)$processStatus === 2) {

                    $actionButtons =
                        '<button type="button"
                        class="cc-activity-btn cc-activity-btn-warning submitCartable"
                        data-definition-id="' . $definitionId . '"
                        data-request-id="' . $requestId . '"
                        data-toggle="tooltip"
                        data-placement="bottom"
                        title="ارسال مجدد کارتابل">
                        <i class="bx bx-send"></i>
                        <span>ارسال مجدد</span>
                    </button>';
                }
            }
        }

        /*
         * Last activity date
         */
        $lastActivityDate = '-';

        if (!empty($lastLog['timestamp'])) {

            $lastTimestamp = (int)$lastLog['timestamp'];

            $lastActivityDate = jdate(
                'Y/m/d H:i:s',
                $lastTimestamp
            );

        } elseif (!empty($lastLog['created_at'])) {

            $lastTimestamp = is_numeric($lastLog['created_at'])
                ? (int)$lastLog['created_at']
                : strtotime($lastLog['created_at']);

            if ($lastTimestamp) {
                $lastActivityDate = jdate(
                    'Y/m/d H:i:s',
                    $lastTimestamp
                );
            }

        } else {

            $timestamps = array_filter(
                array_keys($circle),
                static function ($value) {
                    return is_numeric($value);
                }
            );

            if (!empty($timestamps)) {
                $lastTimestamp = max($timestamps);

                $lastActivityDate = jdate(
                    'Y/m/d H:i:s',
                    (int)$lastTimestamp
                );
            }
        }

        /*
         * Timeline
         */
        $cycleElement = '';
        $historyCount = 0;

        foreach ($circle as $timestamp => $items) {

            if (!is_array($items)) {
                continue;
            }

            foreach ($items as $item) {

                if (!is_array($item)) {
                    continue;
                }

                $historyCount++;

                $itemUserId = (int)($item['userId'] ?? 0);

                $itemUserName = $itemUserId > 0
                    ? userHelper->getUserFullName($itemUserId)
                    : 'کاربر سیستم';

                $itemUserImage = $itemUserId > 0
                    ? userHelper->getUserImage($itemUserId)
                    : '';

                $isProcessLog = !empty($item['isProcessLog']);

                $itemConfirmation = $item['confirmation'] ?? null;

                $itemConfirmationKey = $itemConfirmation === null
                    ? ''
                    : (int)$itemConfirmation;

                $itemStatus = $statusDictionary[$itemConfirmationKey]
                    ?? $statusDictionary[''];

                $itemLabel = $isProcessLog
                    ? ($item['defaultLabel'] ?? 'ثبت عملیات')
                    : $itemStatus['label'];

                $itemDescription = $item['description'] ?? '';

                /*
                 * Timeline date
                 */
                if (is_numeric($timestamp)) {

                    $itemDate = jdate(
                        'Y/m/d',
                        (int)$timestamp
                    );

                    $itemTime = jdate(
                        'H:i:s',
                        (int)$timestamp
                    );

                } else {

                    $itemDate = (string)$timestamp;
                    $itemTime = '';
                }

                $itemIcon = $isProcessLog
                    ? 'bx-git-branch'
                    : $itemStatus['icon'];

                $itemColor = $isProcessLog
                    ? 'info'
                    : $itemStatus['bs-color'];

                /*
                 * Safe values
                 */
                $safeItemUserName = $escape($itemUserName);
                $safeItemLabel = $escape($itemLabel);
                $safeItemDescription = nl2br(
                    $escape($itemDescription)
                );

                $safeItemDate = $escape($itemDate);
                $safeItemTime = $escape($itemTime);
                $safeItemColor = $escape($itemColor);
                $safeItemIcon = $escape($itemIcon);

                $safeItemUserImage = $escape($itemUserImage);

                /*
                 * Timeline avatar
                 */
                if (!empty($itemUserImage)) {

                    $itemImageHtml =
                        '<img src="' . $safeItemUserImage . '"
                        alt="' . $safeItemUserName . '">';

                } else {

                    $itemImageHtml = '<i class="bx bx-user"></i>';
                }

                /*
                 * Timeline item
                 */
                $cycleElement .=
                    '<div class="cc-activity-timeline-item">

                    <div class="cc-activity-timeline-marker ' . $safeItemColor . '">
                        <i class="bx ' . $safeItemIcon . '"></i>
                    </div>

                    <div class="cc-activity-timeline-card">

                        <div class="cc-activity-timeline-top">

                            <div class="cc-activity-timeline-user">

                                <div class="cc-activity-timeline-avatar">
                                    ' . $itemImageHtml . '
                                </div>

                                <div class="cc-activity-timeline-user-info">
                                    <strong>' . $safeItemUserName . '</strong>
                                    <span>' . $safeItemLabel . '</span>
                                </div>

                            </div>

                            <span class="cc-activity-timeline-status ' . $safeItemColor . '">
                                ' . $safeItemLabel . '
                            </span>

                        </div>

                        <div class="cc-activity-timeline-description">
                            ' . $safeItemDescription . '
                        </div>

                        <div class="cc-activity-timeline-footer">

                            <span>
                                <i class="bx bx-calendar"></i>
                                ' . $safeItemDate . '
                            </span>

                            <span>
                                <i class="bx bx-time"></i>
                                ' . $safeItemTime . '
                            </span>

                        </div>

                    </div>

                </div>';
            }
        }

        /*
         * Main profile image
         */
        $safeUserName = $escape($userName);
        $safeUserImage = $escape($userImage);
        $safePermissionName = $escape($permissionName);

        if (!empty($userImage)) {

            $profileImage =
                '<img src="' . $safeUserImage . '"
                alt="' . $safeUserName . '">';

        } else {

            $profileImage = '<i class="bx bx-user"></i>';
        }

        /*
         * Main information
         */
        $safeDefinitionTitle = $escape(
            $cartableDefinition->form_persian_title ?? ''
        );

        $safeCurrentStatus = $escape($currentStatus['label']);
        $safeCurrentStatusClass = $escape($currentStatus['bs-color']);
        $safeCurrentStatusIcon = $escape($currentStatus['icon']);

        $safeProcessStatus = $escape($currentProcess['label']);
        $safeProcessStatusClass = $escape($currentProcess['bs-color']);
        $safeProcessStatusIcon = $escape($currentProcess['icon']);

        $safeLastActivityDate = $escape($lastActivityDate);

        /*
         * History content
         */
        $historyToggle = '';
        $historyContent = '';
        $emptyHistory = '';

        if ($historyCount > 0) {

            $historyToggle =
                '<button
                type="button"
                class="cc-activity-toggle"
                data-toggle="collapse"
                data-target="#' . $collapseId . '"
                aria-expanded="false"
                aria-controls="' . $collapseId . '">

                مشاهده سوابق
                <i class="bx bx-chevron-down"></i>

            </button>';

            $historyContent =
                '<div class="collapse cc-activity-collapse" id="' . $collapseId . '">

                <div class="cc-activity-history">

                    <div class="cc-activity-timeline">
                        ' . $cycleElement . '
                    </div>

                </div>

            </div>';

        } else {

            $emptyHistory =
                '<div class="cc-activity-empty">

                <i class="bx bx-history"></i>

                <strong>تاریخچه‌ای ثبت نشده است</strong>

                <span>
                    پس از انجام اولین اقدام، سوابق گردش درخواست در این قسمت نمایش داده می‌شود.
                </span>

            </div>';
        }

        /*
         * Final HTML
         */
        $html =
            '<div class="cc-activity-wrapper">

            <div class="cc-activity-card">

                <div class="cc-activity-header">

                    <div class="cc-activity-header-title">

                        <span class="cc-activity-header-icon">
                            <i class="bx bx-git-branch"></i>
                        </span>

                        <div>
                            <h4>گردش کارتابل</h4>
                            <span>وضعیت درخواست و سوابق اقدامات انجام شده</span>
                        </div>

                    </div>

                    <div class="cc-activity-header-status">

                        <span class="cc-activity-status-label">
                            وضعیت درخواست
                        </span>

                        <span class="cc-activity-status-badge status-' . $safeCurrentStatusClass . '">
                            <i class="bx ' . $safeCurrentStatusIcon . '"></i>
                            ' . $safeCurrentStatus . '
                        </span>

                    </div>

                </div>

                <div class="cc-activity-main">

                    <div class="cc-activity-profile">

                        <div class="cc-activity-avatar">
                            ' . $profileImage . '
                        </div>

                        <div class="cc-activity-profile-info">

                            <span class="cc-activity-caption">
                                مسئول آخرین اقدام
                            </span>

                            <h5>' . $safeUserName . '</h5>

                            <span class="cc-activity-user-role">
                                ' . $safePermissionName . '
                            </span>

                        </div>

                    </div>

                    <div class="cc-activity-process">

                        <div class="cc-activity-process-item">

                            <span class="cc-activity-process-label">
                                عنوان کارتابل
                            </span>

                            <strong>' . $safeDefinitionTitle . '</strong>

                        </div>

                        <div class="cc-activity-process-divider"></div>

                        <div class="cc-activity-process-item">

                            <span class="cc-activity-process-label">
                                وضعیت فرآیند
                            </span>

                            <span class="cc-activity-process-status status-' . $safeProcessStatusClass . '">
                                <i class="bx ' . $safeProcessStatusIcon . '"></i>
                                ' . $safeProcessStatus . '
                            </span>

                        </div>

                        <div class="cc-activity-process-divider"></div>

                        <div class="cc-activity-process-item">

                            <span class="cc-activity-process-label">
                                آخرین اقدام
                            </span>

                            <strong>' . $safeLastActivityDate . '</strong>

                        </div>

                    </div>

                </div>';

        /*
         * Action section
         */
        if ($actionButtons !== '') {

            $html .=
                '<div class="cc-activity-actions">

                <div class="cc-activity-actions-info">
                    <i class="bx bx-info-circle"></i>
                    <span>
                        برای ادامه فرآیند، اقدام موردنظر را انتخاب کنید.
                    </span>
                </div>

                <div class="cc-activity-actions-buttons">
                    ' . $actionButtons . '
                </div>

            </div>';
        }

        /*
         * History section
         */
        $html .=
            '<div class="cc-activity-history-header">

            <div class="cc-activity-history-title">

                <i class="bx bx-history"></i>

                <span>تاریخچه گردش درخواست</span>

                <span class="cc-activity-history-count">
                    ' . $historyCount . ' مرحله
                </span>

            </div>

            ' . $historyToggle . '

        </div>

        ' . $historyContent . '

        ' . $emptyHistory . '

            </div>

        </div>';

        return $html;
    }



    /**
     * @throws Exception
     */
    public
    function getData()
    {
        $get = $this->getDataModel()->find($this->getRequestId());

        if ($get) {
            return $get;
        } else {
            throw new Exception('request not found');
        }
    }

}