<div class="row">
    <div class="col-md-4">
        <div class="card cc-contract-stat cc-contract-total">
            <div class="card-content">
                <div class="card-body">
                    <div class="cc-contract-stat-top">
                        <div class="cc-contract-stat-icon">
                            <i class="bx bx-file"></i>
                        </div>
                        <span class="cc-contract-stat-label">
                                مبلغ کل قرارداد
                            </span>
                    </div>
                    <div class="cc-contract-stat-value">
                        {$getData.invoiceDetail.invoice_sum_total|default:0|number_format}
                        <small>ریال</small>
                    </div>
                    <div class="cc-contract-stat-footer">
                        <span>ارزش نهایی قرارداد</span>
                        <i class="bx bx-trending-up"></i>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="card cc-contract-stat cc-contract-paid">
            <div class="card-content">
                <div class="card-body">
                    <div class="cc-contract-stat-top">
                        <div class="cc-contract-stat-icon">
                            <i class="bx bx-wallet"></i>
                        </div>
                        <span class="cc-contract-stat-label">
                                مجموع واریزی
                            </span>
                    </div>
                    <div class="cc-contract-stat-value">
                        {$numberNormalizer->floatNumberFormat($getData.paymentAllocation->sum('payment_amount'))}
                        <small>ریال</small>
                    </div>

                    <div class="cc-contract-stat-footer">
                        <span>مبلغ دریافت‌شده</span>
                        <i class="bx bx-check-circle"></i>
                    </div>

                </div>
            </div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="card cc-contract-stat cc-contract-approved">
            <div class="card-content">
                <div class="card-body">
                    <div class="cc-contract-stat-top">
                        <div class="cc-contract-stat-icon">
                            <i class="bx bx-wallet"></i>
                        </div>
                        <span class="cc-contract-stat-label">
                                مجموع واریزی تایید شده
                            </span>
                    </div>
                    <div class="cc-contract-stat-value">
                        {$numberNormalizer->floatNumberFormat($getData.paymentAllocation->where('status',1)->sum('payment_amount'))}
                        <small>ریال</small>
                    </div>
                    <div class="cc-contract-stat-footer">
                        <span>مبلغ دریافت‌شده</span>
                        <i class="bx bx-check-circle"></i>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="col-md-12">
        <div class="card cc-convert-card">
            <div class="card-content">
                {if $getData.contract}
                    <div class="card-body">
                        <div class="cc-convert-info">
                            <div class="cc-convert-icon">
                                <i class="bx bx-file-blank"></i>
                            </div>
                            <div class="cc-convert-text">
                                <h6>به قرارداد تبدیل شده است</h6>
                                <p>در تاریخ <code>{jdate("Y/m/d | H:i",$getData.contract.convert_to_contract)}</code> توسط <code>{$getData.contract.expert.full_name}</code> به قرارداد تبدیل شده است</p>
                            </div>
                        </div>
                    </div>
                {else}
                    <div class="card-body">
                        <div class="cc-convert-info">
                            <div class="cc-convert-icon">
                                <i class="bx bx-file-blank"></i>
                            </div>
                            <div class="cc-convert-text">
                                <h6>آماده استعلام و تبدیل پیشفاکتور به قرارداد هستید؟</h6>
                                <p>برای نهایی‌سازی پیش‌فاکتور و تبدیل آن به قرارداد، از دکمه مقابل استفاده کنید.</p>
                            </div>
                        </div>
                        <button type="button" class="btn cc-convert-btn" id="convertToContractButton">
                            <i class="bx bx-transfer-alt"></i>
                            تبدیل به قرارداد
                        </button>
                    </div>
                {/if}

            </div>
        </div>
    </div>
</div>