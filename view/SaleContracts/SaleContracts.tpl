{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<div class="app-content content">
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="card">
                    <div class="card-header">
                        <h4 class="card-title" style="float: right"> لیست {$pluralName}</h4>
                        <div class="heading-elements">
                            {$buttonHelper->reloadButton()}
                        </div>
                    </div>
                    <hr>
                    <div class="card-content">
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table table-hover table-striped text-center tableDataShow">
                                    <thead class="thead-dark">
                                    <tr>
                                        <th class="border">#</th>
                                        <th class="border">شماره قرارداد</th>
                                        <th class="border">صدور پیشفاکتور</th>
                                        <th class="border">تاریخ قرارداد</th>
                                        <th class="border">مشتری</th>
                                        <th class="border">شرکت</th>
                                        <th class="border">برند</th>
                                        <th class="border">استان</th>
                                        <th class="border">شهر</th>
                                        <th class="border">کارشناس</th>
                                        <th class="border">تبدیل به قرارداد توسط</th>
                                        <th class="border">الحاقیه</th>
                                        <th class="border">وضعیت</th>
                                        <th class="border">عملیات</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    {foreach $list as $item}
                                        <tr class="{($item.contract.contractStatus)?'bg-rgba-danger':''}">
                                            <td class="border">{counter}</td>
                                            <td class="border">
                                                <a target="_blank"
                                                   href="/ProformaInvoice/process/{$item.id}">
                                                    {$item.invoice_number}
                                                </a>
                                            </td>
                                            <td class="border">{$item.createInvoiceDate}</td>
                                            <td class="border">{$item.contract.actionCreatedDate}</td>
                                            <td class="border">{$item.contact.contactFullName}</td>
                                            <td class="border">{$item.company.company_name|default:' - '}</td>
                                            <td class="border">{$item.brand.label|default:' - '}</td>
                                            <td class="border">{$item.state.title|default:' - '}</td>
                                            <td class="border">{$item.city.title|default:' - '}</td>
                                            <td class="border">{$item.expert.full_name|default:' - '}</td>
                                            <td class="border">{$item.contract.expert.full_name|default:' - '}</td>
                                            <td class="border">
                                                {if $item.addendum_count > 0}
                                                    <div class="badge badge-light-success w-100">دارد</div>
                                                {else}
                                                    <div class="badge badge-light-warning w-100">ندارد</div>
                                                {/if}
                                            </td>
                                            <td class="border">
                                                {if $item.contract.contractStatus.status|default:'' == 'endContract'}
                                                    <div class="badge badge-danger w-100">قرارداد بسته شده</div>
                                                {elseif $item.contract.contractStatus.status|default:'' == 'cancelContract'}
                                                    <div class="badge badge-danger w-100">قرارداد لغو شده</div>
                                                {else}
                                                    <div class="badge badge-light-success w-100">فعال</div>
                                                {/if}
                                            </td>
                                            <td class="border">
                                                {assign var="customButtons" value=[]}
                                                {if !$item.contract.contractStatus}
                                                    {append var="customButtons" value=$buttonHelper->customButton(
                                                    'الحاقیه',
                                                    'bxs-file-plus',
                                                    "/ProformaInvoice/editIndex/{$item.id}"
                                                    )}
                                                {/if}
                                                {append var="customButtons" value=$buttonHelper->customButton(
                                                'اطلاعات قرارداد',
                                                'bxs-file-plus',
                                                "/SaleContracts/saleContractDetail/{$item.contract.id}"
                                                )}

                                                {append var="customButtons" value=$buttonHelper->customButton(
                                                'فرایند',
                                                'bxs-file-plus',
                                                "/ProformaInvoice/process/{$item.id}"
                                                )}
                                                {$buttonHelper->customMainButton($item.id, $customButtons)}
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