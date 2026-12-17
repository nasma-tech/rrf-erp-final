{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<style>

    /* ========================================
       Payment Allocation View
    ======================================== */

    .cc-payment-view {
        direction: rtl;
    }

    .cc-payment-view .cc-pv-card {
        background: #fff;
        border: 1px solid #e6eaf0;
        border-radius: 9px;
        overflow: hidden;
        margin-bottom: 25px;
    }

    /* Header */

    .cc-payment-view .cc-pv-header {
        background: #142B49;
        min-height: 76px;
        padding: 15px 22px;
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 15px;
    }

    .cc-payment-view .cc-pv-header-title {
        display: flex;
        align-items: center;
        gap: 13px;
    }

    .cc-payment-view .cc-pv-header-icon {
        width: 43px;
        height: 43px;
        background: rgba(255,255,255,.12);
        color: #fff;
        border-radius: 8px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 23px;
    }

    .cc-payment-view .cc-pv-header-title h4 {
        color: #fff;
        font-size: 16px;
        font-weight: 700;
        margin: 0 0 5px;
    }

    .cc-payment-view .cc-pv-header-title span {
        color: rgba(255,255,255,.7);
        font-size: 11px;
    }

    /* Status */

    .cc-payment-view .cc-pv-status-section {
        padding: 20px 22px;
        background: #f8fafc;
        border-bottom: 1px solid #e9edf2;
        display: flex;
        justify-content: space-between;
        align-items: center;
        gap: 15px;
    }

    .cc-payment-view .cc-pv-status-info {
        display: flex;
        align-items: center;
        gap: 12px;
        flex-wrap: wrap;
    }

    .cc-payment-view .cc-pv-status-caption {
        color: #647286;
        font-size: 12px;
        font-weight: 600;
    }

    .cc-payment-view .cc-pv-status-badge {
        padding: 7px 13px;
        border-radius: 5px;
        display: inline-flex;
        align-items: center;
        gap: 6px;
        font-size: 11px;
        font-weight: 700;
    }

    .cc-payment-view .cc-pv-status-badge.success {
        color: #18845b;
        background: #e9f7f0;
    }

    .cc-payment-view .cc-pv-status-badge.danger {
        color: #c94d4d;
        background: #fff0f0;
    }

    .cc-payment-view .cc-pv-status-badge.warning {
        color: #a97719;
        background: #fff7e5;
    }

    .cc-payment-view .cc-pv-status-badge i {
        font-size: 16px;
    }

    .cc-payment-view .cc-pv-allocation-amount {
        text-align: left;
    }

    .cc-payment-view .cc-pv-allocation-amount span {
        display: block;
        color: #8993a1;
        font-size: 11px;
        margin-bottom: 5px;
    }

    .cc-payment-view .cc-pv-allocation-amount strong {
        font-size: 20px;
        color: #142B49;
        font-weight: 800;
    }

    .cc-payment-view .cc-pv-allocation-amount small {
        font-size: 11px;
        font-weight: 500;
    }

    /* Sections */

    .cc-payment-view .cc-pv-section {
        padding: 22px;
        border-bottom: 1px solid #edf0f4;
    }

    .cc-payment-view .cc-pv-section:last-child {
        border-bottom: 0;
    }

    .cc-payment-view .cc-pv-section-header {
        display: flex;
        align-items: center;
        gap: 12px;
        padding-bottom: 17px;
        margin-bottom: 18px;
        border-bottom: 1px solid #edf0f4;
    }

    .cc-payment-view .cc-pv-section-icon {
        width: 39px;
        height: 39px;
        border-radius: 8px;
        background: #eef3f9;
        color: #142B49;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 21px;
    }

    .cc-payment-view .cc-pv-section-header h5 {
        font-size: 14px;
        font-weight: 700;
        color: #25364b;
        margin: 0 0 5px;
    }

    .cc-payment-view .cc-pv-section-header span {
        font-size: 11px;
        color: #8993a1;
    }

    /* Information Grid */

    .cc-payment-view .cc-pv-info-grid {
        display: grid;
        grid-template-columns: repeat(3, minmax(0, 1fr));
        gap: 12px;
    }

    .cc-payment-view .cc-pv-info-item {
        min-height: 75px;
        padding: 13px 15px;
        background: #fafbfd;
        border: 1px solid #edf0f4;
        border-radius: 6px;
        display: flex;
        flex-direction: column;
        justify-content: center;
        gap: 9px;
    }

    .cc-payment-view .cc-pv-info-item > span {
        color: #8993a1;
        font-size: 11px;
    }

    .cc-payment-view .cc-pv-info-item strong {
        color: #35465b;
        font-size: 13px;
        font-weight: 700;
        overflow-wrap: anywhere;
    }

    .cc-payment-view .cc-pv-info-item .cc-pv-highlight {
        color: #142B49;
        font-size: 15px;
    }

    /* Document */

    .cc-payment-view .cc-pv-document {
        display: flex;
        align-items: center;
        gap: 13px;
        padding: 14px;
        border: 1px solid #e7ebf0;
        background: #fafbfd;
        border-radius: 7px;
    }

    .cc-payment-view .cc-pv-document-icon {
        width: 43px;
        height: 43px;
        border-radius: 7px;
        background: #fff0f0;
        color: #d45a5a;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 23px;
    }

    .cc-payment-view .cc-pv-document-info {
        display: flex;
        flex-direction: column;
        gap: 5px;
        flex: 1;
        min-width: 0;
    }

    .cc-payment-view .cc-pv-document-info strong {
        color: #34465d;
        font-size: 12px;
    }

    .cc-payment-view .cc-pv-document-info span {
        color: #8993a1;
        font-size: 10px;
    }

    .cc-payment-view .cc-pv-document-btn {
        display: inline-flex;
        align-items: center;
        gap: 6px;
        padding: 9px 13px;
        border-radius: 5px;
        background: #142B49;
        color: #fff !important;
        font-size: 11px;
        text-decoration: none !important;
        white-space: nowrap;
        transition: .2s;
    }

    .cc-payment-view .cc-pv-document-btn:hover {
        background: #25496f;
    }

    .cc-payment-view .cc-pv-no-document {
        padding: 18px;
        border: 1px dashed #dce2e9;
        border-radius: 6px;
        text-align: center;
        color: #929ba8;
        font-size: 12px;
    }

    .cc-payment-view .cc-pv-no-document i {
        font-size: 20px;
        vertical-align: middle;
        margin-left: 5px;
    }

    /* Responsive */

    @media (max-width: 991px) {
        .cc-payment-view .cc-pv-info-grid {
            grid-template-columns: repeat(2, minmax(0, 1fr));
        }
    }

    @media (max-width: 767px) {
        .cc-payment-view .cc-pv-header {
            flex-direction: column;
            align-items: flex-start;
        }

        .cc-payment-view .cc-pv-status-section {
            flex-direction: column;
            align-items: flex-start;
        }

        .cc-payment-view .cc-pv-allocation-amount {
            text-align: right;
        }

        .cc-payment-view .cc-pv-section {
            padding: 15px;
        }

        .cc-payment-view .cc-pv-document {
            flex-wrap: wrap;
        }

        .cc-payment-view .cc-pv-document-btn {
            width: 100%;
            justify-content: center;
        }
    }

    @media (max-width: 480px) {
        .cc-payment-view .cc-pv-info-grid {
            grid-template-columns: 1fr;
        }
    }

</style>

<div class="app-content content cc-payment-view">
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="cc-pv-card">
                    <!-- Header -->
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