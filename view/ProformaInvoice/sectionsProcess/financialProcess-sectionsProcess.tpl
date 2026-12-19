<div class="pd-payment-page">

    <!-- عنوان بخش -->
    <div class="pd-payment-heading">
        <div class="pd-payment-heading-icon">
            <i class="bx bx-wallet"></i>
        </div>
        <div class="pd-payment-heading-info">
            <h4>گزارش مالی پیش‌فاکتور</h4>
            <span>خلاصه وضعیت پرداخت‌ها و گردش مالی</span>
        </div>
        <div class="pd-payment-heading-tag">
            <i class="bx bx-receipt"></i>
            اطلاعات مالی
        </div>
    </div>

    <!-- کارت‌های آماری -->
    <div class="pd-payment-stats">

        <div class="pd-stat-card pd-stat-total">
            <div class="pd-stat-top">
                <div class="pd-stat-icon">
                    <i class="bx bx-wallet"></i>
                </div>
                <span class="pd-stat-caption">مبلغ کل پیش‌فاکتور</span>
            </div>
            <div class="pd-stat-value">
                {number_format($paymentData['invoice_sum_total'])}
                <small>ریال</small>
            </div>
            <div class="pd-stat-footer">مبلغ نهایی پیش‌فاکتور</div>
        </div>

        <div class="pd-stat-card pd-stat-approved">
            <div class="pd-stat-top">
                <div class="pd-stat-icon">
                    <i class="bx bx-check-circle"></i>
                </div>
                <span class="pd-stat-caption">واریزی تأیید شده</span>
            </div>
            <div class="pd-stat-value">
                {number_format($paymentData['approvedPayment'])}
                <small>ریال</small>
            </div>
            <div class="pd-stat-footer">مجموع پرداخت‌های تأییدشده</div>
        </div>

        <div class="pd-stat-card pd-stat-pending">
            <div class="pd-stat-top">
                <div class="pd-stat-icon">
                    <i class="bx bx-time-five"></i>
                </div>
                <span class="pd-stat-caption">در انتظار تأیید</span>
            </div>
            <div class="pd-stat-value">
                {number_format($paymentData['preparingPayment'])}
                <small>ریال</small>
            </div>
            <div class="pd-stat-footer">پرداخت‌های بررسی‌نشده</div>
        </div>

        <div class="pd-stat-card pd-stat-rejected">
            <div class="pd-stat-top">
                <div class="pd-stat-icon">
                    <i class="bx bx-x-circle"></i>
                </div>
                <span class="pd-stat-caption">واریزی تأیید نشده</span>
            </div>
            <div class="pd-stat-value">
                {number_format($paymentData['canceledPayment'])}
                <small>ریال</small>
            </div>
            <div class="pd-stat-footer">مجموع پرداخت‌های ردشده</div>
        </div>

        <div class="pd-stat-card pd-stat-balance">
            <div class="pd-stat-top">
                <div class="pd-stat-icon">
                    <i class="bx bx-money"></i>
                </div>
                <span class="pd-stat-caption">مانده قابل پرداخت</span>
            </div>
            <div class="pd-stat-value">
                {$finalPrice = $paymentData['invoice_sum_total'] - $paymentData['approvedPayment']}

                {if $finalPrice < 0}
                    <span class="text-success">
            {number_format(abs($finalPrice))}
            <small>ریال | بستانکار</small>
            </span>
                {elseif $finalPrice > 0}
                    <span class="text-danger">
            {number_format($finalPrice)}
            <small>ریال | بدهکار</small>
                    </span>
                {else}
                    <span class="text-primary">تسویه</span>
                {/if}
            </div>
            <div class="pd-stat-footer">مبلغ کل منهای واریزی تأییدشده</div>
        </div>
    </div>

    <div class="card shadow">
        <div class="card-content">
            <div class="card-body">
                <ul class="nav nav-tabs nav-fill" id="myTab" role="tablist">
                    <li class="nav-item current">
                        <a class="nav-link active" id="paymentAllocationHistory-tab-fill" data-toggle="tab"
                           href="#paymentAllocationHistory-fill" role="tab"
                           aria-controls="paymentAllocationHistory-fill" aria-selected="true">
                            تاریخچه پرداخت‌ها
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" id="exitAllocationHistory-tab-fill" data-toggle="tab"
                           href="#exitAllocationHistory-fill" role="tab" aria-controls="exitAllocationHistory-fill"
                           aria-selected="false">
                            خروج ها
                        </a>
                    </li>
                </ul>
            </div>
        </div>
    </div>
    <div class="tab-content pt-1 mb-5">
        <div class="tab-pane active" id="paymentAllocationHistory-fill" role="tabpanel"
             aria-labelledby="paymentAllocationHistory-tab-fill">
            <div class="pd-payment-table-card">
                <div class="pd-payment-table-header">
                    <div class="pd-payment-table-title">
                        <div class="pd-payment-table-title-icon">
                            <i class="bx bx-list-ul"></i>
                        </div>
                        <div>
                            <h5>تاریخچه پرداخت‌ها</h5>
                            <span>جزئیات و وضعیت تمامی واریزی‌های ثبت‌شده</span>
                        </div>
                    </div>

                    <div class="pd-payment-table-label">
                        <i class="bx bx-detail"></i>
                        جزئیات تراکنش‌ها
                    </div>
                </div>

                <div class="pd-payment-table-wrapper">
                    <table class="pd-payment-table">
                        <thead>
                        <tr>
                            <th class="border">نحوه پرداخت</th>
                            <th class="border">بانک</th>
                            <th class="border">شناسه واریز</th>
                            <th class="border">شماره چک</th>
                            <th class="border">تاریخ تخصیص</th>
                            <th class="border">مبلغ پرداختی</th>
                            <th class="border">توضیحات</th>
                            <th class="border">وضعیت پرداخت</th>
                            <th class="border">کاربر ثبت‌کننده</th>
                        </tr>
                        </thead>

                        <tbody>
                        {foreach $invoicePaymentDetail as $data}
                            <tr>
                                <td class="border">
                                    <span class="pd-payment-method">
                                        {$data.payment.paymentMethodData.title|default:'-'}
                                    </span>
                                </td>

                                <td class="border">
                                    {$data.payment.bankAccountData.bank_branch_name|default:'-'}</td>
                                <td class="border">
                                    <span class="pd-payment-reference">
                                        {$data.payment.reference_no|default:'-'}
                                    </span>
                                </td>

                                <td class="border">
                                    {$data.payment.chequeData.cheque_number|default:'-'}
                                </td>
                                <td class="border">
                                    <span class="pd-payment-date">
                                        {$data.allocationDate}
                                    </span>
                                </td>
                                <td class="border">
                                    <span class="pd-payment-amount">
                                        {$data.payment_amount|default:0|number_format}
                                        <small>ریال</small>
                                    </span>
                                </td>
                                <td class="border">
                                    <button type="button"
                                            class="pd-payment-description-btn viewDescription"
                                            data-text="{$data.payment.payment_description|default:'-'}"
                                            title="مشاهده توضیحات">
                                        <i class="bx bx-note"></i>
                                    </button>
                                </td>

                                <td class="border">
                                    {if $data.status === 0}
                                        <span class="pd-payment-status pd-status-pending">
                                    <i class="bx bx-time-five"></i>
                                    در انتظار تأیید
                                </span>
                                    {elseif $data.status === 1}
                                        <span class="pd-payment-status pd-status-approved">
                                    <i class="bx bx-check-circle"></i>
                                    تأیید شده
                                </span>
                                    {elseif $data.status === 2}
                                        <span class="pd-payment-status pd-status-rejected">
                                    <i class="bx bx-x-circle"></i>
                                    عدم تأیید
                                </span>
                                    {else}
                                        <span class="pd-payment-status pd-status-review">
                                    <i class="bx bx-refresh"></i>
                                    بررسی مجدد
                                </span>
                                    {/if}
                                </td>

                                <td class="border">
                                    <div class="pd-payment-user">
                                        <i class="bx bx-user-circle"></i>
                                        {$data.payment.userData.full_name|default:'-'}
                                    </div>
                                </td>
                            </tr>
                            {foreachelse}
                            <tr>
                                <td class="border" colspan="9">
                                    <div class="pd-payment-empty">
                                        <i class="bx bx-receipt"></i>
                                        <strong>پرداختی ثبت نشده است</strong>
                                        <span>هنوز هیچ تراکنشی برای این پیش‌فاکتور ثبت نشده است.</span>
                                    </div>
                                </td>
                            </tr>
                        {/foreach}
                        </tbody>
                    </table>
                </div>

            </div>
        </div>
        <div class="tab-pane" id="exitAllocationHistory-fill" role="tabpanel"
             aria-labelledby="exitAllocationHistory-tab-fill">
            <div class="pd-payment-table-card">
                <div class="pd-payment-table-header">
                    <div class="pd-payment-table-title">
                        <div class="pd-payment-table-title-icon">
                            <i class="bx bx-list-ul"></i>
                        </div>
                        <div>
                            <h5>تاریخچه خروج ها</h5>
                            <span>جزئیات و وضعیت خروج ها</span>
                        </div>
                    </div>
                    <div class="pd-payment-table-label">
                        <i class="bx bx-detail"></i>
                        جزئیات تراکنش‌ها
                    </div>
                </div>

                <div class="pd-payment-table-wrapper">
                    <table class="pd-payment-table">
                        <thead>
                        <tr>
                            <th class="border">عنوان پارت</th>
                            <th class="border">تاریخ خروج</th>
                            <th class="border">مانده بدهی</th>
                            <th class="border">وضعیت</th>
                            <th class="border">وضعیت خروج</th>
                            <th class="border">توسط</th>
                            <th class="border">عملیات</th>
                        </tr>
                        </thead>
                        <tbody>
                        {foreach $getData.exitProductData|default:[] as $item}
                            {assign var='calculateExitList' value=$item.partDebt.debt_amount|default:0 - $item->debtCalculate()|default:0}
                            <tr>
                                <td class="border">پارت - P{$item.product_part_id}</td>
                                <td class="border">{$item.exitDate}</td>
                                <td class="border">{$calculateExitList|number_format|default:0}</td>
                                <td class="border">
                                    {if $calculateExitList > 0}
                                        <span class="badge badge-light-danger">تسویه نشده</span>
                                    {else}
                                        <span class="badge badge-light-success">تسویه شده</span>
                                    {/if}
                                </td>
                                <td class="border">
                                    {if $calculateExitList == 0}
                                        <span class="badge badge-light-success">خارج شده</span>
                                    {elseif $item.exitException}
                                        <span class="badge badge-light-danger">خروج مجاز با بدهی</span>
                                    {else}
                                        <span class="badge badge-light-warning">در انتظار خروج</span>
                                    {/if}
                                </td>
                                <td class="border">
                                    {$item.expert.full_name}
                                </td>
                                <td class="border">
                                    <div class="dropup">
                                          <span class="bx bx-dots-vertical-rounded font-medium-3 dropdown-toggle nav-hide-arrow cursor-pointer"
                                                data-toggle="dropdown" aria-haspopup="true"
                                                aria-expanded="false" role="menu">
                                          </span>
                                        <div class="dropdown-menu" x-placement="bottom-start"
                                             style="position: absolute; transform: translate3d(53px, 20px, 0px); top: 0px; left: 0px; will-change: transform;">
                                            <a class="dropdown-item cursor-pointer" href="#"><i
                                                        class="bx bx-file mr-1"></i>نامه اعلام بدهی</a>
                                            {if $calculateExitList > 0 && !$item.exitException}
                                                <a class="dropdown-item cursor-pointer exitPartsExceptionButton"
                                                   data-exitpart="{$item.id}"><i
                                                            class="bx bx-exit mr-1"></i>خروج مجاز با بدهی</a>
                                            {/if}
                                        </div>
                                    </div>
                                </td>
                            </tr>
                        {/foreach}
                        </tbody>
                    </table>
                </div>

            </div>
        </div>
    </div>

</div>
