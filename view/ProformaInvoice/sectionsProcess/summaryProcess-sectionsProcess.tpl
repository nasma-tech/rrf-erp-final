
<div class="row proforma-history-dashboard">


    <!-- ==========================================
         LEFT COLUMN: FINANCIAL OVERVIEW
    =========================================== -->
    <div class="col-xl-6 col-lg-6 col-md-6 col-12">
        <!-- ==========================================
             FINANCIAL INFORMATION
        =========================================== -->
        <div class="row">

            <!-- PAYMENT PROGRESS -->
            <div class="col-md-6 col-12">

                <div class="card payment-progress-card">
                    <div class="card-content">
                        <div class="card-body">

                            <div class="payment-progress-header">

                                <div class="payment-progress-title">

                                    <div class="payment-progress-icon">
                                        <i class="bx bx-wallet"></i>
                                    </div>

                                    <div>
                                        <h6>درصد واریزی پیش‌فاکتور</h6>
                                        <span>میزان پرداخت نسبت به مبلغ کل</span>
                                    </div>

                                </div>

                                <span class="payment-percent-badge">
                                    {$paymentPercentage['percent']|default:0|round:1}%
                                </span>

                            </div>

                            <div class="payment-progress-bar">
                                <div class="payment-progress-fill"
                                     style="width: {$paymentPercentage['percent']|default:0}%;">
                                </div>
                            </div>

                            <div class="payment-progress-details">

                                <div class="payment-detail-item">

                                    <span class="payment-detail-label">
                                        <i class="bx bx-check-circle"></i>
                                        مبلغ واریزی
                                    </span>

                                    <strong class="payment-paid">
                                        {$paymentPercentage['payment']|default:0|number_format}
                                        <small>ریال</small>
                                    </strong>

                                </div>

                                <div class="payment-detail-item">

                                    <span class="payment-detail-label">
                                        <i class="bx bx-time-five"></i>
                                        مانده قابل پرداخت
                                    </span>

                                    <strong class="payment-remain">
                                        {$paymentPercentage['remianing']|default:0|max:0|number_format}
                                        <small>ریال</small>
                                    </strong>

                                </div>

                            </div>

                        </div>
                    </div>
                </div>

            </div>


            <!-- PAYMENT TYPE -->
            <div class="col-md-6 col-12">

                <div class="card payment-type-card">
                    <div class="card-content">
                        <div class="card-body">

                            <div class="payment-type-header">

                                <div class="payment-type-icon">
                                    <i class="bx bx-wallet"></i>
                                </div>

                                <div class="payment-type-heading">
                                    <h6>نحوه پرداخت پیش‌فاکتور</h6>
                                    <span>روش پرداخت مبلغ پیش‌فاکتور</span>
                                </div>

                            </div>

                            {if $paymentType == 1}
                                <div class="payment-type-result cash-payment">
                                    <div class="payment-type-result-icon">
                                        <i class="bx bx-money"></i>
                                    </div>
                                    <div class="payment-type-result-content">
                                        <strong>پرداخت نقدی</strong>
                                        <span>تسویه از طریق وجه نقد</span>
                                    </div>
                                    <div class="payment-type-status">
                                        <i class="bx bx-check-circle"></i>
                                        نقدی
                                    </div>
                                </div>
                            {elseif $paymentType == 2}
                                <div class="payment-type-result cheque-payment">
                                    <div class="payment-type-result-icon">
                                        <i class="bx bx-receipt"></i>
                                    </div>
                                    <div class="payment-type-result-content">
                                        <strong>پرداخت چکی</strong>
                                        <span>تسویه از طریق چک</span>
                                    </div>
                                    <div class="payment-type-status">
                                        <i class="bx bx-calendar-check"></i>
                                        چکی
                                    </div>
                                </div>
                            {elseif $paymentType == 3}
                                <div class="payment-type-result mixed-payment">
                                    <div class="payment-type-result-icon">
                                        <i class="bx bx-transfer-alt"></i>
                                    </div>
                                    <div class="payment-type-result-content">
                                        <strong>پرداخت ترکیبی</strong>
                                        <span>ترکیبی از پرداخت نقدی و چکی</span>
                                    </div>
                                    <div class="payment-type-status">
                                        <i class="bx bx-check-double"></i>
                                        ترکیبی
                                    </div>
                                </div>
                            {else}
                                <div class="payment-type-result unknown-payment">
                                    <div class="payment-type-result-icon">
                                        <i class="bx bx-info-circle"></i>
                                    </div>
                                    <div class="payment-type-result-content">
                                        <strong>روش پرداخت نامشخص</strong>
                                        <span>اطلاعات نحوه پرداخت ثبت نشده است</span>
                                    </div>
                                </div>
                            {/if}
                            <div class="payment-type-footer">
                                <i class="bx bx-shield-quarter"></i>
                                <span>اطلاعات روش پرداخت پیش‌فاکتور</span>
                            </div>
                        </div>
                    </div>
                </div>

            </div>

        </div>

        <!-- STATISTICS -->
        <div class="row">

            <!-- FINAL AMOUNT -->
            <div class="col-md-6 col-12">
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
                                {$getData.invoiceDetail.invoice_sum_total|default:0|number_format}
                                <span>ریال</span>
                            </h3>

                        </div>
                    </div>
                </div>
            </div>

            <!-- PRODUCT COUNT -->
            <div class="col-md-6 col-12">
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
            <div class="col-md-6 col-12">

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
            <div class="col-md-6 col-12">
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

        </div>





        <!-- ==========================================
             REVISION CHART
        =========================================== -->
        <div class="row">

            <div class="col-12">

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


    <!-- ==========================================
         RIGHT COLUMN: HISTORY & OPERATIONS
    =========================================== -->
    <div class="col-xl-6 col-lg-6 col-md-6 col-12 pl-md-0">

        <!-- ==========================================
             TIMELINE: INVOICE HISTORY
        =========================================== -->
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
                                <p>
                                    هنوز هیچ ویرایشی برای این پیش‌فاکتور ثبت نشده است.
                                </p>
                            </div>

                        {/if}

                    </ul>

                </div>
            </div>

        </div>


        <!-- ==========================================
             EXIT PARTS DASHBOARD
        =========================================== -->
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

                    <div class="exit-parts-list">

                        {if $productPart|@count > 0}

                            {foreach $productPart as $item}

                                <div class="exit-part-item">

                                    <!-- PART HEADER -->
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


                                    <!-- PART DETAILS -->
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


                                    <!-- PART FOOTER -->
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
