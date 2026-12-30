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
                                <table class="table table-hover table-striped text-center tableDataShow" id="table" style="background-color: #fff;border-radius: 5px;">
                                    <thead class="thead-dark">
                                        <tr>
                                            <th class="border">#</th>
                                            <th class="border">مشتری</th>
                                            <th class="border">استان</th>
                                            <th class="border">شهر</th>
                                            <th class="border">عنوان پیگیری</th>
                                            <th class="border">تاریخ ثبت</th>
                                            <th class="border">تاریخ پیگیری</th>
                                            <th class="border">کارشناس</th>
                                            <th class="border">وضعیت پیگیری</th>
                                            <th class="border">عملیات</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                    {foreach $list as $key=>$item}
                                        <tr>
                                            <td class="border">{$key+1}</td>
                                            <td class="border">{$item.contactProject.contactData.contactFullName}</td>
                                            <td class="border">{$item.contactProject.contactData.stateDate.title|default:'نامشخص'}</td>
                                            <td class="border">{$item.contactProject.contactData.cityDate.title|default:'نامشخص'}</td>
                                            <td class="border">{$item.followUpActionTitleData.title}</td>
                                            <td class="border">{$item.createdDate}</td>
                                            <td class="border">{jdate("Y/m/d",$item.next_followUp_date)}</td>
                                            <td class="border">{$item.userData.full_name}</td>
                                            <td class="border">
                                                {if $item.followUpActionData}
                                                    <div class="badge badge-light-success w-100">نتیجه ثبت شده</div>
                                                {else}
                                                    <div class="badge badge-light-warning w-100">بدون نتیجه</div>
                                                {/if}
                                            </td>
                                            <td class="border">
                                                {$buttonHelper->customMainButton($item.id,[
                                                    $buttonHelper->customButton('پیگیری','bx-phone-call',"/ContactProjects/ContactProjectDetail/{$item.contact_project_id}")
                                                ])}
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