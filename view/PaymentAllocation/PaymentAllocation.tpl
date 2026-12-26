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
                                <table class="table table-hover table-striped tableDataShow text-center" id="table"
                                       style="background-color: #fff;border-radius: 5px;">
                                    <thead class="thead-dark">
                                    <tr>
                                        <th class="border">#</th>
                                        <th class="border">شماره پیشفاکتور</th>
                                        <th class="border">خریدار</th>
                                        <th class="border">مقدار تخصیص</th>
                                        <th class="border">تاریخ تخصیص</th>
                                        <th class="border">کارشناس</th>
                                        <th class="border">وضعیت</th>
                                        <th class="border">عملیات</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                        {foreach $list as $key=>$item}
                                            <tr>
                                                <td class="border">{$key+1}</td>
                                                <td class="border">{$item.proformaInvoice.invoice_number|default:'-'}</td>
                                                <td class="border">{$item.proformaInvoice.contact.contactFullName|default:'-'}</td>
                                                <td class="border">{$numberNormalizer->floatNumberFormat($item.payment_amount)|default:''}</td>
                                                <td class="border">{$item.allocationDate|default:''}</td>
                                                <td class="border">{$item.userAllocation.full_name|default:''}</td>
                                                <td class="border">
                                                    {if $item.status == 0}
                                                        <div class="badge badge-light-warning w-100">در انتظار تایید</div>
                                                        {else}
                                                        <div class="badge badge-light-success w-100">تایید شده</div>
                                                    {/if}
                                                </td>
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