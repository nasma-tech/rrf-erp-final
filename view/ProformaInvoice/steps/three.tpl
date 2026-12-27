
<div class="card shadow stepsCard cc-invoice-step-three" style="margin-top: 3px" data-step="3" id="step_3">
    <div class="card-content">
        <div class="card-body">

            <div class="cc-invoice-section-heading">
                <div class="cc-invoice-section-icon">
                    <i class="bx bx-file"></i>
                </div>
                <div>
                    <div class="cc-invoice-section-title">شرایط و توضیحات پیش‌فاکتور</div>
                    <div class="cc-invoice-section-subtitle">
                        شرایط پرداخت و توضیحات تکمیلی مربوط به پیش‌فاکتور را وارد کنید.
                    </div>
                </div>
            </div>

            <div class="cc-invoice-text-fields">

                <!-- Payment Terms -->
                <div class="cc-invoice-text-field">
                    <div class="cc-invoice-text-label">
                        <div class="cc-invoice-text-label-icon">
                            <i class="bx bx-wallet"></i>
                        </div>
                        <div>
                            <label for="payment_terms">شرایط پرداخت</label>
                            <span>نحوه و ضوابط پرداخت مبلغ قرارداد</span>
                        </div>
                    </div>

                    <textarea
                            class="form-control cc-invoice-textarea"
                            id="payment_terms"
                            name="payment_terms"
                            placeholder="شرایط پرداخت را وارد کنید...">{$invoiceDetail.payment_terms|default:$invoiceSetting->payment_terms|default:''}</textarea>
                </div>

                <!-- Bottom Invoice Text -->
                <div class="cc-invoice-text-field">
                    <div class="cc-invoice-text-label">
                        <div class="cc-invoice-text-label-icon">
                            <i class="bx bx-message-square-dots"></i>
                        </div>
                        <div>
                            <label for="bottom_invoice_text">توضیحات تکمیلی</label>
                            <span>متن و توضیحاتی که در انتهای پیش‌فاکتور نمایش داده می‌شود</span>
                        </div>
                    </div>

                    <textarea
                            class="form-control cc-invoice-textarea cc-invoice-textarea-large"
                            id="bottom_invoice_text"
                            name="bottom_invoice_text"
                            placeholder="توضیحات تکمیلی پیش‌فاکتور را وارد کنید...">{$invoiceDetail.bottom_invoice_text|default:$invoiceSetting->bottom_invoice_text|default:''}</textarea>
                </div>

            </div>

        </div>
    </div>
</div>
