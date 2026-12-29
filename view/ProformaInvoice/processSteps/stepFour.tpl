<div class="row product-exit-wrapper">
    {foreach $productPart|default:[] as $item}
        <div class="col-md-12">
            <form id="formExitPart_{$item.id}"
                    {if $item.productExitPart.partDebt|default:''}
                        action="/ProductExitParts/settlement"
                    {else}
                        action="/ProductExitParts/add"
                    {/if}
                  method="post">
                <input type="hidden" name="part_id" value="{$item.id}">
                <input type="hidden" name="proforma_invoice_id" value="{$item.proforma_invoice_id}">
                <input type="hidden" name="approvedPaymentPart" id="approvedPaymentPart"
                       value="{$paymentData['approvedPayment']}">
                {if $item.productExitPart.partDebt|default:''}
                    <input type="hidden" name="product_exit_part_id" value="{$item.productExitPart.id}">
                {/if}
                {$csrf->csrfTokenInput()}
                <div class="card shadow border" style="margin-top: 6px">
                    <div class="card-content">
                        <div class="card-body">
                            {if $item.productExitPart.partDebt.debt_amount|default:''}
                                {assign var='calculate' value=$item.productExitPart.total_sum_part - $item.productExitPart->debtCalculate()}
                                {if $calculate > 0}
                                    <div class="part-debt-info">
                                        <i class="bx bx-error-circle"></i>
                                        مانده بدهی:
                                        <code>{$calculate|number_format|default:0}</code>
                                        ریال
                                    </div>
                                {else}
                                    <div class="part-settled-info">
                                        پارت تسویه شده
                                    </div>
                                {/if}
                            {elseif $item.productExitPart|default:''}
                                <div class="part-settled-info">
                                    <i class="bx bx-check-circle"></i>
                                    پارت تسویه شده است
                                </div>
                            {/if}
                            <div class="table-responsive">
                                {assign var="decodeChargesDeductions" value=json_decode($item.proformaInvoice.invoiceDetail.charges_deductions,true)}
                                <table class="table table-striped table-hover text-center">
                                    <thead class="thead-dark">
                                    <tr>
                                        <th class="border" colspan="6">پارت - P {$item.id}</th>
                                    </tr>
                                    <tr>
                                        <th class="border">نام محصول</th>
                                        <th class="border">کد محصول</th>
                                        <th class="border">مقدار اولیه</th>
                                        <th class="border">واحد</th>
                                        <th class="border">
                                            قیمت واحد
                                            <br>
                                            <small class="text-white">پس از کسر تخفیف</small>
                                        </th>
                                        <th class="border" width="200">مقدار خروج</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    {foreach $item.productPartItems as $partItem}
                                        <tr>
                                            <td style="display: none">
                                                <input type="hidden" class="form-control finalUnitPrice" readonly
                                                       data-part="{$item.id}"
                                                       value="{$partItem.invoiceProduct.total_unit_price|default:0}"
                                                       name="exitData[{$partItem.id}][total_unit_price]">
                                                <input type="hidden" class="form-control allocationAmount" readonly
                                                       data-part="{$item.id}"
                                                       value="{$partItem.amount}">
                                                {foreach $decodeChargesDeductions as $chargesDeductions}
                                                    <input type="hidden" class="form-control chargesDeductionInputs"
                                                           data-coefficient="{$chargesDeductions['coefficient']}"
                                                           data-merge="{$chargesDeductions['netSumMerge']}"
                                                           data-deduction="{$chargesDeductions['charges_deduction_id']}"
                                                           data-identifier="{$chargesDeductions['identifier']}"
                                                           readonly>
                                                {/foreach}
                                            </td>
                                            <td class="border">
                                                {$saleProcessHelper->productLabelBadge($partItem.invoiceProduct.id)}
                                            </td>
                                            <td class="border">
                                                {$saleProcessHelper->productSerialNumberBadge($partItem.invoiceProduct.id)}
                                            </td>
                                            <td class="border">{$numberNormalizer->floatNumberFormat($partItem.amount)}</td>
                                            <td class="border">{$saleProcessHelper->productUnitBadge($partItem.invoiceProduct.id)}</td>
                                            <td class="border">
                                                {$numberNormalizer->floatNumberFormat($partItem.invoiceProduct.total_unit_price|default:0)}
                                            </td>
                                            <td class="border">
                                                <input class="form-control" readonly type="hidden"
                                                       value="{$partItem.id}"
                                                       name="exitData[{$partItem.id}][part_item_id]">
                                                <input class="form-control outBandAmount outBandAmount_{$item.id}"
                                                       required
                                                       data-part="{$item.id}"
                                                        {($partItem.productExitPartItem.exit_amount|default:'')?'readonly':''}
                                                       value="{$partItem.productExitPartItem.exit_amount|default:''}"
                                                       name="exitData[{$partItem.id}][exit_amount]"
                                                >
                                            </td>
                                        </tr>
                                    {/foreach}
                                    </tbody>
                                    <tfoot class="thead-dark">
                                    <tr>
                                        <th class="border" colspan="2">جمع</th>
                                        <th class="border" colspan="3"
                                            id="sumPart_{$item.id}">0
                                        </th>
                                        <th class="border">ریال</th>
                                    </tr>
                                    {foreach $decodeChargesDeductions as $chargesDeductions}
                                        <tr>
                                            <th colspan="2"
                                                class="border">{$chargesDeductions['title']} {($chargesDeductions['coefficient']-1) * 100}
                                                %
                                            </th>
                                            <th colspan="3" class="border"
                                                id="sumResult_{$chargesDeductions['identifier']}_{$item.id}">0
                                            </th>
                                            <th class="border">ریال</th>
                                        </tr>
                                    {/foreach}
                                    <tr>
                                        <th class="border" colspan="2">جمع پارت</th>
                                        <th class="border" colspan="3"
                                            id="exitSumPart_{$item.id}">0
                                        </th>
                                        <th class="border">ریال</th>
                                    </tr>
                                    </tfoot>
                                </table>
                            </div>
                        </div>
                    </div>
                    <div class="card-footer d-flex justify-content-between border-top">
                        <small class="text-danger" style="font-size: 10px">توجه : در محاسبات بالا اعداد رند شده اند
                        </small>
                        {if !$item.productExitPart}
                            <button class="btn btn-sm btn-light-primary exitPartSubmit" data-part="{$item.id}">ثبت
                                خروج
                            </button>
                        {else}
                            <div class="exit-registered">
                                <i class="bx bx-check-circle"></i>
                                در مورخ
                                <code>{$item.productExitPart.actionCreatedDate}</code>
                                توسط
                                <code>{$item.productExitPart.expert.full_name}</code>
                                ثبت شده است.
                            </div>
                        {/if}
                        {if $item.productExitPart.partDebt|default:''}
                            <button class="btn btn-sm btn-light-secondary settlementPartButton" data-part="{$item.id}">
                                تسویه پارت
                            </button>
                        {/if}
                    </div>
                </div>
            </form>
        </div>
        {foreachelse}
        <div class="col-md-12">
            <div class="erp-exit-address-empty">
                <i class="bx bx-package"></i>
                <strong>اطلاعاتی برای نمایش وجود ندارد</strong>
                <span>تخصیص محصول انجام نشده است.</span>
            </div>
        </div>
    {/foreach}
</div>