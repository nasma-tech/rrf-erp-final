{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}
<style>

    /* =========================================
       Payment Detail Page
    ========================================= */

    .payment-detail-page {
        direction: rtl;
        color: #34445a;
    }

    .payment-page-heading {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 15px;
        margin-bottom: 20px;
        padding: 17px 20px;
        border-radius: 11px;
        background: linear-gradient(110deg, #142B49, #294a6c);
        box-shadow: 0 5px 16px rgba(20,43,73,.12);
    }

    .payment-page-title {
        display: flex;
        align-items: center;
        gap: 13px;
    }

    .payment-page-title > i {
        width: 43px;
        height: 43px;
        display: flex;
        align-items: center;
        justify-content: center;
        border-radius: 10px;
        background: rgba(255,255,255,.13);
        color: #fff;
        font-size: 24px;
    }

    .payment-page-title h4 {
        margin: 0 0 5px;
        color: #fff;
        font-size: 15px;
        font-weight: 700;
    }

    .payment-page-title p {
        margin: 0;
        color: rgba(255,255,255,.68);
        font-size: 10px;
    }

    .payment-back-btn {
        padding: 8px 12px;
        border: 1px solid rgba(255,255,255,.25);
        border-radius: 7px;
        color: #fff;
        font-size: 10px;
    }

    .payment-back-btn:hover {
        background: rgba(255,255,255,.12);
        color: #fff;
    }

    .payment-detail-card {
        margin-bottom: 17px;
        border: 1px solid #e8edf3;
        border-radius: 10px;
        overflow: hidden;
        background: #fff;
        box-shadow: 0 3px 12px rgba(20,43,73,.045);
    }

    .payment-detail-card-header {
        min-height: 53px;
        padding: 12px 16px;
        display: flex;
        align-items: center;
        justify-content: space-between;
        background: #f9fbfd;
        border-bottom: 1px solid #e9eef4;
        position: relative;
    }

    .payment-detail-card-header:before {
        content: "";
        position: absolute;
        right: 0;
        top: 0;
        bottom: 0;
        width: 3px;
        background: #d94b55;
    }

    .payment-detail-section-title {
        display: flex;
        align-items: center;
        gap: 9px;
        color: #142B49;
        font-size: 12px;
        font-weight: 700;
    }

    .payment-detail-section-title > i {
        font-size: 19px;
        color: #315779;
    }

    .payment-detail-step,
    .payment-allocation-count {
        padding: 5px 9px;
        border-radius: 6px;
        background: #edf2f8;
        color: #294766;
        font-size: 10px;
        font-weight: 700;
    }

    .payment-detail-card .card-body {
        padding: 17px;
    }

    /* Payment information */

    .payment-info-item {
        height: calc(100% - 13px);
        min-height: 69px;
        margin-bottom: 13px;
        padding: 12px;
        border: 1px solid #edf0f4;
        border-radius: 8px;
        background: #fbfcfe;
        display: flex;
        flex-direction: column;
        justify-content: center;
        gap: 7px;
    }

    .payment-info-item > span,
    .payment-description-box > span {
        color: #8290a1;
        font-size: 10px;
    }

    .payment-info-item > strong {
        color: #273c55;
        font-size: 12px;
        font-weight: 700;
        overflow-wrap: anywhere;
    }

    .payment-info-item .payment-main-amount {
        color: #1d7b60;
        font-size: 17px;
    }

    .payment-main-amount small {
        font-size: 10px;
    }

    .payment-description-box {
        padding: 13px;
        border-radius: 8px;
        background: #f6f8fb;
    }

    .payment-description-box p {
        margin: 8px 0 0;
        color: #45566b;
        font-size: 11px;
        line-height: 1.9;
        white-space: pre-line;
    }

    /* Allocation table */

    .payment-allocation-hint {
        display: flex;
        align-items: center;
        gap: 8px;
        margin-bottom: 15px;
        padding: 10px 12px;
        border-radius: 7px;
        background: #f1f5fa;
        color: #5e7188;
        font-size: 10px;
    }

    .payment-allocation-hint i {
        color: #42688e;
        font-size: 17px;
    }

    .payment-allocation-table {
        margin-bottom: 0;
        white-space: nowrap;
        font-size: 10px;
    }

    .payment-allocation-table thead th {
        padding: 12px 9px;
        border: 0;
        background: #142B49;
        color: #fff;
        font-size: 10px;
        font-weight: 600;
        vertical-align: middle;
    }

    .payment-allocation-table thead th:first-child {
        border-radius: 0 7px 0 0;
    }

    .payment-allocation-table thead th:last-child {
        border-radius: 7px 0 0 0;
    }

    .payment-allocation-table tbody td {
        padding: 12px 9px;
        border-top: 1px solid #edf0f4;
        color: #536276;
        vertical-align: middle;
    }

    .payment-allocation-table tbody tr {
        transition: background .2s ease;
    }

    .payment-allocation-table tbody tr:hover {
        background: #f7f9fc;
    }

    .payment-invoice-number {
        color: #24496e;
        font-size: 11px;
    }

    .payment-allocation-amount {
        color: #263f5c;
    }

    .payment-allocation-table td small {
        color: #8a97a6;
        font-size: 9px;
    }

    /* Status badges */

    .payment-status {
        display: inline-flex;
        align-items: center;
        gap: 5px;
        padding: 6px 8px;
        border-radius: 6px;
        font-size: 9px;
        font-weight: 700;
    }

    .payment-status i {
        font-size: 14px;
    }

    .payment-status.approved {
        background: #e8f6ef;
        color: #25835d;
    }

    .payment-status.pending {
        background: #fff5df;
        color: #b47b16;
    }

    .payment-status.rejected {
        background: #fff0f0;
        color: #cf4c55;
    }

    /* Row actions */

    .payment-row-actions {
        display: flex;
        align-items: center;
        gap: 5px;
    }

    .payment-action-btn {
        width: 28px;
        height: 28px;
        border: 0;
        border-radius: 6px;
        display: inline-flex;
        align-items: center;
        justify-content: center;
        cursor: pointer;
        transition: all .2s ease;
    }

    .payment-action-btn i {
        font-size: 17px;
    }

    .payment-action-btn.approve {
        background: #e8f6ef;
        color: #25835d;
    }

    .payment-action-btn.approve:hover {
        background: #25835d;
        color: #fff;
    }

    .payment-action-btn.reject {
        background: #fff0f0;
        color: #cf4c55;
    }

    .payment-action-btn.reject:hover {
        background: #cf4c55;
        color: #fff;
    }

    /* Empty state */

    .payment-empty-state {
        min-height: 150px;
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        gap: 8px;
        color: #8996a5;
    }

    .payment-empty-state > i {
        font-size: 35px;
        color: #bdc9d6;
    }

    .payment-empty-state strong {
        color: #52657b;
        font-size: 12px;
    }

    .payment-empty-state span {
        font-size: 10px;
    }

    /* Summary sidebar */

    .payment-summary-card {
        margin-bottom: 17px;
        border: 1px solid #e5ebf2;
        border-radius: 11px;
        background: #fff;
        overflow: hidden;
        box-shadow: 0 4px 15px rgba(20,43,73,.06);
    }

    .payment-summary-card .card-body {
        padding: 18px;
    }

    .payment-summary-heading {
        display: flex;
        align-items: center;
        gap: 9px;
        margin-bottom: 17px;
        color: #142B49;
        font-size: 12px;
        font-weight: 700;
    }

    .payment-summary-heading i {
        font-size: 19px;
    }

    .payment-summary-total {
        padding: 17px 14px;
        border-radius: 9px;
        background: linear-gradient(125deg, #142B49, #294d73);
        text-align: center;
        color: #fff;
    }

    .payment-summary-total span {
        display: block;
        margin-bottom: 9px;
        color: rgba(255,255,255,.7);
        font-size: 10px;
    }

    .payment-summary-total strong {
        display: block;
        font-size: 22px;
        font-weight: 700;
        overflow-wrap: anywhere;
    }

    .payment-summary-total small {
        display: block;
        margin-top: 5px;
        color: rgba(255,255,255,.7);
        font-size: 10px;
    }

    .payment-summary-row {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 8px;
        padding: 13px 0;
        border-bottom: 1px solid #edf0f4;
    }

    .payment-summary-row span {
        display: flex;
        align-items: center;
        gap: 6px;
        color: #788697;
        font-size: 10px;
    }

    .payment-summary-row span i {
        font-size: 15px;
    }

    .payment-summary-row strong {
        color: #344960;
        font-size: 10px;
        text-align: left;
    }

    .payment-summary-row.success span i,
    .payment-summary-row.success strong {
        color: #25835d;
    }

    .payment-summary-row.warning span i,
    .payment-summary-row.warning strong {
        color: #b47b16;
    }

    .payment-summary-row.danger span i,
    .payment-summary-row.danger strong {
        color: #cf4c55;
    }

    .payment-summary-divider {
        margin: 14px 0;
        border-top: 1px dashed #dce3eb;
    }

    .payment-summary-remaining {
        display: flex;
        flex-direction: column;
        gap: 8px;
    }

    .payment-summary-remaining span {
        color: #6f7f91;
        font-size: 10px;
    }

    .payment-summary-remaining strong {
        color: #142B49;
        font-size: 17px;
    }

    .payment-summary-progress {
        height: 7px;
        margin-top: 14px;
        border-radius: 10px;
        background: #edf1f5;
        overflow: hidden;
    }

    .payment-summary-progress-bar {
        height: 100%;
        border-radius: 10px;
        background: linear-gradient(90deg, #315c83, #4a8c9a);
        transition: width .3s ease;
    }

    .payment-summary-progress-label {
        display: block;
        margin-top: 7px;
        color: #9aa5b2;
        font-size: 9px;
    }

    /* Status statistics */

    .payment-status-stat {
        display: flex;
        align-items: center;
        gap: 12px;
        padding: 11px 0;
        border-bottom: 1px solid #edf0f4;
    }

    .payment-status-stat:last-child {
        border-bottom: 0;
    }

    .payment-stat-icon {
        width: 36px;
        height: 36px;
        border-radius: 9px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 19px;
    }

    .payment-stat-icon.approved {
        color: #25835d;
        background: #e8f6ef;
    }

    .payment-stat-icon.pending {
        color: #b47b16;
        background: #fff5df;
    }

    .payment-stat-icon.rejected {
        color: #cf4c55;
        background: #fff0f0;
    }

    .payment-status-stat > div:last-child {
        display: flex;
        flex-direction: column;
        gap: 4px;
    }

    .payment-status-stat strong {
        color: #263f5c;
        font-size: 14px;
    }

    .payment-status-stat span {
        color: #8793a2;
        font-size: 10px;
    }

    /* Financial controls */

    .payment-control-item {
        display: flex;
        align-items: flex-start;
        gap: 10px;
        padding: 11px 0;
        border-bottom: 1px solid #edf0f4;
    }

    .payment-control-item:last-child {
        border-bottom: 0;
    }

    .payment-control-item > i {
        margin-top: 2px;
        color: #315779;
        font-size: 19px;
    }

    .payment-control-item div {
        display: flex;
        flex-direction: column;
        gap: 5px;
    }

    .payment-control-item strong {
        color: #40546b;
        font-size: 10px;
    }

    .payment-control-item small {
        color: #929eac;
        font-size: 9px;
        line-height: 1.8;
    }

    /* Documents placeholder */

    .payment-documents-placeholder {
        min-height: 90px;
        display: flex;
        align-items: center;
        justify-content: center;
        gap: 9px;
        color: #8996a5;
        font-size: 11px;
    }

    .payment-documents-placeholder i {
        font-size: 23px;
        color: #8096ad;
    }

    /* Responsive */

    @media (max-width: 991px) {
        .payment-page-heading {
            align-items: flex-start;
            flex-direction: column;
        }

        .payment-page-actions {
            width: 100%;
        }

        .payment-back-btn {
            display: block;
            text-align: center;
        }
    }

    @media (max-width: 575px) {
        .payment-page-heading {
            padding: 14px;
        }

        .payment-page-title h4 {
            font-size: 13px;
        }

        .payment-detail-card .card-body {
            padding: 12px;
        }

        .payment-summary-card .card-body {
            padding: 14px;
        }
    }

</style>

<div class="app-content content">
    <div class="content-wrapper">

        {$flashMessageHelper->formCallBack()}

        {* محاسبه خلاصه تخصیص‌ها *}
        {assign var="allocationCount" value=0}
        {assign var="totalAllocated" value=0}
        {assign var="approvedAmount" value=0}
        {assign var="pendingAmount" value=0}
        {assign var="rejectedAmount" value=0}
        {assign var="approvedCount" value=0}
        {assign var="pendingCount" value=0}
        {assign var="rejectedCount" value=0}

        {foreach $getData.paymentAllocation|default:[] as $allocation}
            {assign var="allocationCount" value=$allocationCount+1}
            {assign var="totalAllocated" value=$totalAllocated+$allocation.payment_amount}

            {if $allocation.status == 1}
                {assign var="approvedAmount" value=$approvedAmount+$allocation.payment_amount}
                {assign var="approvedCount" value=$approvedCount+1}
            {elseif $allocation.status == 0}
                {assign var="pendingAmount" value=$pendingAmount+$allocation.payment_amount}
                {assign var="pendingCount" value=$pendingCount+1}
            {elseif $allocation.status == 2}
                {assign var="rejectedAmount" value=$rejectedAmount+$allocation.payment_amount}
                {assign var="rejectedCount" value=$rejectedCount+1}
            {/if}
        {/foreach}

        {assign var="remainingAmount" value=$getData.amount_paid-$totalAllocated}

        <div class="row">

            <div class="col-md-12">
                <div class="card shadow">
                    <div class="card-header">
                        <h4 class="card-title" style="float: right">{$singleName}</h4>
                        {$buttonHelper->refreshAndBackButton()}
                    </div>
                </div>
            </div>

            <div class="col-lg-8">

                <div class="card shadow-sm payment-detail-card" style="margin-top: 3px">
                    <div class="card-header payment-detail-card-header">
                        <div class="payment-detail-section-title">
                            <i class="bx bx-receipt"></i>
                            <span>اطلاعات اصلی واریزی</span>
                        </div>
                        <span class="payment-detail-step">01</span>
                    </div>

                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-6">
                                <div class="payment-info-item">
                                    <span>مبلغ واریزی</span>
                                    <strong class="payment-main-amount">
                                        {$getData.amount_paid|default:0|number_format}
                                        <small>ریال</small>
                                    </strong>
                                </div>
                            </div>

                            <div class="col-md-6">
                                <div class="payment-info-item">
                                    <span>شماره پیگیری</span>
                                    <strong dir="ltr">
                                        {$getData.reference_no|default:'-'}
                                    </strong>
                                </div>
                            </div>

                            <div class="col-md-6">
                                <div class="payment-info-item">
                                    <span>تاریخ واریز</span>
                                    <strong>
                                        {$getData.paymentdateDeposit|default:'-'}
                                    </strong>
                                </div>
                            </div>

                            <div class="col-md-6">
                                <div class="payment-info-item">
                                    <span>شماره حساب</span>
                                    <strong>
                                        {$getData.bankAccountData.bank_account_number|default:'-'}
                                    </strong>
                                </div>
                            </div>

                            <div class="col-md-6">
                                <div class="payment-info-item">
                                    <span>بانک</span>
                                    <strong>
                                        {$getData.bankAccountData.bankData.bank_list_name|default:'-'}
                                    </strong>
                                </div>
                            </div>

                            <div class="col-md-6">
                                <div class="payment-info-item">
                                    <span>تعداد پیش‌فاکتورهای مرتبط</span>
                                    <strong>{$allocationCount}</strong>
                                </div>
                            </div>

                            <div class="col-12">
                                <div class="payment-description-box">
                                    <span>توضیحات واریزی</span>
                                    <p>{$getData.payment_description|default:'توضیحاتی ثبت نشده است.'}</p>
                                </div>
                            </div>

                        </div>
                    </div>
                </div>

                <div class="card shadow-sm payment-detail-card">
                    <div class="card-header payment-detail-card-header">
                        <div class="payment-detail-section-title">
                            <i class="bx bx-git-branch"></i>
                            <span>پیش‌فاکتورهای تخصیص‌یافته به واریزی</span>
                        </div>

                        <span class="payment-allocation-count">
                            {$allocationCount} پیش‌فاکتور
                        </span>
                    </div>

                    <div class="card-body">

                        <div class="payment-allocation-hint">
                            <i class="bx bx-info-circle"></i>
                            تخصیص‌های این واریزی را بررسی و وضعیت هر مورد را به‌صورت مستقل تعیین کنید.
                        </div>

                        <div class="table-responsive">
                            <table class="table payment-allocation-table text-center">
                                <thead>
                                <tr>
                                    <th>شماره پیش‌فاکتور</th>
                                    <th>نام مشتری</th>
                                    <th>مبلغ پیش‌فاکتور</th>
                                    <th>مبلغ تخصیص</th>
                                    <th>تاریخ تخصیص</th>
                                    <th>وضعیت</th>
                                    <th>عملیات</th>
                                </tr>
                                </thead>

                                <tbody>
                                {foreach $getData.paymentAllocation|default:[] as $item}
                                    <tr>
                                        <td>
                                            <strong class="payment-invoice-number">
                                                {$item.proformaInvoice.invoice_number|default:'-'}
                                            </strong>
                                        </td>

                                        <td>
                                            {$item.proformaInvoice.contact.contactFullName|default:'-'}
                                        </td>

                                        <td>
                                            {$item.proformaInvoice.invoiceDetail.invoice_sum_total|default:0|number_format}
                                        </td>

                                        <td>
                                            <strong class="payment-allocation-amount">
                                                {$item.payment_amount|default:0|number_format}
                                            </strong>
                                            <small>ریال</small>
                                        </td>

                                        <td>{$item.allocationDate|default:'-'}</td>

                                        <td>
                                            {if $item.status == 0}
                                                <span class="payment-status pending">
                                                    <i class="bx bx-time-five"></i>
                                                    در انتظار تأیید
                                                </span>
                                            {elseif $item.status == 1}
                                                <span class="payment-status approved">
                                                    <i class="bx bx-check-circle"></i>
                                                    تأیید شده
                                                </span>
                                            {elseif $item.status == 2}
                                                <span class="payment-status rejected">
                                                    <i class="bx bx-x-circle"></i>
                                                    تأیید نشده
                                                </span>
                                            {/if}
                                        </td>

                                        <td>
                                            <div class="payment-row-actions">
                                                {if $item.status == 0}
                                                    <button type="button"
                                                            class="payment-action-btn approve"
                                                            data-allocation-id="{$item.id}"
                                                            data-status="1"
                                                            title="تأیید تخصیص">
                                                        <i class="bx bx-check"></i>
                                                    </button>

                                                    <button type="button"
                                                            class="payment-action-btn reject"
                                                            data-allocation-id="{$item.id}"
                                                            data-status="2"
                                                            title="عدم تأیید تخصیص">
                                                        <i class="bx bx-x"></i>
                                                    </button>
                                                {else}
                                                    <span class="payment-action-completed">
                                                        <i class="bx bx-lock-alt"></i>
                                                        بررسی شده
                                                    </span>
                                                {/if}
                                            </div>
                                        </td>
                                    </tr>
                                    {foreachelse}
                                    <tr>
                                        <td colspan="7">
                                            <div class="payment-empty-state">
                                                <i class="bx bx-folder-open"></i>
                                                <strong>تخصیصی ثبت نشده است</strong>
                                                <span>هنوز هیچ پیش‌فاکتوری به این واریزی مرتبط نشده است.</span>
                                            </div>
                                        </td>
                                    </tr>
                                {/foreach}
                                </tbody>
                            </table>
                        </div>

                    </div>
                </div>

                {* Documents *}
                <div class="card shadow-sm payment-detail-card">
                    <div class="card-header payment-detail-card-header">
                        <div class="payment-detail-section-title">
                            <i class="bx bx-paperclip"></i>
                            <span>مستندات واریزی</span>
                        </div>
                    </div>

                    <div class="card-body">
                        <div class="payment-documents-placeholder">
                            <i class="bx bx-file"></i>
                            <span>مستندات واریزی در این قسمت نمایش داده می‌شوند.</span>
                        </div>
                    </div>
                </div>

            </div>

            {* Sidebar *}
            <div class="col-lg-4 pl-md-0">

                {* Summary *}
                <div class="card shadow-sm payment-summary-card" style="margin-top: 3px">
                    <div class="card-body">

                        <div class="payment-summary-heading">
                            <i class="bx bx-pie-chart-alt-2"></i>
                            <span>خلاصه وضعیت واریزی</span>
                        </div>

                        <div class="payment-summary-total">
                            <span>مبلغ کل واریزی</span>
                            <strong>{$getData.amount_paid|default:0|number_format}</strong>
                            <small>ریال</small>
                        </div>

                        <div class="payment-summary-row">
                            <span>
                                <i class="bx bx-git-branch"></i>
                                مبلغ تخصیص‌یافته
                            </span>
                            <strong>{$totalAllocated|number_format} ریال</strong>
                        </div>

                        <div class="payment-summary-row success">
                            <span>
                                <i class="bx bx-check-circle"></i>
                                مبلغ تأییدشده
                            </span>
                            <strong>{$approvedAmount|number_format} ریال</strong>
                        </div>

                        <div class="payment-summary-row warning">
                            <span>
                                <i class="bx bx-time-five"></i>
                                در انتظار تأیید
                            </span>
                            <strong>{$pendingAmount|number_format} ریال</strong>
                        </div>

                        <div class="payment-summary-row danger">
                            <span>
                                <i class="bx bx-x-circle"></i>
                                مبلغ ردشده
                            </span>
                            <strong>{$rejectedAmount|number_format} ریال</strong>
                        </div>

                        <div class="payment-summary-divider"></div>

                        <div class="payment-summary-remaining">
                            <span>مانده تخصیص‌نیافته</span>
                            <strong>{$remainingAmount|number_format} ریال</strong>
                        </div>

                        <div class="payment-summary-progress">
                            <div class="payment-summary-progress-bar"
                                 style="width: {if $getData.amount_paid > 0}{min(100, ($totalAllocated / $getData.amount_paid) * 100)}{else}0{/if}%">
                            </div>
                        </div>

                        <small class="payment-summary-progress-label">
                            درصد تخصیص از کل واریزی
                        </small>

                    </div>
                </div>


                {* Allocation Status *}
                <div class="card shadow-sm payment-detail-card">
                    <div class="card-header payment-detail-card-header">
                        <div class="payment-detail-section-title">
                            <i class="bx bx-bar-chart-alt-2"></i>
                            <span>وضعیت بررسی تخصیص‌ها</span>
                        </div>
                    </div>

                    <div class="card-body">

                        <div class="payment-status-stat">
                            <div class="payment-stat-icon approved">
                                <i class="bx bx-check"></i>
                            </div>
                            <div>
                                <strong>{$approvedCount}</strong>
                                <span>تخصیص تأییدشده</span>
                            </div>
                        </div>

                        <div class="payment-status-stat">
                            <div class="payment-stat-icon pending">
                                <i class="bx bx-time-five"></i>
                            </div>
                            <div>
                                <strong>{$pendingCount}</strong>
                                <span>در انتظار بررسی</span>
                            </div>
                        </div>

                        <div class="payment-status-stat">
                            <div class="payment-stat-icon rejected">
                                <i class="bx bx-x"></i>
                            </div>
                            <div>
                                <strong>{$rejectedCount}</strong>
                                <span>تأییدنشده</span>
                            </div>
                        </div>

                    </div>
                </div>

                {* Financial Controls *}
                <div class="card shadow-sm payment-detail-card">
                    <div class="card-header payment-detail-card-header">
                        <div class="payment-detail-section-title">
                            <i class="bx bx-shield-quarter"></i>
                            <span>کنترل‌های مالی</span>
                        </div>
                    </div>

                    <div class="card-body">

                        <div class="payment-control-item">
                            <i class="bx bx-check-shield"></i>
                            <div>
                                <strong>کنترل مبلغ تخصیص</strong>
                                <small>مجموع تخصیص‌ها نباید از مبلغ واریزی بیشتر باشد.</small>
                            </div>
                        </div>

                        <div class="payment-control-item">
                            <i class="bx bx-receipt"></i>
                            <div>
                                <strong>بررسی مستندات</strong>
                                <small>اطلاعات فیش واریزی را با مبلغ ثبت‌شده تطبیق دهید.</small>
                            </div>
                        </div>

                        <div class="payment-control-item">
                            <i class="bx bx-history"></i>
                            <div>
                                <strong>سوابق تأیید</strong>
                                <small>تغییر وضعیت تخصیص‌ها باید در سوابق مالی ثبت شود.</small>
                            </div>
                        </div>

                    </div>
                </div>

            </div>

        </div>
    </div>
</div>

{include 'sections/footer.tpl'}