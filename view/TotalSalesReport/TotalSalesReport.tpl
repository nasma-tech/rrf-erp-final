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
                        <h4 class="card-title">گزارش کل فروش</h4>
                        <div class="heading-elements">
                            {$buttonHelper->refreshBtn()}
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-12">
                <form action="/TotalSalesReport/getReport" method="POST">
                    <div class="container">
                        <div class="card shadow" style="margin-top: 3px">
                            <div class="card-content">
                                <div class="card-body">
                                    <div class="row">
                                        <div class="col-md-3">
                                            <label>سال</label>
                                            <select class="form-control select2" id="year" name="year">
                                                {foreach $year as $item}
                                                    <option value="{$item.year_value}" {($yearSelect|default:'' == $item.year_value)?'selected':''}>{$item.year_value}</option>
                                                {/foreach}
                                            </select>
                                        </div>
                                        <div class="col-md-3">
                                            <label>از ماه</label>
                                            <select class="form-control select2" id="firstMonth"
                                                    name="firstMonth">
                                                {foreach $allMonth|default:[] as $key=>$month}
                                                    <option value="{$key}" {($firstMonth|default:'' == $key)?'selected':''}>{$month}</option>
                                                {/foreach}
                                            </select>
                                        </div>
                                        <div class="col-md-3">
                                            <label>تا ماه</label>
                                            <select class="form-control select2" id="secondMonth"
                                                    name="secondMonth">
                                                {foreach $allMonth|default:[] as $key=>$month}
                                                    {if $key >= $secondMonth}
                                                        <option value="{$key}" {($secondMonth|default:'' == $key)?'selected':''}>{$month}</option>
                                                    {/if}
                                                {/foreach}
                                            </select>
                                        </div>
                                        <div class="col-md-3">
                                            <label>تیم</label>
                                            <select class="form-control select2" id="saleTeam" name="saleTeam">
                                                <option selected value="allTeam">همه</option>
                                                {foreach $saleTeam as $item}
                                                    <option value="{$item.id}" {($saleTeamSelect|default:'' == $item.id)?'selected':''}>{$item.team_title}</option>
                                                {/foreach}
                                            </select>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="card-footer d-flex justify-content-end border-top">
                                <button class="btn btn-sm btn-primary">گزارش گیری</button>
                            </div>
                        </div>
                    </div>
                </form>
            </div>
            <div class="col-md-12">
                <div class="container">
                    <div class="card shadow contract-report-card sales-expert-report" style="margin-top: 3px">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="table-responsive">
                                    <table class="table table-striped table-hover text-center">
                                        <thead class="thead-dark">
                                        <tr>
                                            <th class="border">#</th>
                                            <th class="border">کارشناس</th>
                                            <th class="border">تعداد قرارداد</th>
                                            <th class="border">ریال قرارداد (ریال)</th>
                                            <th class="border">تسویه شده (ریال)</th>
                                            <th class="border">بدهی (ریال)</th>
                                        </tr>
                                        </thead>
                                        <tbody>
                                        {assign var = 'sumAllContract' value=0}
                                        {assign var = 'sumAllPaid' value=0}
                                        {assign var = 'sumAllContractDebt' value=0}
                                        {foreach $reportData|default:[] as $item}
                                            {assign var='contractSum' value=$item.data|@array_column:'contractPrice'|@array_sum}
                                            {assign var='paidSum' value=$item.data|@array_column:'paid'|@array_sum}
                                            {assign var='debtSum' value=$contractSum - $paidSum}
                                            {assign var='sumAllContract' value=$sumAllContract + $contractSum}
                                            {assign var='sumAllPaid' value=$sumAllPaid + $paidSum}
                                            {assign var='sumAllContractDebt' value=$sumAllContractDebt + $debtSum}
                                            <tr>
                                                <td class="border">
                                                    <img class="round"
                                                         id="userImageRound"
                                                         src="{$userHelper->getUserImage($item['userId'])}"
                                                         alt="avatar"
                                                         height="30"
                                                         width="30">
                                                </td>
                                                <td class="border">
                                                    {$item['expertName']}
                                                </td>
                                                <td class="border cursor-pointer showDataContract"
                                                    data-row='{json_encode($item.data)}'>
                                                    <a class="text-danger">
                                                        {count($item.data)}
                                                    </a>
                                                </td>
                                                <td class="border">{number_format($item.data|@array_column:'contractPrice'|@array_sum)}</td>
                                                <td class="border">{number_format($item.data|default:[]|@array_column:'paid'|@array_sum)}</td>
                                                <td class="border">{number_format($item.data|@array_column:'contractPrice'|@array_sum - $item.data|default:[]|@array_column:'paid'|@array_sum)}</td>
                                            </tr>
                                            {foreachelse}
                                            <tr>
                                                <td class="border" colspan="9">موردی جهت نمایش یافت نشد !</td>
                                            </tr>
                                        {/foreach}
                                        </tbody>
                                        <tfoot class="thead-dark">
                                            <tr>
                                                <th class="border" colspan="3">جمع کل</th>
                                                <th class="border">{number_format($sumAllContract)}</th>
                                                <th class="border">{number_format($sumAllPaid)}</th>
                                                <th class="border">{number_format($sumAllContractDebt)}</th>
                                            </tr>
                                        </tfoot>
                                    </table>
                                </div>
                            </div>
                        </div>
                        <div class="card-footer border-top">
                            <small class="text-danger font-size-small">
                                <i class="bx bx-sort-alt-2"></i>
                                گزارش نمونه ها در این گزارش اعمال نشده است
                            </small>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>


{include 'sections/footer.tpl'}
