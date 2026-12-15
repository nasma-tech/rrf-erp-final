
<div class="card shadow stepsCard cc-invoice-step-four"
     style="margin-top: 3px"
     data-step="4"
     id="step_4">

    <div class="card-content">
        <div class="card-body">

            <!-- Preview Header -->
            <div class="cc-invoice-section-heading">
                <div class="cc-invoice-section-icon">
                    <i class="bx bx-file-find"></i>
                </div>
                <div>
                    <div class="cc-invoice-section-title">پیش‌نمایش نهایی پیش‌فاکتور</div>
                    <div class="cc-invoice-section-subtitle">
                        اطلاعات و جزئیات پیش‌فاکتور را قبل از ثبت نهایی بررسی کنید.
                    </div>
                </div>
            </div>

            <div class="cc-invoice-preview-content">

                <!-- Basic Information -->
                <div class="cc-invoice-preview-section">
                    <div class="cc-invoice-preview-section-title">
                        <i class="bx bx-info-circle"></i>
                        <span>اطلاعات اولیه</span>
                    </div>

                    <div class="table-responsive">
                        <table class="table cc-invoice-preview-table">
                            <tbody>
                            <tr>
                                <td>تیم فروش</td>
                                <td id="teamSummary"></td>
                            </tr>
                            <tr>
                                <td>مشتری</td>
                                <td id="customerSummary"></td>
                            </tr>
                            <tr>
                                <td>شرکت مشتری</td>
                                <td id="customerCompanySummary"></td>
                            </tr>
                            <tr>
                                <td>مدت اعتبار</td>
                                <td id="validitySummary"></td>
                            </tr>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- Brand -->
                <div class="cc-invoice-preview-section">
                    <div class="cc-invoice-preview-section-title">
                        <i class="bx bx-purchase-tag"></i>
                        <span>برند انتخاب‌شده</span>
                    </div>

                    <div class="cc-invoice-preview-brand" id="brandSummary"></div>
                </div>

                <!-- Products -->
                <div class="cc-invoice-preview-section">
                    <div class="cc-invoice-preview-section-title">
                        <i class="bx bx-package"></i>
                        <span>لیست محصولات</span>
                    </div>

                    <div class="table-responsive cc-invoice-products-table-wrapper">
                        <table class="table cc-invoice-products-table">
                            <thead>
                            <tr>
                                <th>ردیف</th>
                                <th>محصول</th>
                                <th>مقدار</th>
                                <th>واحد</th>
                                <th>قیمت واحد (ریال)</th>
                                <th>مجموع</th>
                                <th>تخفیف</th>
                                <th>مجموع نهایی</th>
                            </tr>
                            </thead>

                            <tbody id="productsSummary"></tbody>

                            <tfoot id="productsFooter"></tfoot>
                        </table>
                    </div>
                </div>

                <!-- Additional Information -->
                <div class="cc-invoice-preview-section">
                    <div class="cc-invoice-preview-section-title">
                        <i class="bx bx-detail"></i>
                        <span>اطلاعات تکمیلی</span>
                    </div>

                    <div class="table-responsive">
                        <table class="table cc-invoice-preview-table">
                            <tbody>
                            <tr>
                                <td>معرف</td>
                                <td id="marketerSummary"></td>
                            </tr>
                            <tr>
                                <td>کشور</td>
                                <td id="countrySummary"></td>
                            </tr>
                            <tr>
                                <td>استان</td>
                                <td id="stateSummary"></td>
                            </tr>
                            <tr>
                                <td>شهر</td>
                                <td id="citySummary"></td>
                            </tr>
                            <tr>
                                <td>مدت تحویل</td>
                                <td id="deliverySummary"></td>
                            </tr>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- Payment Terms -->
                <div class="cc-invoice-preview-section">
                    <div class="cc-invoice-preview-section-title">
                        <i class="bx bx-wallet"></i>
                        <span>شرایط پرداخت</span>
                    </div>

                    <textarea
                            class="form-control cc-invoice-preview-textarea"
                            readonly
                            id="paymentTermsSummary"
                            placeholder="شرایط پرداختی ثبت نشده است."></textarea>
                </div>

                <!-- Bottom Invoice Text -->
                <div class="cc-invoice-preview-section">
                    <div class="cc-invoice-preview-section-title">
                        <i class="bx bx-message-square-detail"></i>
                        <span>توضیحات تکمیلی</span>
                    </div>

                    <textarea
                            class="form-control cc-invoice-preview-textarea cc-invoice-preview-textarea-large"
                            readonly
                            id="bottomInvoiceTextSummary"
                            placeholder="توضیحات تکمیلی ثبت نشده است."></textarea>
                </div>

            </div>
        </div>
    </div>
</div>
