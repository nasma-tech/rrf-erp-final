<div class="row">
    <div class="col-md-12">
        <div class="table table-responsive">
            <table class="table table-striped table-hover text-center">
                <thead class="thead-dark">
                <tr>
                    <th class="border">#</th>
                    <th class="border">نام محصول</th>
                    <th class="border">کد محصول</th>
                    <th class="border">مقدار</th>
                    <th class="border">واحد</th>
                    <th class="border">قیمت واحد</th>
                    <th class="border">درصد تخفیف | ریال تخفیف</th>
                    <th class="border">تخفیف</th>
                    <th class="border">جمع تخفیف</th>
                    <th class="border">جمع بدون تخفیف</th>
                    <th class="border">مبلغ نهایی</th>
                </tr>
                </thead>
                <tbody>
                {foreach $getData.invoiceProduct as $item}
                    {$productChild = $item->productChild}
                    <tr>
                        <td class="border">{$item.id}</td>
                        <td class="border">{$saleProcessHelper->productLabelBadge($item.id)}</td>
                        <td class="border">{$saleProcessHelper->productSerialNumberBadge($item.id)}</td>
                        <td class="border">{$numberNormalizer->floatNumberFormat($item.amount)}</td>
                        <td class="border">{$saleProcessHelper->productUnitBadge($item.id)}</td>
                        <td class="border">{$numberNormalizer->floatNumberFormat($item.unit_price_edit)}</td>
                        <td class="border">
                            {if $item.discount_type == 'cash'}
                                {$item.discount_unit_amount|default:0|number_format}
                            {elseif $item.discount_type == 'percentage'}
                                {$item.percentage}
                            {else}
                                -
                            {/if}
                        </td>
                        <td class="border">{$numberNormalizer->floatNumberFormat($item.discount_unit_amount_cash)}</td>
                        <td class="border">{$numberNormalizer->floatNumberFormat($item.discount_amount)}</td>
                        <td class="border">{$numberNormalizer->floatNumberFormat($item.sum_unit_price)}</td>
                        <td class="border">{$numberNormalizer->floatNumberFormat($item.total_product_price)}</td>
                    </tr>
                    {foreachelse}
                    <tr>
                        <td class="border" colspan="10">محصولی یافت نشد !!!</td>
                    </tr>
                {/foreach}
                </tbody>
            </table>
        </div>
    </div>
    <div class="col-md-12">
        <div class="card bg-rgba-light border rounded">
            <div class="card-content">
                <div class="card-body">
                    <div class="invoice-subtotal">
                        <div class="invoice-calc d-flex justify-content-between mt-2">
                            <span class="invoice-title">جمع ناخالص</span>
                            <span class="invoice-value">{$getData.invoiceDetail.invoice_sum|default:0|number_format} <span>ریال</span></span>
                        </div>
                        <div class="invoice-calc d-flex justify-content-between mt-2">
                            <span class="invoice-title">تخفیف</span>
                            <span class="invoice-value">{$getData.invoiceDetail.invoice_sum_discount|default:0|number_format} <span>ریال</span></span>
                        </div>
                        <div class="invoice-calc d-flex justify-content-between mt-2">
                            <span class="invoice-title">جمع خالص</span>
                            <span class="invoice-value">{$getData.invoiceDetail.invoice_net_sum|default:0|number_format} <span>ریال</span></span>
                        </div>
                        {assign var="decodeChargesDeductions" value=[]}
                        {assign var="decodeChargesDeductionsCalculate" value=[]}
                        {if $getData.invoiceDetail}
                            {assign var="decodeChargesDeductions" value=$getData.invoiceDetail.charges_deductions|json_decode:true|default:[]}
                            {assign var="decodeChargesDeductionsCalculate" value=$getData.invoiceDetail.invoice_sum_tax_details|json_decode:true|default:[]}
                        {/if}
                        {if is_array($decodeChargesDeductions) && is_array($decodeChargesDeductionsCalculate)}
                            {foreach $decodeChargesDeductions as $item}
                                {assign var="calculate" value=0}
                                {if isset($item.charges_deduction_id)}
                                    {foreach $decodeChargesDeductionsCalculate as $calculateItem}
                                        {if isset($calculateItem.charges_deduction_id) && $calculateItem.charges_deduction_id == $item.charges_deduction_id}
                                            {assign var="calculate" value=$calculateItem.calculate|default:0}
                                            {break}
                                        {/if}
                                    {/foreach}
                                {/if}
                                <div class="invoice-calc d-flex justify-content-between mt-2">
                                    <span class="invoice-title">
                                        {$item.title|default:'-'}
                                    </span>

                                    <span class="invoice-value">
                                        {$calculate|number_format:0:'.':','}
                                        <span>ریال</span>
                                    </span>
                                </div>
                            {/foreach}

                        {/if}
                        <hr>
                        <div class="invoice-calc d-flex justify-content-between mt-2">
                            <span class="invoice-title">جمع کل</span>
                            <span class="invoice-value">{$getData.invoiceDetail.invoice_sum_total|default:0|number_format} <span>ریال</span></span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>