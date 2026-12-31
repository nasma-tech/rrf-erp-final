<div class="erp-invoice-wrapper" dir="rtl">

    <!-- جدول محصولات -->
    <div class="erp-invoice-table-card">
        <div class="erp-invoice-section-header">
            <div class="erp-invoice-header-title">
                <i class="bx bx-package"></i>
                <span>جزئیات محصولات فاکتور</span>
            </div>
            <span class="erp-invoice-header-caption">
                لیست اقلام ثبت‌شده
            </span>
        </div>

        <div class="table-responsive">
            <table class="table erp-invoice-table text-center">
                <thead>
                <tr>
                    <th>#</th>
                    <th>نام محصول</th>
                    <th>کد محصول</th>
                    <th>مقدار</th>
                    <th>واحد</th>
                    <th>قیمت واحد</th>
                    <th>نوع تخفیف</th>
                    <th>مقدار تخفیف</th>
                    <th>مبلغ تخفیف واحد</th>
                    <th>جمع تخفیف</th>
                    <th>جمع بدون تخفیف</th>
                    <th>مبلغ نهایی</th>
                </tr>
                </thead>
                <tbody>
                {foreach $getData.invoiceProduct as $item}
                    {$productChild = $item->productChild}
                    <tr>
                        <td>
                            <span class="erp-invoice-row-number">{$item.id}</span>
                        </td>
                        <td class="erp-product-name">
                            {$saleProcessHelper->productLabelBadge($item.id)}
                        </td>
                        <td>
                            {$saleProcessHelper->productSerialNumberBadge($item.id)}
                        </td>
                        <td>
                            <span class="erp-invoice-quantity">
                                {$numberNormalizer->floatNumberFormat($item.amount)}
                            </span>
                        </td>
                        <td>
                            {$saleProcessHelper->productUnitBadge($item.id)}
                        </td>
                        <td class="erp-number">
                            {$numberNormalizer->floatNumberFormat($item.unit_price_edit)}
                        </td>
                        <td class="erp-number">
                            {if $item.discount_type == 'cash'}
                                <span class="erp-discount-type cash">
                                    نقدی
                                </span>
                            {elseif $item.discount_type == 'percentage'}
                                <span class="erp-discount-type percentage">
                                    درصدی
                                </span>
                            {else}
                                <span class="erp-no-discount">بدون تخفیف</span>
                            {/if}
                        </td>
                        <td>
                            {if $item.discount_type == 'cash'}
                                <span class="erp-discount-type cash">
                                    {$item.discount_unit_amount|number_format|default:0}
                                    ریال
                                </span>
                            {elseif $item.discount_type == 'percentage'}
                                <span class="erp-discount-type percentage">
                                    {$item.discount_unit_amount|default:0}٪
                                </span>
                            {else}
                                <span class="erp-no-discount">بدون تخفیف</span>
                            {/if}
                        </td>
                        <td class="erp-number">
                            {$numberNormalizer->floatNumberFormat($item.discount_unit_amount_cash)}
                        </td>
                        <td>
                            <span class="erp-discount-total">
                                {$numberNormalizer->floatNumberFormat($item.discount_amount)}
                            </span>
                        </td>
                        <td class="erp-number">
                            {$numberNormalizer->floatNumberFormat($item.sum_unit_price)}
                        </td>
                        <td>
                            <span class="erp-final-price">
                                {$numberNormalizer->floatNumberFormat($item.total_product_price)}
                            </span>
                        </td>
                    </tr>
                    {foreachelse}
                    <tr>
                        <td colspan="11">
                            <div class="erp-invoice-empty">
                                <i class="bx bx-package"></i>
                                <span>محصولی برای نمایش وجود ندارد.</span>
                            </div>
                        </td>
                    </tr>
                {/foreach}
                </tbody>
            </table>
        </div>
    </div>

    <!-- خلاصه مالی فاکتور -->
    <div class="erp-invoice-summary-card">

        <div class="erp-invoice-summary-header">
            <div>
                <i class="bx bx-calculator"></i>
                <span>خلاصه محاسبات مالی فاکتور</span>
            </div>
            <span class="erp-invoice-currency">مبالغ به ریال</span>
        </div>

        <div class="erp-invoice-summary-body">

            <div class="erp-invoice-summary-grid">

                <div class="erp-summary-item">
                    <div class="erp-summary-label">
                        <i class="bx bx-receipt"></i>
                        جمع ناخالص
                    </div>
                    <div class="erp-summary-value">
                        {$getData.invoiceDetail.invoice_sum|default:0|number_format}
                        <small>ریال</small>
                    </div>
                </div>

                <div class="erp-summary-item discount">
                    <div class="erp-summary-label">
                        <i class="bx bx-purchase-tag"></i>
                        تخفیف
                    </div>
                    <div class="erp-summary-value">
                        {$getData.invoiceDetail.invoice_sum_discount|default:0|number_format}
                        <small>ریال</small>
                    </div>
                </div>

                <div class="erp-summary-item net">
                    <div class="erp-summary-label">
                        <i class="bx bx-wallet"></i>
                        جمع خالص
                    </div>
                    <div class="erp-summary-value">
                        {$getData.invoiceDetail.invoice_net_sum|default:0|number_format}
                        <small>ریال</small>
                    </div>
                </div>

            </div>

            {assign var="decodeChargesDeductions" value=[]}
            {assign var="decodeChargesDeductionsCalculate" value=[]}

            {if $getData.invoiceDetail}
                {assign var="decodeChargesDeductions" value=$getData.invoiceDetail.charges_deductions|json_decode:true|default:[]}
                {assign var="decodeChargesDeductionsCalculate" value=$getData.invoiceDetail.invoice_sum_tax_details|json_decode:true|default:[]}
            {/if}

            {if is_array($decodeChargesDeductions) && is_array($decodeChargesDeductionsCalculate)}
                {if count($decodeChargesDeductions) > 0}
                    <div class="erp-invoice-extra-title">
                        <i class="bx bx-list-ul"></i>
                        سایر هزینه‌ها و کسورات
                    </div>
                    <div class="erp-invoice-extra-list">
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
                            <div class="erp-invoice-extra-row">
                                <span>
                                    <i class="bx bx-chevron-left"></i>
                                    {$item.title|default:'-'}
                                </span>
                                <strong>
                                    {$calculate|number_format:0:'.':','}
                                    <small>ریال</small>
                                </strong>
                            </div>
                        {/foreach}
                    </div>
                {/if}
            {/if}

            <div class="erp-invoice-grand-total">
                <div class="erp-grand-total-title">
                    <i class="bx bx-check-circle"></i>
                    مبلغ نهایی فاکتور
                </div>
                <div class="erp-grand-total-value">
                    {$getData.invoiceDetail.invoice_sum_total|default:0|number_format}
                    <small>ریال</small>
                </div>
            </div>

        </div>
    </div>

</div>
