<?php

namespace App\Controllers\PriceSuggestion;

use App\Controllers\scheme\ControllerScheme;
use App\Models\brandsModel\brandsModel;
use App\Models\CityModel\CityModel;
use App\Models\ContactProjectsFollowUpModel\ContactProjectsFollowUpModel;
use App\Models\ContactProjectsModel\ContactProjectsModel;
use App\Models\CountryModel\CountryModel;
use App\Models\marketersModel\marketersModel;
use App\Models\PriceSuggestionModel\PriceSuggestionModel;
use App\Models\PriceSuggestionProductModel\PriceSuggestionProductModel;
use App\Models\ProductModel\ProductModel;
use App\Models\SalesTeamModel\SalesTeamModel;
use App\Models\StateModel\StateModel;

class PriceSuggestion extends ControllerScheme
{
    const string singleName = 'پیشنهاد قیمت';
    const string pluralName = 'پیشنهادات قیمت';
    protected string $defaultModel = PriceSuggestionModel::class;

    public function main()
    {
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->setModel($this->defaultModel::all());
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
            //'js/PriceSuggestion/PriceSuggestion'
        ],
            ['vendors/css/tables/datatable/datatables.min'],
            [
                //vars
            ])->display('PriceSuggestion/PriceSuggestion.tpl');
    }

    public function createPriceSuggestion($projectId, $followUpId): void
    {
        $contactProjectData = ContactProjectsModel::query()
            ->with([
                'contactData'
            ])->find($projectId);
        $contactProjectFollowUpData = ContactProjectsFollowUpModel::query()->find($followUpId);
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        view->ui([
            'js/PriceSuggestion/createPriceSuggestion'
        ], [],
            [
                'contactProjectData' => $contactProjectData,
                'contactProjectFollowUpData' => $contactProjectFollowUpData,
                'brands' => brandsModel::query()->get(),
                'countries' => CountryModel::query()->get(),
                'states' => StateModel::query()->where('country_id', 102)->get(),
                'saleTeams' => SalesTeamModel::query()->get(),
                'marketers' => marketersModel::query()->get()
            ]
        )->display('PriceSuggestion/add|edit-PriceSuggestion.tpl');
    }

    public function editPriceSuggestion($id): void
    {
        $getData = PriceSuggestionModel::query()->find($id);
        $getDataProduct = PriceSuggestionProductModel::query()->where('price_suggestion_id', $getData->id)->get();
        $contactProjectData = ContactProjectsModel::query()
            ->with([
                'contactData'
            ])->find($getData->contact_project_id);
        $contactProjectFollowUpData = ContactProjectsFollowUpModel::query()->find($getData->contact_project_followup_id);
        view->setPageTitle(self::pluralName);
        view->setSingleName(self::singleName);
        view->setPluralName(self::pluralName);
        //name this model
        view->setModel($getData);

        view->ui([
            'js/PriceSuggestion/createPriceSuggestion'
        ], [], [
            'getDataProduct' => $getDataProduct,
            'contactProjectData' => $contactProjectData,
            'contactProjectFollowUpData' => $contactProjectFollowUpData,
            'brands' => brandsModel::query()->get(),
            'countries' => CountryModel::query()->get(),
            'states' => StateModel::query()->where('country_id', 102)->get(),
            'cities' => CityModel::query()->where('state_id', $getData->state_id)->get(),
            'products' => ProductModel::query()->where('brand_id', $getData->brand_id)->get(),
            'saleTeams' => SalesTeamModel::query()->get(),
            'marketers' => marketersModel::query()->get()
        ])->display('PriceSuggestion/add|edit-PriceSuggestion.tpl');
    }

    private function makePriceSuggestionNumber($id): string
    {
        $today = date('Y-m-d 00:00:00');
        $count = PriceSuggestionModel::query()->where('created_at', '>=', $today)->count();
        return 'PS-' . jdate("Ymd") . $count . '-' . $id;
    }

    public function addPriceSuggestion($projectId, $followUpId): void
    {
        csrf->csrfValidate();
        $data = $this->requestArray();
        $this->checkRequired([
            'productList' => 'محصولات انتخاب نشده است',
        ], $data);
        $contactProjectData = ContactProjectsModel::query()
            ->with([
                'contactData'
            ])->find($projectId);
        $makeData = [
            'contact_id' => $contactProjectData->contactData->id,
            'contact_project_id' => $projectId,
            'contact_project_followup_id' => $followUpId,
            'brand_id' => $data['brand_id'] ?? null,
            'sale_team_id' => $data['sale_team_id'] ?? null,
            'country_id' => $data['country_id'],
            'state_id' => $data['state_id'],
            'city_id' => $data['city_id'],
            'marketer_id' => $data['marketer_id'] ?? null,
            'description' => $data['description'],
            'day_validity' => $data['day_validity'],
            'day_validity_timestamp' => time() + $data['day_validity'] * 86400,
            'user_id' => userObject()->userId
        ];
        $addPriceSuggestion = PriceSuggestionModel::query()->create($makeData);
        if ($addPriceSuggestion) {
            $addPriceSuggestion->update([
                'price_suggestion_number' => $this->makePriceSuggestionNumber($addPriceSuggestion->id)
            ]);
            foreach ($data['productList'] as $item) {
                $unitDiscount = 0;
                if ($item['discount_type'] == 'percentage') {
                    $unitDiscount = (numberNormalizer->removePriceSeparator($item['discount_unit_amount']) * numberNormalizer->removePriceSeparator($item['product_unit_price']) / 100);
                } else if ($item['discount_type'] == 'cash') {
                    $unitDiscount = numberNormalizer->removePriceSeparator($item['discount_unit_amount']);
                }
                $makeProduct = [
                    'price_suggestion_id' => $addPriceSuggestion->id,
                    'product_id' => $item['product_id'],
                    'product_child_id' => $item['product_child_id'] ?: null,
                    'unit_id' => $item['unit_id'],
                    'amount' => numberNormalizer->removePriceSeparator($item['product_amount']),
                    'unit_price' => numberNormalizer->removePriceSeparator($item['product_unit_price']),
                    'discount_type' => (($item['discount_type']) ?: 'noDiscount'),
                    'discount_unit_amount' => numberNormalizer->removePriceSeparator($item['discount_unit_amount']),
                    'discount_unit_amount_cash' => $unitDiscount,
                    'discount_amount' => numberNormalizer->removePriceSeparator($item['discount_amount']),
                    'total_unit_price' => numberNormalizer->removePriceSeparator($item['unit_price_after_discount']),
                    'total_product_price' => numberNormalizer->removePriceSeparator($item['product_amount']) * (numberNormalizer->removePriceSeparator($item['unit_price_after_discount'])),
                ];
                PriceSuggestionProductModel::query()->create($makeProduct);
            }
            $this->successCallBack("/ContactProjects/ContactProjectDetail/{$projectId}", 'پیشنهاد قیمت با موفقیت ثبت شد');
        } else {
            $this->failedCallBack("/PriceSuggestion/createPriceSuggestion/{$projectId}/{$followUpId}", 'خطا در ثبت پیشنهاد قیمت');
        }

    }


    public function updatePriceSuggestion($id): void
    {
        csrf->csrfValidate();

        $find = PriceSuggestionModel::query()->find($id);

        if ($find) {
            $data = $this->requestArray();

            $this->checkRequired([
                'productList' => 'محصولات انتخاب نشده است',
            ], $data);

            $makeData = [
                'brand_id' => $data['brand_id'] ?? null,
                'sale_team_id' => $data['sale_team_id'] ?? null,
                'country_id' => $data['country_id'],
                'state_id' => $data['state_id'],
                'city_id' => $data['city_id'],
                'marketer_id' => $data['marketer_id'] ?? null,
                'description' => $data['description'],
                'day_validity' => $data['day_validity'],
                'day_validity_timestamp' => time() + $data['day_validity'] * 86400,
            ];

            $update = $find->update($makeData);

            if ($update) {
                $makeProducts = [];

                foreach ($data['productList'] as $item) {
                    $unitDiscount = 0;

                    if ($item['discount_type'] == 'percentage') {
                        $unitDiscount = (
                            numberNormalizer->removePriceSeparator($item['discount_unit_amount']) *
                            numberNormalizer->removePriceSeparator($item['product_unit_price']) / 100
                        );
                    } else if ($item['discount_type'] == 'cash') {
                        $unitDiscount = numberNormalizer->removePriceSeparator(
                            $item['discount_unit_amount']
                        );
                    }

                    $makeProducts[] = [
                        'id' => !empty($item['productId']) ? $item['productId'] : null,
                        'price_suggestion_id' => $id,
                        'product_id' => $item['product_id'],
                        'product_child_id' => !empty($item['product_child_id']) ? $item['product_child_id'] : null,
                        'unit_id' => $item['unit_id'],
                        'amount' => numberNormalizer->removePriceSeparator($item['product_amount']),
                        'unit_price' => numberNormalizer->removePriceSeparator($item['product_unit_price']),
                        'discount_type' => $item['discount_type'] ?: 'noDiscount',
                        'discount_unit_amount' => numberNormalizer->removePriceSeparator($item['discount_unit_amount']),
                        'discount_unit_amount_cash' => $unitDiscount,
                        'discount_amount' => numberNormalizer->removePriceSeparator($item['discount_amount']),
                        'total_unit_price' => numberNormalizer->removePriceSeparator($item['unit_price_after_discount']),
                        'total_product_price' => numberNormalizer->removePriceSeparator($item['product_amount']) * numberNormalizer->removePriceSeparator($item['unit_price_after_discount']),
                    ];
                }

                PriceSuggestionProductModel::query()->upsert(
                    $makeProducts,
                    ['id'],
                    [
                        'product_id',
                        'product_child_id',
                        'unit_id',
                        'amount',
                        'unit_price',
                        'discount_type',
                        'discount_unit_amount',
                        'discount_unit_amount_cash',
                        'discount_amount',
                        'total_unit_price',
                        'total_product_price',
                    ]
                );

                $this->successCallBack(
                    "/ContactProjects/ContactProjectDetail/{$find->contact_project_id}",
                    'پیشنهاد قیمت با موفقیت ویرایش شد'
                );
            } else {
                $this->failedCallBack(
                    "/PriceSuggestion/createPriceSuggestion/{$find->contact_project_id}/{$find->contact_project_followup_id}",
                    'خطا در ویرایش پیشنهاد قیمت'
                );
            }
        }
    }


    public function removeProductRow(): void
    {
        $id = $this->requestArray()['id'];
        $delete = PriceSuggestionProductModel::query()->find($id)?->delete();
        if ($delete) {
            echo 'deleteSuccess';
        } else {
            echo 'DeleteFailed';
        }
    }

    public function ExportSuggestion(int $suggestId): void
    {
        $getSuggestion = $this->defaultModel::query()->find($suggestId);

        if ($getSuggestion) {
            $contactData = $getSuggestion->contactData;
            $brandData = $getSuggestion->brand;

            $contactPhone = $contactData->contactPhones;
            $invoiceDetail = $getSuggestion->invoiceDetail;
            $settings = $getSuggestion->settings;

            $data = [
                'title' => 'پیشنهاد قیمت',
                'number' => $getSuggestion->price_suggestion_number,
                'date' => jdate("Y/m/d", strtotime($getSuggestion->created_at)),
                'logo_path' => "Storage/brands/{$brandData->logo_address}",

                'customer' => [
                    'name' => $contactData->contactFullName,
                    'national_code' => $contactData->national_code,
                    'phone' => $contactPhone->first()->phone_number ?? '',
                    'postal_code' => $contactData->postal_code,
                    'address' => $contactData->address,
                ],
                'seller' => [
                    'name' => $brandData->company_name,
                    'national_code' => $brandData->national_id,
                    'phone' => $brandData->phone_number,
                    'postal_code' => $brandData->postal_code,
                    'address' => $brandData->address,
                ],

                'items' => $getSuggestion->priceSuggestionProducts->map(static function ($item) {
                    return [
                        'description' => $item->product->label,
                        'quantity' => $item->amount,
                        'unit' => $item->unit()->label,
                        'unit_price' => $item->total_unit_price,
                        'total' => $item->total_product_price,
                    ];
                })->all(),

                'conditions' => [],
                'bottom_invoice_text' => $getSuggestion->description,

                'applicant_name' => '',
                'signature_path' => "",
            ];

            $quotation = new \Packages\Quotation\QuotationGenerator($data, 'suggestion_template');

            $template = $quotation->render();

            $instance = new \Packages\Services\Pdf\MpdfService();

            $mpdf = $instance->makePdfObject([
                'debug' => true,
                'mode' => 'utf-8',
                'format' => 'A4',
                'setAutoTopMargin' => 'stretch',
                'setAutoBottomMargin' => 'stretch',
                'pagenumPrefix' => ' صفحه ',
                'nbpgPrefix' => ' از ',
                'margin_left' => 0,
                'margin_right' => 0,
                'margin_top' => 0,
                'margin_bottom' => 30
            ]);

            $mpdf->SetDirectionality('rtl');

            $stylesheet = file_get_contents(
                'packages/Quotation/templates/suggestion_template/suggestion_template.css'
            );

            $mpdf->AddPage();

            $mpdf->WriteHTML($stylesheet, 1);
            $mpdf->WriteHTML($template);

            $mpdf->SetProtection(
                ['print'],
                '',
                'OWrVap6Uet2sgQ'
            );

            $mpdf->Output('quotation.pdf', 'I');
        }
    }
}
