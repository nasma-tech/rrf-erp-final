<style>

    /* ============================================
       PRODUCT EXIT DASHBOARD
    ============================================ */

    .proforma-history-dashboard .exit-dashboard-card {
        margin-top: 5px;
    }

    .proforma-history-dashboard .exit-dashboard-card .card-body {
        padding: 20px;
    }

    /* List */
    .proforma-history-dashboard .exit-parts-list {
        display: flex;
        flex-direction: column;
        gap: 12px;
    }

    /* Part Item */
    .proforma-history-dashboard .exit-part-item {
        position: relative;
        padding: 15px;
        background: #fff;
        border: 1px solid #e9edf4;
        border-radius: 11px;
        transition: all .25s ease;
    }

    .proforma-history-dashboard .exit-part-item:hover {
        border-color: #cbd7e6;
        background: #fcfdff;
        box-shadow: 0 5px 16px rgba(20, 43, 73, .055);
        transform: translateY(-2px);
    }

    /* Header */
    .proforma-history-dashboard .exit-part-header {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 10px;
        padding-bottom: 13px;
        border-bottom: 1px solid #f0f2f6;
    }

    .proforma-history-dashboard .exit-part-identity {
        display: flex;
        align-items: center;
        gap: 11px;
        min-width: 0;
    }

    .proforma-history-dashboard .exit-part-icon {
        width: 42px;
        height: 42px;
        flex-shrink: 0;
        display: flex;
        align-items: center;
        justify-content: center;
        border-radius: 11px;
        color: #355a84;
        background: #edf3fa;
    }

    .proforma-history-dashboard .exit-part-icon i {
        font-size: 22px;
    }

    .proforma-history-dashboard .exit-part-title {
        color: #344563;
        font-size: 12px;
        font-weight: 700;
    }

    .proforma-history-dashboard .exit-part-title strong {
        color: #142b49;
        font-size: 13px;
        margin-right: 4px;
    }

    .proforma-history-dashboard .exit-part-subtitle {
        margin-top: 5px;
        color: #99a3b2;
        font-size: 10px;
    }

    /* Status */
    .proforma-history-dashboard .exit-status {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        gap: 5px;
        flex-shrink: 0;
        padding: 6px 10px;
        border-radius: 20px;
        font-size: 10px;
        font-weight: 700;
    }

    .proforma-history-dashboard .exit-status i {
        font-size: 14px;
    }

    .proforma-history-dashboard .status-registered {
        color: #18845c;
        background: #eaf7f0;
        border: 1px solid #d5efdf;
    }

    .proforma-history-dashboard .status-pending {
        color: #b47b25;
        background: #fff7e9;
        border: 1px solid #f4e5c7;
    }

    /* Details */
    .proforma-history-dashboard .exit-part-details {
        display: grid;
        grid-template-columns: repeat(2, minmax(0, 1fr));
        gap: 13px;
        padding: 14px 0;
    }

    .proforma-history-dashboard .exit-detail {
        display: flex;
        flex-direction: column;
        gap: 7px;
        min-width: 0;
    }

    .proforma-history-dashboard .detail-label {
        color: #9aa4b3;
        font-size: 10px;
        font-weight: 600;
    }

    .proforma-history-dashboard .detail-value {
        display: inline-flex;
        align-items: center;
        gap: 5px;
        color: #43536a;
        font-size: 11px;
        font-weight: 700;
        overflow-wrap: anywhere;
    }

    .proforma-history-dashboard .detail-value i {
        font-size: 15px;
        color: #8797ab;
    }

    .proforma-history-dashboard .debt-value {
        color: #d34e58;
    }

    .proforma-history-dashboard .debt-value i {
        color: #d34e58;
    }

    .proforma-history-dashboard .settled-value {
        color: #19845d;
    }

    .proforma-history-dashboard .settled-value i {
        color: #19845d;
    }

    /* Footer */
    .proforma-history-dashboard .exit-part-footer {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 10px;
        padding-top: 12px;
        border-top: 1px solid #f0f2f6;
    }

    .proforma-history-dashboard .exit-footer-hint {
        color: #9aa4b3;
        font-size: 10px;
        display: inline-flex;
        align-items: center;
        gap: 5px;
    }

    .proforma-history-dashboard .exit-footer-hint i {
        font-size: 15px;
    }

    .proforma-history-dashboard .registered-hint {
        color: #19845d;
    }

    /* Button */
    .proforma-history-dashboard .exit-view-btn {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        gap: 6px;
        padding: 8px 14px;
        border: none;
        border-radius: 7px;
        background: #142b49;
        color: #fff;
        font-size: 11px;
        font-weight: 700;
        transition: all .25s ease;
    }

    .proforma-history-dashboard .exit-view-btn i {
        font-size: 16px;
    }

    .proforma-history-dashboard .exit-view-btn:hover {
        background: #294c72;
        color: #fff;
        transform: translateY(-2px);
        box-shadow: 0 4px 10px rgba(20, 43, 73, .16);
    }

    /* Empty State */
    .proforma-history-dashboard .exit-empty-state {
        padding: 45px 15px;
        text-align: center;
    }

    .proforma-history-dashboard .exit-empty-state .empty-icon {
        width: 65px;
        height: 65px;
        display: flex;
        align-items: center;
        justify-content: center;
        margin: 0 auto 15px;
        border-radius: 18px;
        background: #f1f4f8;
        color: #9aa8ba;
    }

    .proforma-history-dashboard .exit-empty-state .empty-icon i {
        font-size: 32px;
    }

    .proforma-history-dashboard .exit-empty-state h6 {
        color: #43536a;
        font-size: 12px;
        font-weight: 800;
    }

    .proforma-history-dashboard .exit-empty-state p {
        color: #9aa4b3;
        font-size: 11px;
        line-height: 1.9;
        margin: 8px 0 0;
    }

    /* ============================================
       RESPONSIVE
    ============================================ */

    @media (max-width: 767px) {

        .proforma-history-dashboard .exit-dashboard-card .card-body {
            padding: 13px;
        }

        .proforma-history-dashboard .exit-part-item {
            padding: 12px;
        }

        .proforma-history-dashboard .exit-part-details {
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 14px 8px;
        }

        .proforma-history-dashboard .exit-part-footer {
            flex-wrap: wrap;
        }

        .proforma-history-dashboard .exit-footer-hint {
            line-height: 1.8;
        }

        .proforma-history-dashboard .exit-view-btn {
            min-height: 36px;
        }

    }

    @media (max-width: 380px) {

        .proforma-history-dashboard .exit-part-header {
            align-items: flex-start;
        }

        .proforma-history-dashboard .exit-part-icon {
            width: 35px;
            height: 35px;
        }

        .proforma-history-dashboard .exit-status {
            font-size: 9px;
            padding: 5px 7px;
        }

        .proforma-history-dashboard .exit-part-footer {
            align-items: stretch;
            flex-direction: column;
        }

        .proforma-history-dashboard .exit-view-btn {
            width: 100%;
        }

    }

