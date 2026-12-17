{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}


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
        {$csrf->csrfTokenInput()}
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
                        {$buttonHelper->reloadAndBackButton()}
                    </div>
                </div>
            </div>
            <div class="col-md-12" style="margin-top: 3px">
                {$cartable->getActivityLogView()}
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
                                        {$getData.date_deposit|default:'-'}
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