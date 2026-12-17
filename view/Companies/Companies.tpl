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
                            {$buttonHelper->createAndBackButton({$singleName})}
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
                                        <th class="border">عنوان</th>
                                        <th class="border">تاریخ تاسیس</th>
                                        <th class="border">شناسه ملی</th>
                                        <th class="border">شماره ثبت</th>
                                        <th class="border">کد اقتصادی</th>
                                        <th class="border">کد پستی</th>
                                        <th class="border">عملیات</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    {foreach $list as $key=>$item}
                                        <tr>
                                            <td class="border">{$key+1}</td>
                                            <td class="border">{$item.company_name}</td>
                                            <td class="border">{$item.establishment_date}</td>
                                            <td class="border"><code>{$item.national_ID}</code></td>
                                            <td class="border">{$item.registration_number}</td>
                                            <td class="border">{$item.economic_code}</td>
                                            <td class="border">{$item.postal_code}</td>
                                            <td class="border">
                                                {$buttonHelper->mainButton($item.id)}
                                            </td>
                                        </tr>
                                    {/foreach}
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