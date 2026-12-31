{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}


<div class="app-content content cc-payment-view">
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="cc-pv-header">
                    <div class="cc-pv-header-title">
                            <span class="cc-pv-header-icon">
                                <i class="bx bx-receipt"></i>
                            </span>
                        <div>
                            <h4>مشاهده تخصیص واریزی</h4>
                            <span>جزئیات تخصیص مبلغ به پیش‌فاکتور</span>
                        </div>
                    </div>
                    <div class="cc-pv-header-actions">
                        {$buttonHelper->reloadAndBackButton()}
                    </div>
                </div>
            </div>
            <div class="col-md-12" style="margin-top: 3px">
                {$csrf->csrfTokenInput()}
                {$cartable->getActivityLogView()}
            </div>
            <div class="col-md-12" style="margin-top: 3px">
                <div class="cc-pv-card">
                    <!-- Header -->

                    <!-- Status -->
                    <div class="cc-pv-status-section">

                        <div class="cc-pv-status-info">
                            <span class="cc-pv-status-caption">وضعیت تخصیص</span>

                            {if $getData->status == 1}
                                <span class="cc-pv-status-badge success">
                                    <i class="bx bx-check-circle"></i>
                                    تأیید شده
                                </span>
                            {elseif $getData->status == 2}
                                <span class="cc-pv-status-badge danger">
                                    <i class="bx bx-x-circle"></i>
                                    عدم تأیید
                                </span>
                            {else}
                                <span class="cc-pv-status-badge warning">
                                    <i class="bx bx-time-five"></i>
                                    در انتظار تأیید
                                </span>
                            {/if}
                        </div>

                        <div class="cc-pv-allocation-amount">
                            <span>مبلغ تخصیص‌یافته</span>
                            <strong>
                                {$getData->payment_amount|number_format}
                                <small>ریال</small>
                            </strong>
                        </div>

                    </div>

                    <!-- Payment Information -->
                    <div class="cc-pv-section">

                        <div class="cc-pv-section-header">
                            <div class="cc-pv-section-icon">
                                <i class="bx bx-wallet"></i>
                            </div>

                            <div>
                                <h5>اطلاعات واریزی</h5>
                                <span>مشخصات واریزی که مبلغ از آن تخصیص داده شده است</span>
                            </div>
                        </div>

                        <div class="cc-pv-info-grid">

                            <div class="cc-pv-info-item">
                                <span>واریزکننده</span>
                                <strong>
                                    {$getData.payment.contact.contactFullName|default:'-'}
                                </strong>
                            </div>

                            <div class="cc-pv-info-item">
                                <span>تاریخ واریز</span>
                                <strong>
                                    {jdate("Y/m/d",$getData.payment.date_deposit)|default:'-'}
                                </strong>
                            </div>

                            <div class="cc-pv-info-item">
                                <span>مبلغ کل واریزی</span>
                                <strong>
                                    {$getData.payment.amount_paid|number_format}
                                    ریال
                                </strong>
                            </div>

                            <div class="cc-pv-info-item">
                                <span>شماره پیگیری</span>
                                <strong>
                                    {$getData.payment.reference_no|default:'-'}
                                </strong>
                            </div>

                            <div class="cc-pv-info-item cc-pv-bank-item">
                                <span>عنوان بانک مقصد</span>

                                <div class="cc-pv-bank-info">
                                    <div class="cc-pv-bank-logo">
                                        {if $getData.payment.bankAccountData.bankData.bank_list_logo}
                                            <img
                                                    src="/Storage/bankLogo/{$getData.payment.bankAccountData.bankData.bank_list_logo}"
                                                    alt="{$getData.payment.bankAccountData.bankData.bank_list_name|default:'بانک'}">
                                        {else}
                                            <i class="bx bx-buildings"></i>
                                        {/if}
                                    </div>

                                    <strong>
                                        {$getData.payment.bankAccountData.bankData.bank_account_number|default:'-'}
                                    </strong>
                                </div>
                            </div>
                            <div class="cc-pv-info-item">
                                <span>شماره حساب</span>
                                <strong>
                                    {$getData.payment.bankAccountData.bank_account_number|default:'-'}
                                </strong>
                            </div>

                        </div>

                    </div>

                    <!-- Allocation Information -->
                    <div class="cc-pv-section">

                        <div class="cc-pv-section-header">
                            <div class="cc-pv-section-icon">
                                <i class="bx bx-transfer-alt"></i>
                            </div>

                            <div>
                                <h5>اطلاعات تخصیص</h5>
                                <span>مشخصات تخصیص واریزی به پیش‌فاکتور</span>
                            </div>
                        </div>

                        <div class="cc-pv-info-grid">

                            <div class="cc-pv-info-item">
                                <span>نوع تخصیص</span>
                                <strong>
                                    {$getData.allocationType.allocation_title|default:'-'}
                                </strong>
                            </div>

                            <div class="cc-pv-info-item">
                                <span>شماره پیش‌فاکتور</span>
                                <strong>
                                    {$getData.proformaInvoice.invoice_number|default:'-'}
                                </strong>
                            </div>

                            <div class="cc-pv-info-item">
                                <span>مبلغ تخصیص</span>
                                <strong class="cc-pv-highlight">
                                    {$getData->payment_amount|number_format}
                                    ریال
                                </strong>
                            </div>

                        </div>

                    </div>

                    <!-- Document -->
                    <div class="cc-pv-section">

                        <div class="cc-pv-section-header">
                            <div class="cc-pv-section-icon">
                                <i class="bx bx-file"></i>
                            </div>

                            <div>
                                <h5>سند تخصیص</h5>
                                <span>مدرک مربوط به تخصیص واریزی</span>
                            </div>
                        </div>
                        <div class="cc-pv-export-card">

                            <div class="cc-pv-export-icon">
                                <i class="bx bx-download"></i>
                            </div>

                            <div class="cc-pv-export-info">
                                <strong>خروجی پیش‌فاکتور</strong>
                                <span>
            نسخه خروجی پیش‌فاکتور تخصیص‌یافته را مشاهده یا دریافت کنید.
        </span>
                            </div>

                            <a href="/ProformaInvoice/ExportInvoice/{$getData.invoice_id}"
                               class="cc-pv-export-btn">

                                <i class="bx bx-download"></i>
                                <span>مشاهده خروجی پیش‌فاکتور</span>
                                <i class="bx bx-left-arrow-alt cc-pv-export-arrow"></i>

                            </a>

                        </div>
                    </div>

                </div>

            </div>
        </div>

    </div>
</div>


{include 'sections/footer.tpl'}