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
                                    {$getData.payment.contact.full_name|default:'-'}
                                </strong>
                            </div>

                            <div class="cc-pv-info-item">
                                <span>تاریخ واریز</span>
                                <strong>
                                    {$getData->payment_date|default:'-'}
                                </strong>
                            </div>

                            <div class="cc-pv-info-item">
                                <span>مبلغ کل واریزی</span>
                                <strong>
                                    {$getData->payment_amount|number_format}
                                    ریال
                                </strong>
                            </div>

                            <div class="cc-pv-info-item">
                                <span>شماره پیگیری</span>
                                <strong>
                                    {$getData->tracking_code|default:'-'}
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
                                    {$getData->allocation_type_name|default:'-'}
                                </strong>
                            </div>

                            <div class="cc-pv-info-item">
                                <span>شماره پیش‌فاکتور</span>
                                <strong>
                                    {$getData->invoice_number|default:'-'}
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

                        {if !empty($paymentAllocation->allocation_document)}

                            <div class="cc-pv-document">

                                <div class="cc-pv-document-icon">
                                    <i class="bx bxs-file-pdf"></i>
                                </div>

                                <div class="cc-pv-document-info">
                                    <strong>سند تخصیص واریزی</strong>
                                    <span>فایل پیوست‌شده به این تخصیص</span>
                                </div>

                                <a
                                        href="{$getData->allocation_document}"
                                        target="_blank"
                                        rel="noopener noreferrer"
                                        class="cc-pv-document-btn"
                                >
                                    <i class="bx bx-show"></i>
                                    مشاهده سند
                                </a>

                            </div>

                        {else}

                            <div class="cc-pv-no-document">
                                <i class="bx bx-file-blank"></i>
                                سندی برای این تخصیص ثبت نشده است.
                            </div>

                        {/if}

                    </div>

                </div>

            </div>
        </div>

    </div>
</div>



{include 'sections/footer.tpl'}