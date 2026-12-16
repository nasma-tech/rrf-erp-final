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
                        <h4 class="card-title">لیست {$pluralName}</h4>
                        <div class="heading-elements">
                            {$buttonHelper->reloadAndBackButton()}
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-12">
                <div class="card shadow" style="margin-top: 3px">
                    <div class="card-content">
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table table-hover table-striped text-center tableDataShow" id="table"
                                       style="background-color: #fff;border-radius: 5px;">
                                    <thead class="thead-dark">
                                    <tr>
                                        <th class="border">#</th>
                                        <th class="border">شماره پیشنهاد</th>
                                        <th class="border">تاریخ صدور</th>
                                        <th class="border">ساعت صدور</th>
                                        <th class="border">تاریخ بروزرسانی</th>
                                        <th class="border">ساعت بروزرسانی</th>
                                        <th class="border">مشتری</th>
                                        <th class="border">برند</th>
                                        <th class="border">استان</th>
                                        <th class="border">شهر</th>
                                        <th class="border">کارشناس</th>
                                        <th class="border">عملیات</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    {foreach $getData as $item}
                                        <tr>
                                            <td class="border">{counter}</td>
                                            <td class="border">{$item.price_suggestion_number}</td>
                                            <td class="border">{jdate("Y/m/d",strtotime($item.created_at))}</td>
                                            <td class="border">{jdate("H:i",strtotime($item.created_at))}</td>
                                            <td class="border">{(strtotime($item.updated_at) != strtotime($item.created_at))?jdate("Y/m/d",strtotime($item.updated_at)):' - '}</td>
                                            <td class="border">{(strtotime($item.updated_at) != strtotime($item.created_at))?jdate("H:i",strtotime($item.updated_at)):' - '}</td>
                                            <td class="border">{$item.contactData.contactFullName}</td>
                                            <td class="border">{$item.brand.label}</td>
                                            <td class="border">{$item.state.title}</td>
                                            <td class="border">{$item.city.title}</td>
                                            <td class="border">{$item.expert.full_name}</td>
                                            <td class="border">
                                                <div class="dropup">
                                                    <span class="bx bx-dots-vertical-rounded font-medium-3 dropdown-toggle nav-hide-arrow cursor-pointer"
                                                          data-toggle="dropdown" aria-haspopup="true"
                                                          aria-expanded="false" role="menu"></span>

                                                    <div class="dropdown-menu" x-placement="bottom-start">
                                                        <a
                                                                class="dropdown-item"
                                                                href="/PriceSuggestion/ExportSuggestion/{$item.id}"
                                                                target="_blank"
                                                                style="cursor: pointer"
                                                        >
                                                            <i class="bx bxs-file-pdf mr-1"></i>
                                                            خروجی PDF
                                                        </a>
                                                    </div>
                                                </div>
                                            </td>
                                        </tr>
                                    {/foreach}
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>


{include 'sections/footer.tpl'}