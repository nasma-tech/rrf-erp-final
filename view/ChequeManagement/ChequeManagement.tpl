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
                            {$buttonHelper->refreshBtn()}
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-12">
                <div class="card shadow" style="margin-top: 3px">
                    <div class="card-content">
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table table-hover table-striped tableDataShow text-center" id="table"
                                       style="background-color: #fff;border-radius: 5px;">
                                    <thead class="thead-dark">
                                    <tr>
                                        <th class="border">شماره چک صیادی</th>
                                        <th class="border">صاحب حساب</th>
                                        <th class="border">تاریخ ثبت چک</th>
                                        <th class="border">تاریخ سررسید</th>
                                        <th class="border">مبلغ (ریال)</th>
                                        <th class="border">آخرین وضعیت</th>
                                        <th class="border">عملیات</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    {if $overdueList|default:''}
                                        {foreach $overdueList as $item}
                                            <tr>
                                                <td class="border">{$item.cheque_number}</td>
                                                <td class="border">{$item.paymentManagement.contact.contactFullName|default:'ثبت نشده'}</td>
                                                <td class="border">{$item.createdDate}</td>
                                                <td class="border">{$item.depositDate}</td>
                                                <td class="border">{$item.cheque_amount|default:0|number_format}</td>
                                                <td class="border">
                                                    {if $item.chequeStatus}
                                                        {if $item.chequeStatus.cheque_status == 'collected'}
                                                            <span class="badge badge-success w-100">وصول شده</span>
                                                        {elseif $item.chequeStatus.cheque_status == 'returned'}
                                                            <span class="badge badge-danger w-100">برگشت خورده</span>
                                                        {else}
                                                            <span class="badge badge-warning w-100">در انتظار وصول</span>
                                                        {/if}
                                                    {else}
                                                        <span class="badge badge-warning w-100">در انتظار وصول</span>
                                                    {/if}
                                                </td>
                                                <td class="border">
                                                    <div class="dropup">
                                                    <span class="bx bx-dots-vertical-rounded font-medium-3 dropdown-toggle nav-hide-arrow cursor-pointer"
                                                          data-toggle="dropdown" aria-haspopup="true"
                                                          aria-expanded="false" role="menu">
                                                    </span>
                                                        <div class="dropdown-menu" x-placement="bottom-start"
                                                             style="position: absolute; will-change: transform; top: 0px; left: 0px; transform: translate3d(22px, 20px, 0px);">
                                                            <a class="dropdown-item" target="_blank"
                                                               href="/ChequeManagement/viewIndex/{$item.id}"><i
                                                                        class="bx bx-git-branch mr-1"></i>عملیات</a>
                                                        </div>
                                                    </div>
                                                </td>
                                            </tr>
                                        {/foreach}
                                        {else}
                                        {foreach $list as $item}
                                            <tr>
                                                <td class="border">{$item.cheque_number}</td>
                                                <td class="border">{$item.paymentManagement.contact.contactFullName|default:'ثبت نشده'}</td>
                                                <td class="border">{$item.createdDate}</td>
                                                <td class="border">{$item.depositDate}</td>
                                                <td class="border">{$item.cheque_amount|default:0|number_format}</td>
                                                <td class="border">
                                                    {if $item.chequeStatus}
                                                        {if $item.chequeStatus.cheque_status == 'collected'}
                                                            <span class="badge badge-success w-100">وصول شده</span>
                                                        {elseif $item.chequeStatus.cheque_status == 'returned'}
                                                            <span class="badge badge-danger w-100">برگشت خورده</span>
                                                        {else}
                                                            <span class="badge badge-warning w-100">در انتظار وصول</span>
                                                        {/if}
                                                    {else}
                                                        <span class="badge badge-warning w-100">در انتظار وصول</span>
                                                    {/if}
                                                </td>
                                                <td class="border">
                                                    <div class="dropup">
                                                    <span class="bx bx-dots-vertical-rounded font-medium-3 dropdown-toggle nav-hide-arrow cursor-pointer"
                                                          data-toggle="dropdown" aria-haspopup="true"
                                                          aria-expanded="false" role="menu">
                                                    </span>
                                                        <div class="dropdown-menu" x-placement="bottom-start"
                                                             style="position: absolute; will-change: transform; top: 0px; left: 0px; transform: translate3d(22px, 20px, 0px);">
                                                            <a class="dropdown-item" target="_blank"
                                                               href="/ChequeManagement/viewIndex/{$item.id}"><i
                                                                        class="bx bx-git-branch mr-1"></i>عملیات</a>
                                                        </div>
                                                    </div>
                                                </td>
                                            </tr>
                                        {/foreach}
                                    {/if}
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