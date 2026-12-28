{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}
<div class="app-content content">
    <div class="content-overlay"></div>
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="card">
                    <div class="card-header">
                        <h4 class="card-title">لیست {$pluralName}</h4>
                        <div class="heading-elements">
                            {$buttonHelper->reloadButton()}
                        </div>
                    </div>
                    <div class="card-content">
                        <div class="card-body">
                            <div class="table-responsive table-responsive-lg table-responsive-sm table-responsive-xl">
                                <table class="table table-hover table-striped
                                tableDataShow text-center"
                                       style="background-color: #fff;border-radius: 5px;">
                                    <thead class="thead-dark">
                                    <tr>
                                        <th class="border">#</th>
                                        <th class="border">شماره پیشفاکتور</th>
                                        <th class="border">تاریخ صدور</th>
                                        <th class="border">ساعت صدور</th>
                                        <th class="border">بروزرسانی</th>
                                        <th class="border">ساعت بروزرسانی</th>
                                        <th class="border">مشتری</th>
                                        <th class="border">شرکت</th>
                                        <th class="border">برند</th>
                                        <th class="border">استان</th>
                                        <th class="border">شهر</th>
                                        <th class="border">کارشناس</th>
                                        <th class="border">پیش پرداخت</th>
                                        <th class="border">قرارداد</th>
                                        <th class="border">بازاریاب</th>
                                        <th class="border">عملیات</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    {foreach $list as $item}
                                        <tr>
                                            <td class="border">{counter}</td>
                                            <td class="border">
                                                {if $item.status != 0}
                                                    <div class="badge badge-warning">در انتظار تایید</div>
                                                {elseif $item.status == 2}
                                                    <div class="badge badge-danger">عدم تایید</div>
                                                {else}
                                                    {$item.invoice_number}
                                                {/if}
                                            </td>
                                            <td class="border">{jdate("Y/m/d",strtotime($item.created_at))}</td>
                                            <td class="border">{jdate("H:i",strtotime($item.created_at))}</td>
                                            <td class="border">{(strtotime($item.updated_at) != strtotime($item.created_at))?jdate("Y/m/d",strtotime($item.updated_at)):' - '}</td>
                                            <td class="border">{(strtotime($item.updated_at) != strtotime($item.created_at))?jdate("H:i",strtotime($item.updated_at)):' - '}</td>
                                            <td class="border">{$item.contact.first_name} {$item.contact.last_name}</td>
                                            <td class="border">{$item.company.company_name|default:'-'}</td>
                                            <td class="border">{$item.brand.label}</td>
                                            <td class="border">{$item.state.title}</td>
                                            <td class="border">{$item.city.title}</td>
                                            <td class="border">{$item.expert.full_name}</td>
                                            <td class="border">
                                                {if $item.payment_allocation_count > 0}
                                                    <div class="badge badge-light-success w-100">دارد</div>
                                                {else}
                                                    <div class="badge badge-light-warning w-100">ندارد</div>
                                                {/if}
                                            </td>
                                            <td class="border">
                                                {if $item.contract && !$item.contract.contractStatus}
                                                    <div class="badge badge-light-success w-100">دارد</div>
                                                {elseif $item.contract.contractStatus|default:'' == 'endContract'}
                                                    <div class="badge badge-light-danger w-100">بسته شده</div>
                                                {elseif $item.contract.contractStatus|default:'' == 'cancelContract'}
                                                    <div class="badge badge-light-danger w-100">لغو شده</div>
                                                {else}
                                                    <div class="badge badge-light-warning w-100">ندارد</div>
                                                {/if}
                                            </td>
                                            <td class="border">
                                                -
                                            </td>
                                            <td class="border">
                                                {if $item.status}
                                                    {$buttonHelper->mainButton($item.id,[
                                                    $buttonHelper->customButton('خروجی pdf','bxs-file-pdf',"/ProformaInvoice/ExportInvoice/{$item.id}"),
                                                    $buttonHelper->customButton('فرایند','bx-git-branch',"/ProformaInvoice/process/{$item.id}")
                                                    ])}
                                                {/if}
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