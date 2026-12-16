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
                <form action="/MarketersCommissionReport/getReport" method="POST">
                    <div class="card shadow" style="margin-top: 3px">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-3">
                                        <label>بازاریاب</label>
                                        <select class="form-control select2" id="marketer" name="marketer">
                                            <option selected value="all">همه</option>
                                            {foreach $marketers as $item}
                                                <option value="{$item.id}" {($marketerSelect|default:'' == $item.id)?'selected':''}>{$item.marketer_full_name}</option>
                                            {/foreach}
                                        </select>
                                    </div>
                                    <div class="col-md-2">
                                        <label>سال</label>
                                        <select class="form-control select2" id="year" name="year">
                                            {foreach $year as $item}
                                                <option value="{$item.year_value}" {($yearSelect|default:'' == $item.year_value)?'selected':''}>{$item.year_value}</option>
                                            {/foreach}
                                        </select>
                                    </div>
                                    <div class="col-md-2">
                                        <label>از ماه</label>
                                        <select class="form-control select2" id="firstMonth"
                                                name="firstMonth">
                                            {foreach $allMonth|default:[] as $key=>$month}
                                                <option value="{$key}" {($firstMonthSelect|default:'' == $key)?'selected':''}>{$month}</option>
                                            {/foreach}
                                        </select>
                                    </div>
                                    <div class="col-md-2">
                                        <label>تا ماه</label>
                                        <select class="form-control select2" id="secondMonth"
                                                name="secondMonth">
                                            {foreach $allMonth|default:[] as $key=>$month}
                                                {if $key >= $secondMonthSelect}
                                                    <option value="{$key}" {($secondMonthSelect|default:'' == $key)?'selected':''}>{$month}</option>
                                                {/if}
                                            {/foreach}
                                        </select>
                                    </div>
                                    <div class="col-md-3">
                                        <label>بر اساس</label>
                                        <select class="form-control select2" id="dataBy" name="dataBy">
                                            {foreach $sortBy as $key=>$item}
                                                <option value="{$key}" {($dataBySelect|default:'' == $key)?'selected':''}>{$item}</option>
                                            {/foreach}
                                        </select>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="card-footer d-flex justify-content-end border-top">
                            <a href="/MarketersCommissionReport/main" class="btn btn-sm btn-secondary"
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
            {if $reportData|default:''}
                <div class="col-md-12">
                    <div class="card shadow-sm erp-report-card">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="erp-report-header">
                                    <div class="erp-report-title">
                                        <i class="bx bx-bar-chart-alt-2"></i>
                                        <span>گزارش عملکرد فروش</span>
                                    </div>
                                    <span class="erp-report-count">
                                        {$reportData|@count} رکورد
                                    </span>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-hover text-center erp-report-table">
                                        <thead>
                                        <tr>
                                            <th>بازاریاب</th>
                                            <th>شماره {$sortBy[$dataBySelect]}</th>
                                            <th>مشتری</th>
                                            <th>تاریخ صدور {$sortBy[$dataBySelect]}</th>
                                            <th>مجموع (ریال)</th>
                                            <th>مجموع تخفیف (ریال)</th>
                                        </tr>
                                        </thead>
                                        <tbody>
                                        {assign var="finalSum" value=0}
                                        {assign var="sumDiscount" value=0}
                                        {foreach $reportData|default:[] as $item}
                                            {assign var="finalSum" value=$finalSum + $item['price']}
                                            {assign var="sumDiscount" value=$sumDiscount + $item['discount']}
                                            <tr>
                                                <td>
                                                    <span class="erp-marketer-name">
                                                        {if $item['marketer']|default:''}
                                                            <i class="bx bx-user-circle"></i>
                                                            {$item['marketer']}
                                                        {else}
                                                            -
                                                        {/if}
                                                    </span>
                                                </td>
                                                <td>
                                                    <span class="erp-document-number">
                                                        {$item['documentNumber']}
                                                    </span>
                                                </td>
                                                <td>{$item['customer']}</td>
                                                <td>
                                                    <span class="erp-date">
                                                        <i class="bx bx-calendar"></i>
                                                        {$item['createdAt']}
                                                    </span>
                                                </td>
                                                <td class="erp-price">
                                                    {number_format($item['price'])}
                                                </td>
                                                <td class="erp-discount">
                                                    {number_format($item['discount'])}
                                                </td>
                                            </tr>
                                            {foreachelse}
                                            <tr>
                                                <td colspan="6">
                                                    <div class="erp-empty-state">
                                                        <i class="bx bx-folder-open"></i>
                                                        <span>اطلاعاتی برای نمایش یافت نشد</span>
                                                    </div>
                                                </td>
                                            </tr>
                                        {/foreach}
                                        </tbody>
                                        <tfoot>
                                        <tr>
                                            <th colspan="4">
                                                <i class="bx bx-calculator"></i>
                                                مجموع کل
                                            </th>
                                            <th>{number_format($finalSum)}</th>
                                            <th>{number_format($sumDiscount)}</th>
                                        </tr>
                                        </tfoot>
                                    </table>
                                </div>
                            </div>
                            <div class="card-footer border-top">
                                <small>گزارش بر اساس تاریخ مرتب شده است</small>
                            </div>
                        </div>
                    </div>
                </div>
            {/if}
        </div>
    </div>
</div>


{include 'sections/footer.tpl'}