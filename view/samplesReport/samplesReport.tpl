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
                            {$buttonHelper->reloadButton()}
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-12">
                <form action="/samplesReport/getReport" method="POST">
                    <div class="card shadow" style="margin-top: 3px">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-2 mt-2">
                                        <label>سال</label>
                                        <select class="form-control select2" id="year" name="year">
                                            {foreach $years|default:[] as $item}
                                                <option value="{$item.year_value}" {($yearSelect|default:'' == $item.year_value)?'selected':''}>{$item.year_value}</option>
                                            {/foreach}
                                        </select>
                                    </div>
                                    <div class="col-md-2 mt-2">
                                        <label>از ماه</label>
                                        <select class="form-control select2" id="firstMonth" name="firstMonth">
                                            {foreach $allMonth|default:[] as $key=>$month}
                                                <option value="{$key}" {($firstMonthSelect|default:'' == $key)?'selected':''}>{$month}</option>
                                            {/foreach}
                                        </select>
                                    </div>
                                    <div class="col-md-2 mt-2">
                                        <label>تا ماه</label>
                                        <select class="form-control select2" id="secondMonth" name="secondMonth">
                                            {foreach $allMonth|default:[] as $key=>$month}
                                                {if $key >= $secondMonthSelect}
                                                    <option value="{$key}" {($secondMonthSelect|default:'' == $key)?'selected':''}>{$month}</option>
                                                {/if}
                                            {/foreach}
                                        </select>
                                    </div>
                                    <div class="col-md-2 mt-2">
                                        <label>مخاطب</label>
                                        <select class="form-control select2" id="contact" name="contact">
                                            <option value="all" selected>همه</option>
                                            {foreach $contacts|default:[] as $item}
                                                <option value="{$item.id}" {($contactSelect|default:'' == $item.id)?'selected':''}>{$item.contactFullName}</option>
                                            {/foreach}
                                        </select>
                                    </div>
                                    <div class="col-md-2 mt-2">
                                        <label>تیم فروش</label>
                                        <select class="form-control select2" id="saleTeam" name="saleTeam">
                                            <option value="all" selected>همه</option>
                                            {foreach $salesTeam|default:[] as $item}
                                                <option value="{$item.id}" {($saleTeamSelect|default:'' == $item.id)?'selected':''}>{$item.team_title}</option>
                                            {/foreach}
                                        </select>
                                    </div>
                                    <div class="col-md-2 mt-2">
                                        <label>برند</label>
                                        <select class="form-control select2" id="brand" name="brand">
                                            <option value="all" selected>همه</option>
                                            {foreach $brands|default:[] as $item}
                                                <option value="{$item.id}" {($brandSelect|default:'' == $item.id)?'selected':''}>{$item.label}</option>
                                            {/foreach}
                                        </select>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="card-footer border-top d-flex justify-content-end">
                            <a href="/TotalSalesReport/main" class="btn btn-sm btn-secondary"
                               style="margin-left: 3px">
                                <i class="bx bx-redo"></i>
                                گزارش مجدد
                            </a>
                            <button class="btn btn-sm btn-primary">
                                <i class="bx bx-search-alt"></i>
                                جستجو
                            </button>
                        </div>
                    </div>
                </form>
            </div>
            <div class="col-md-12">
                {foreach $reportData|default:[] as $item}
                    <div class="card shadow invoice-detail-card" style="margin-top: 3px">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="table-responsive">
                                    <table class="table table-hover table-striped text-center">
                                        <thead class="thead-dark">
                                        <tr>
                                            <th class="border">شماره پیشفاکتور : <code>{$item['invoiceNumber']}</code>
                                            </th>
                                            <th class="border">مشتری : <code>{$item['customer']}</code></th>
                                            <th class="border" colspan="2">شرکت : <code>{$item['company']}</code></th>
                                        </tr>
                                        <tr>
                                            <th class="border">کارشناس : <code>{$item['expert']}</code></th>
                                            <th class="border">تیم : <code>{$item['salesTeam']}</code></th>
                                            <th class="border">برند : <code>{$item['brand']}</code></th>
                                            <th class="border">صدور : <code>{$item['createdAt']}</code></th>
                                        </tr>
                                        <tr>
                                            <th class="border" colspan="2">محصول</th>
                                            <th class="border" colspan="2">مقدار</th>
                                        </tr>
                                        </thead>
                                        <tbody>
                                            {foreach $item['products'] as $product}
                                                <tr>
                                                    <td class="border" colspan="2">
                                                        {$product['title']}
                                                    </td>
                                                    <td class="border" colspan="2">
                                                        {number_format($product['amount'])} {$product['unit']}
                                                    </td>
                                                </tr>
                                            {/foreach}
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                    {foreachelse}
                <div class="card shadow invoice-detail-card" style="margin-top: 3px">
                    <div class="card-content">
                        <div class="card-body text-center">
                            داده ای یافت نشد!
                        </div>
                    </div>
                </div>
                {/foreach}
            </div>
        </div>
    </div>
</div>


{include 'sections/footer.tpl'}