</style>
<div class="row proforma-history-dashboard">

    <!-- LEFT COLUMN -->
    <div class="col-md-6">

        <div class="row">

            <!-- FINAL AMOUNT -->
            <div class="col-md-6">
                <div class="card stat-card stat-success text-center">
                    <div class="card-content">
                        <div class="card-body">
                            <div class="stat-icon">
                                <i class="bx bx-wallet"></i>
                            </div>
                            <div class="stat-title">
                                مبلغ نهایی پیش‌فاکتور
                            </div>
                            <h3 class="stat-value primary-font">
                                {$numberNormalizer->floatNumberFormat($getData.invoiceDetail.invoice_sum_total)}
                                <span>ریال</span>
                            </h3>
                        </div>
                    </div>
                </div>
            </div>

            <!-- PRODUCT COUNT -->
            <div class="col-md-6 pl-md-0">
                <div class="card stat-card stat-primary text-center">
                    <div class="card-content">
                        <div class="card-body">

                            <div class="stat-icon">
                                <i class="bx bx-basket"></i>
                            </div>

                            <div class="stat-title">
                                تعداد ردیف محصولات
                            </div>

                            <h3 class="stat-value primary-font">
                                {$getData.invoice_product_count|default:0}
                            </h3>

                        </div>
                    </div>
                </div>
            </div>

            <!-- REMAINING DAYS -->
            <div class="col-md-6">
                {assign var="remainingDays" value=ceil(($getData.day_validity_timestamp - time()) / 86400)}

                <div class="card stat-card stat-danger text-center">
                    <div class="card-content">
                        <div class="card-body">

                            <div class="stat-icon">
                                <i class="bx bx-timer"></i>
                            </div>

                            <div class="stat-title">
                                مانده تا پایان اعتبار
                            </div>

                            <h3 class="stat-value primary-font">
                                {if $remainingDays > 0}
                                    {$remainingDays}
                                    <span>روز</span>
                                {elseif $remainingDays == 0}
                                    امروز
                                {else}
                                    منقضی شده
                                {/if}
                            </h3>

                        </div>
                    </div>
                </div>
            </div>

            <!-- EDIT COUNT -->
            <div class="col-md-6 pl-md-0">
                <div class="card stat-card stat-warning text-center">
                    <div class="card-content">
                        <div class="card-body">

                            <div class="stat-icon">
                                <i class="bx bx-edit-alt"></i>
                            </div>

                            <div class="stat-title">
                                تعداد ویرایش
                            </div>

                            <h3 class="stat-value primary-font">
                                {$getData.invoice_log_count|default:0}
                            </h3>

                        </div>
                    </div>
                </div>
            </div>

            <!-- REVISION CHART -->
            <div class="col-md-12">

                <div class="card chart-card">

                    <div class="card-content">

                        <div class="card-body">

                            <div class="section-header">
                                <h5 class="section-title">
                                    <i class="bx bx-line-chart"></i>
                                    روند تغییرات مبلغ پیش‌فاکتور
                                </h5>
                            </div>

                            {foreach $invoiceLog|default:[] as $item}
                                {assign var="decodeProformaInvoiceDetails" value=json_decode($item.ProformaInvoiceDetails,true)}
                                <input readonly
                                       type="hidden"
                                       class="editTotalPriceChart"
                                       data-date="{jdate("Y/m/d",strtotime($item['created_at']))}"
                                       value="{$decodeProformaInvoiceDetails[0]['invoice_sum_total']|default:0}">
                            {/foreach}

                            <div id="proformaRevisionChart"></div>

                        </div>

                    </div>

                </div>

            </div>

        </div>

    </div>

    <!-- RIGHT COLUMN -->
    <div class="col-md-6 pl-md-0">

        <div class="card timeline-card">

            <div class="card-content">

                <div class="card-body">

                    <div class="section-header">

                        <h5 class="section-title">
                            <i class="bx bx-history"></i>
                            تاریخچه ویرایش پیش‌فاکتور
                        </h5>

                        <span class="section-count">
                            {$getData.invoice_log_count|default:0} ویرایش
                        </span>

                    </div>

                    <ul class="widget-timeline history-timeline mb-0">

                        {if $invoiceLog|@count > 0}

                            {foreach $invoiceLog as $item}

                                {assign var="diffTime" value=$smarty.now - strtotime($item.created_at)}
                                {assign var="diffMinutes" value=floor($diffTime / 60)}
                                {assign var="diffHours" value=floor($diffTime / 3600)}
                                {assign var="diffDays" value=floor($diffTime / 86400)}
                                <li class="timeline-items timeline-icon-primary active">

                                    <div class="timeline-time">
                                        {jdate("H:i Y/m/d", strtotime($item.created_at))}
                                    </div>

                                    <h6 class="timeline-title">
                                        ویرایش توسط
                                        <code>
                                            {$userHelper->getUserFullName($item.user_id)}
                                        </code>
                                    </h6>

                                    <p class="timeline-text">

                                        {if $diffMinutes < 1}
                                            همین الان

                                        {elseif $diffMinutes < 60}
                                            {$diffMinutes} دقیقه پیش

                                        {elseif $diffHours < 24}
                                            {$diffHours} ساعت پیش

                                        {else}
                                            {$diffDays} روز پیش

                                        {/if}

                                    </p>

                                    <div class="timeline-content">

                                        <img src="{$userHelper->getUserImage($item.user_id)}"
                                             alt="user"
                                             width="34"
                                             height="34">

                                    </div>

                                </li>
                            {/foreach}

                        {else}
                            <div class="history-empty">
                                <i class="bx bx-history"></i>
                                <p>هنوز هیچ ویرایشی برای این پیش‌فاکتور ثبت نشده است.</p>
                            </div>
                        {/if}

                    </ul>

                </div>

            </div>

        </div>

    </div>

    <div class="col-md-6">
        <div class="card exit-dashboard-card">
            <div class="card-content">
                <div class="card-body">
                    <div class="section-header">
                        <h5 class="section-title">
                            <i class="bx bx-package"></i>
                            اعلام خروج پارت‌ها
                        </h5>
                        <span class="section-count">
                        {$productPart|@count} پارت
                    </span>
                    </div>
                    <div class="exit-parts-list" style="height: 500px;overflow-y: auto">
                        {if $productPart|@count > 0}
                            {foreach $productPart as $item}
                                <div class="exit-part-item">
                                    <!-- Part Header -->
                                    <div class="exit-part-header">
                                        <div class="exit-part-identity">
                                            <div class="exit-part-icon">
                                                <i class="bx bx-package"></i>
                                            </div>
                                            <div>
                                                <div class="exit-part-title">
                                                    پارت خروج
                                                    <strong>P-{$item.id}</strong>
                                                </div>
                                                <div class="exit-part-subtitle">
                                                    {$item.productPartItems|@count}
                                                    ردیف محصول
                                                </div>
                                            </div>
                                        </div>
                                        {if $item.productExitPart}
                                            <span class="exit-status status-registered">
                                            <i class="bx bx-check-circle"></i>
                                            ثبت شده
                                        </span>
                                        {else}
                                            <span class="exit-status status-pending">
                                            <i class="bx bx-time-five"></i>
                                            در انتظار خروج
                                        </span>
                                        {/if}
                                    </div>
                                    <!-- Part Details -->
                                    <div class="exit-part-details">
                                        <div class="exit-detail">
                                        <span class="detail-label">
                                            وضعیت مالی
                                        </span>
                                            {if $item.productExitPart.partDebt.debt_amount|default:0 > 0}
                                                <span class="detail-value debt-value">
                                                <i class="bx bx-error-circle"></i>
                                                {$item.productExitPart.partDebt.debt_amount|number_format}
                                                ریال بدهکار
                                            </span>
                                            {elseif $item.productExitPart}
                                                <span class="detail-value settled-value">
                                                <i class="bx bx-check-circle"></i>
                                                تسویه شده
                                            </span>
                                            {else}
                                                <span class="detail-value">
                                                در انتظار تسویه
                                            </span>
                                            {/if}
                                        </div>
                                        {if $item.productExitPart}
                                            <div class="exit-detail">
                                            <span class="detail-label">
                                                تاریخ اعلام خروج
                                            </span>
                                                <span class="detail-value">
                                                <i class="bx bx-calendar"></i>
                                                {jdate("Y/m/d H:i",strtotime($item.productExitPart.created_at))}
                                            </span>
                                            </div>
                                            <div class="exit-detail">
                                            <span class="detail-label">
                                                کارشناس ثبت‌کننده
                                            </span>
                                                <span class="detail-value">
                                                <i class="bx bx-user"></i>
                                                {$item.expert.full_name}
                                            </span>
                                            </div>
                                        {/if}
                                    </div>
                                    <!-- Footer -->
                                    <div class="exit-part-footer">
                                        {if !$item.productExitPart}
                                            <span class="exit-footer-hint">
                                            <i class="bx bx-info-circle"></i>
                                            هنوز خروجی برای این پارت ثبت نشده است.
                                        </span>
                                        {else}
                                            <span class="exit-footer-hint registered-hint">
                                            <i class="bx bx-check-double"></i>
                                            اطلاعات خروج ثبت شده است.
                                        </span>
                                        {/if}
                                    </div>
                                </div>
                            {/foreach}
                        {else}
                            <div class="exit-empty-state">
                                <div class="empty-icon">
                                    <i class="bx bx-package"></i>
                                </div>
                                <h6>پارتی برای اعلام خروج وجود ندارد</h6>
                                <p>
                                    هنوز هیچ پارت محصولی برای این پیش‌فاکتور تعریف نشده است.
                                </p>
                            </div>
                        {/if}
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

