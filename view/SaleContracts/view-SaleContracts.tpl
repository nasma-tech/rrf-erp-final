{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}
<div class="cc-contract-header-actions">
    <a href="/ProformaInvoice/process/{$getData.proforma_invoice_id}"
       class="cc-contract-btn cc-process-btn-primary text-white">
        <i class="bx bx-git-branch"></i>
        فرایند فروش
    </a>

    {if !$getData.contractStatus}
        <a href="/ProformaInvoice/editIndex/{$getData.proforma_invoice_id}"
           class="cc-contract-btn cc-contract-btn-primary text-white">
            <i class="bx bxs-file-plus"></i>
            ثبت الحاقیه جدید
        </a>
    {/if}
    {if !$getData.contractStatus|default:''}
        <div class="cc-contract-actions btn-group dropright">
            <button type="button"
                    class="cc-contract-btn cc-contract-btn-light dropdown-toggle"
                    data-toggle="dropdown"
                    aria-haspopup="true"
                    aria-expanded="false">

                <i class="bx bx-dots-vertical-rounded"></i>
                عملیات
            </button>
            <div class="dropdown-menu cc-contract-dropdown">
                <a href="#" class="dropdown-item closeContractButton" data-type="cancelContract"
                   id="option_cancel_contract">
                    <i class="bx bx-x-circle"></i>
                    لغو قرارداد
                </a>
                <div class="dropdown-divider"></div>
                <a href="#" class="dropdown-item closeContractButton" data-type="endContract" id="close_contract">
                    <i class="bx bx-lock-alt"></i>
                    بستن قرارداد
                </a>
            </div>
        </div>
    {/if}
</div>

<div class="app-content content">
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="card">
                    <div class="card-header">
                        <h4 class="card-title" style="float: right">{$singleName}</h4>
                        <div class="heading-elements">
                            {$buttonHelper->refreshAndBackBtn()}
                        </div>
                    </div>
                    <hr>
                    <div class="card-content">
                        <div class="card-body">
                            <input type="hidden" id="invoiceId" readonly="readonly"
                                   value="{$getData.proforma_invoice_id}">
                            <input type="hidden" id="contractId" readonly="readonly" value="{$getData.id}">
                            <div class="cc-contract-page" dir="rtl">
                                <!-- Contract Header -->
                                <div class="cc-contract-header">
                                    <div class="cc-contract-header-main">
                                        <div class="cc-contract-file-icon">
                                            <i class="bx bx-file-blank"></i>
                                        </div>

                                        <div class="cc-contract-heading">
                                            <div class="cc-contract-title-row">
                                                <h4>قرارداد شماره {$getData.proformaInvoice.invoice_number}</h4>
                                                {if !$getData.contractStatus}
                                                    <span class="cc-contract-status"><i class="bx bx-check-circle"></i>فعال</span>
                                                {elseif $getData.contractStatus.status|default:'' == 'endContract'}
                                                    <span class="cc-contract-status-cancel"><i
                                                                class="bx bx-check-circle"></i>بسته شده</span>
                                                {elseif $getData.contractStatus.status|default:'' == 'cancelContract'}
                                                    <span class="cc-contract-status-cancel"><i
                                                                class="bx bx-check-circle"></i>لغو قراراداد شده</span>
                                                {/if}
                                            </div>

                                            <div class="cc-contract-subtitle">
                                                <span><i class="bx bx-user"></i>{$getData.proformaInvoice.contact.first_name} {$getData.proformaInvoice.contact.last_name}</span>
                                                <span><i class="bx bx-buildings"></i>{$getData.proformaInvoice.company.company_name|default:' - '}</span>
                                                <span><i class="bx bx-calendar-alt"></i> پیش‌فاکتور اولیه: {jdate("Y/m/d",strtotime($getData.proformaInvoice.created_at))}</span>
                                            </div>
                                        </div>
                                    </div>


                                    <div class="cc-contract-header-meta">
                                        <div class="cc-contract-meta-item">
                                            <span>تاریخ قرارداد</span>
                                            <strong>{jdate("Y/m/d",$getData.convert_to_contract)}</strong>
                                        </div>
                                        {if $getData.contractStatus.status|default:'' == 'endContract'}
                                            <div class="cc-contract-meta-item">
                                                <span>تاریخ بسته شدن قرارداد</span>
                                                <strong>{$getData.contractStatus.actionDate}</strong>
                                            </div>
                                        {elseif $getData.contractStatus.status|default:'' == 'cancelContract'}
                                            <div class="cc-contract-meta-item">
                                                <span>تاریخ لغو قرارداد</span>
                                                <strong>{$getData.contractStatus.actionDate}</strong>
                                            </div>
                                        {/if}

                                        <div class="cc-contract-meta-item">
                                            <span>تعداد الحاقیه‌ها</span>
                                            <strong>{$getData.addendum_count} مورد</strong>
                                        </div>
                                    </div>
                                </div>

                                <!-- Financial Statistics -->
                                <div class="cc-contract-stats">
                                    <div class="cc-contract-stat cc-stat-total">
                                        <div class="cc-contract-stat-icon">
                                            <i class="bx bx-wallet"></i>
                                        </div>
                                        <div class="cc-contract-stat-content">
                                            <span>مبلغ فعلی قرارداد</span>
                                            <strong>{$numberNormalizer->floatNumberFormat($getData.proformaInvoice.invoiceDetail.invoice_sum_total)}</strong>
                                            <small>ریال</small>
                                        </div>
                                    </div>

                                    <div class="cc-contract-stat cc-stat-paid">
                                        <div class="cc-contract-stat-icon">
                                            <i class="bx bx-badge-check"></i>
                                        </div>
                                        <div class="cc-contract-stat-content">
                                            <span>مجموع واریزی تأییدشده</span>
                                            <strong>{$numberNormalizer->floatNumberFormat($getData->proformaInvoice->paymentAllocation->where('status',1)->sum('payment_amount'))}</strong>
                                            <small>ریال</small>
                                        </div>
                                    </div>

                                    <div class="cc-contract-stat cc-stat-pending">
                                        <div class="cc-contract-stat-icon">
                                            <i class="bx bx-time-five"></i>
                                        </div>
                                        <div class="cc-contract-stat-content">
                                            <span>واریزی در انتظار تأیید</span>
                                            <strong>{$numberNormalizer->floatNumberFormat($getData->proformaInvoice->paymentAllocation->where('status',0)->sum('payment_amount'))}</strong>
                                            <small>ریال</small>
                                        </div>
                                    </div>

                                    <div class="cc-contract-stat cc-stat-balance">
                                        <div class="cc-contract-stat-icon">
                                            <i class="bx bx-chart"></i>
                                        </div>
                                        <div class="cc-contract-stat-content">
                                            <span>مانده قابل پرداخت</span>
                                            <strong>{$numberNormalizer->floatNumberFormat($getData.proformaInvoice.invoiceDetail.invoice_sum_total - $getData->proformaInvoice->paymentAllocation->where('status',1)->sum('payment_amount'))}</strong>
                                            <small>ریال</small>
                                        </div>
                                    </div>

                                </div>

                                <!-- Contract Tabs -->

                                <div class="cc-contract-tabs-card">

                                    <!-- Tab Navigation -->
                                    <div class="cc-contract-tabs" role="tablist">

                                        <button type="button" class="cc-contract-tab active"
                                                data-tab="overview" role="tab" aria-selected="true">
                                            <i class="bx bx-layout"></i>
                                            نمای کلی
                                        </button>

                                    </div>

                                    <!-- Tab Contents -->
                                    <div class="cc-contract-tab-content">

                                        <!-- 1. Overview -->
                                        <div class="cc-contract-tab-pane active" id="cc-tab-overview" role="tabpanel">

                                            <div class="cc-contract-section-heading">
                                                <div>
                                                    <h5><i class="bx bx-info-circle"></i> اطلاعات کلی قرارداد</h5>
                                                    <p>خلاصه اطلاعات و مشخصات قرارداد</p>
                                                </div>
                                            </div>

                                            <div class="cc-contract-info-grid">

                                                <div class="cc-contract-info-card">
                                                    <div class="cc-contract-info-heading">
                                                        <i class="bx bx-user"></i>
                                                        <h5>اطلاعات مشتری و قرارداد</h5>
                                                    </div>

                                                    <div class="cc-contract-info-list">
                                                        <div>
                                                            <span>نام مشتری</span><strong>{$getData.proformaInvoice.contact.first_name} {$getData.proformaInvoice.contact.last_name}</strong>
                                                        </div>
                                                        <div>
                                                            <span>شرکت مشتری</span><strong>{$getData.proformaInvoice.company.company_name|default:' - '}</strong>
                                                        </div>
                                                        <div>
                                                            <span>شماره قرارداد</span><strong>{$getData.proformaInvoice.invoice_number}</strong>
                                                        </div>
                                                        <div>
                                                            <span>شماره پیش‌فاکتور</span><strong>{$getData.proformaInvoice.invoice_number}</strong>
                                                        </div>
                                                        <div>
                                                            <span>تاریخ قرارداد</span><strong>{jdate("Y/m/d",$getData.convert_to_contract)}</strong>
                                                        </div>
                                                        <div>
                                                            <span>تیم فروش</span><strong>{$getData.proformaInvoice.saleTeam.team_title}</strong>
                                                        </div>
                                                        <div>
                                                            <span>بازاریاب</span><strong>{$getData.proformaInvoice.marketer.marketer_full_name|default:' - '}</strong>
                                                        </div>
                                                    </div>
                                                </div>

                                                <div class="cc-contract-info-card">
                                                    <div class="cc-contract-info-heading">
                                                        <i class="bx bx-paperclip"></i>
                                                        <h5>اسناد و مستندات</h5>
                                                    </div>

                                                    <div class="cc-contract-document">
                                                        <div class="cc-contract-document-icon">
                                                            <i class="bx bxs-file-pdf"></i>
                                                        </div>
                                                        <div class="cc-contract-document-info">
                                                            <strong>قرارداد اصلی.pdf</strong>
                                                            <span>سند قرارداد اولیه</span>
                                                        </div>
                                                        <button type="button" title="دانلود">
                                                            <i class="bx bx-download"></i>
                                                        </button>
                                                    </div>

                                                    <div class="cc-contract-document">
                                                        <div class="cc-contract-document-icon">
                                                            <i class="bx bxs-file-pdf"></i>
                                                        </div>
                                                        <div class="cc-contract-document-info">
                                                            <strong>الحاقیه شماره ۳.pdf</strong>
                                                            <span>آخرین سند الحاقیه</span>
                                                        </div>
                                                        <button type="button" title="دانلود">
                                                            <i class="bx bx-download"></i>
                                                        </button>
                                                    </div>
                                                </div>

                                            </div>
                                        </div>


                                        <!-- 2. Addendums -->
                                        <div class="cc-contract-tab-pane" id="cc-tab-addendums" role="tabpanel">

                                            <div class="cc-contract-section-heading">
                                                <div>
                                                    <h5><i class="bx bx-history"></i> تاریخچه الحاقیه‌های قرارداد</h5>
                                                    <p>تمام تغییرات و اصلاحات ثبت‌شده روی قرارداد</p>
                                                </div>
                                                {if !$getData.contractStatus}
                                                    <a target="_blank"
                                                       href="/ProformaInvoice/editIndex/{$getData.proforma_invoice_id}"
                                                       class="cc-contract-btn cc-contract-btn-primary text-white">
                                                        <i class="bx bxs-file-plus"></i>
                                                        ثبت الحاقیه جدید
                                                    </a>
                                                {/if}
                                            </div>

                                            <div class="cc-contract-timeline">

                                                {foreach $getData.addendum as $key=>$item}
                                                    <div class="cc-contract-timeline-item">
                                                        <div class="cc-contract-timeline-marker">
                                                            <i class="bx bxs-file-plus"></i>
                                                        </div>
                                                        <div class="cc-contract-addendum">
                                                            <div class="cc-contract-addendum-header">
                                                                <div class="cc-contract-addendum-title">
                                                                    <strong>الحاقیه
                                                                        شماره {$getData.proformaInvoice.invoice_number}
                                                                        /{$item.id}</strong>
                                                                </div>
                                                                <span class="cc-contract-addendum-status approved">
                                                                <i class="bx bx-check-circle"></i> تأیید شده
                                                            </span>
                                                            </div>

                                                            <div class="cc-contract-addendum-meta">
                                                                <span><i class="bx bx-calendar"></i>{jdate("Y/m/d",$item.addendum_date)}</span>
                                                                <span><i class="bx bx-user"></i>{$item.expert.full_name}</span>
                                                            </div>

                                                            <div class="cc-contract-addendum-footer">
                                                                <span><i class="bx bx-user-check"></i> تأییدکننده: مدیر فروش</span>
                                                                <button type="button" class="cc-contract-detail-btn">
                                                                    مشاهده جزئیات <i class="bx bx-left-arrow-alt"></i>
                                                                </button>
                                                            </div>
                                                        </div>
                                                    </div>
                                                {/foreach}

                                                <div class="cc-contract-timeline-item original">
                                                    <div class="cc-contract-timeline-marker">
                                                        <i class="bx bx-file"></i>
                                                    </div>

                                                    <div class="cc-contract-addendum">
                                                        <div class="cc-contract-addendum-header">
                                                            <div class="cc-contract-addendum-title">
                                                                <strong>قرارداد اولیه</strong>
                                                            </div>
                                                            <span class="cc-contract-addendum-status original-status">نسخه اصلی</span>
                                                        </div>

                                                        <div class="cc-contract-addendum-meta">
                                                            <span><i class="bx bx-calendar"></i>{jdate("Y/m/d",$getData.convert_to_contract)}</span>
                                                            <span><i class="bx bx-user"></i> ثبت اولیه قرارداد توسط {$getData.expert.full_name}</span>
                                                        </div>

                                                        <p class="cc-contract-addendum-description">
                                                            تبدیل پیش‌فاکتور {$getData.proformaInvoice.invoice_number}به
                                                            قرارداد و ثبت اطلاعات اولیه.
                                                        </p>

                                                        <div class="cc-contract-addendum-footer">
                                                            <span><i class="bx bx-file-blank"></i> سند قرارداد اصلی</span>
                                                            <button type="button" class="cc-contract-detail-btn">
                                                                مشاهده قرارداد <i class="bx bx-left-arrow-alt"></i>
                                                            </button>
                                                        </div>
                                                    </div>
                                                </div>

                                            </div>
                                        </div>
                                        <div class="cc-contract-tab-pane mt-5" id="cc-tab-products" role="tabpanel">
                                            <div class="cc-contract-section-heading">
                                                <div>
                                                    <h5><i class="bx bx-package"></i> محصولات و خدمات قرارداد</h5>
                                                    <p>فهرست اقلام ثبت‌شده در آخرین نسخه قرارداد</p>
                                                </div>
                                            </div>
                                            <div class="cc-contract-table-wrapper">
                                                <table class="cc-contract-table text-center">
                                                    <thead>
                                                    <tr>
                                                        <th class="border">ردیف</th>
                                                        <th class="border">محصول</th>
                                                        <th class="border">مقدار</th>
                                                        <th class="border">واحد</th>
                                                        <th class="border">قیمت واحد (ریال)</th>
                                                        <th class="border">تخفیف</th>
                                                        <th class="border">مجموع</th>
                                                    </tr>
                                                    </thead>
                                                    <tbody>
                                                    {foreach $getData.proformaInvoice.invoiceProduct as  $key=>$item}
                                                        <tr>
                                                            <td class="border">{$key+1}</td>
                                                            <td class="border">{$item.product.label}
                                                                - {$item.product.serial_number}</td>
                                                            <td class="border">{$numberNormalizer->floatNumberFormat($item.amount)}</td>
                                                            <td class="border">{$item.product.measurementUnit.label}</td>
                                                            <td class="border">{$numberNormalizer->floatNumberFormat($item.unit_price)}</td>
                                                            <td class="border">{$numberNormalizer->floatNumberFormat($item.discount_amount)}</td>
                                                            <td class="border">{$numberNormalizer->floatNumberFormat($item.sum_unit_price)}</td>
                                                        </tr>
                                                    {/foreach}
                                                    </tbody>
                                                </table>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <!-- Payments -->
                                {*                                <div class="cc-contract-info-card cc-contract-payments-card">*}
                                {*                                    <div class="cc-contract-info-heading">*}
                                {*                                        <i class="bx bx-wallet"></i>*}
                                {*                                        <h5>آخرین پرداخت‌های قرارداد</h5>*}
                                {*                                        <button type="button" class="cc-contract-detail-btn">*}
                                {*                                            مشاهده همه پرداخت‌ها*}
                                {*                                            <i class="bx bx-left-arrow-alt"></i>*}
                                {*                                        </button>*}
                                {*                                    </div>*}

                                {*                                    <div class="cc-contract-table-wrapper">*}
                                {*                                        <table class="cc-contract-table">*}
                                {*                                            <thead>*}
                                {*                                            <tr>*}
                                {*                                                <th>ردیف</th>*}
                                {*                                                <th>تاریخ پرداخت</th>*}
                                {*                                                <th>مبلغ</th>*}
                                {*                                                <th>شماره پیگیری</th>*}
                                {*                                                <th>وضعیت</th>*}
                                {*                                                <th>عملیات</th>*}
                                {*                                            </tr>*}
                                {*                                            </thead>*}
                                {*                                            <tbody>*}
                                {*                                            <tr>*}
                                {*                                                <td>۱</td>*}
                                {*                                                <td>۱۴۰۵/۰۹/۲۰</td>*}
                                {*                                                <td>۲,۰۰۰,۰۰۰,۰۰۰ ریال</td>*}
                                {*                                                <td>۱۲۵۸۹۶۳۲</td>*}
                                {*                                                <td><span class="cc-contract-payment-status approved">تأیید شده</span>*}
                                {*                                                </td>*}
                                {*                                                <td>*}
                                {*                                                    <button type="button" class="cc-contract-table-action">مشاهده*}
                                {*                                                    </button>*}
                                {*                                                </td>*}
                                {*                                            </tr>*}
                                {*                                            <tr>*}
                                {*                                                <td>۲</td>*}
                                {*                                                <td>۱۴۰۵/۰۹/۱۵</td>*}
                                {*                                                <td>۱,۰۰۰,۰۰۰,۰۰۰ ریال</td>*}
                                {*                                                <td>۱۲۵۸۹۶۴۵</td>*}
                                {*                                                <td>*}
                                {*                                                    <span class="cc-contract-payment-status pending">در انتظار تأیید</span>*}
                                {*                                                </td>*}
                                {*                                                <td>*}
                                {*                                                    <button type="button" class="cc-contract-table-action">مشاهده*}
                                {*                                                    </button>*}
                                {*                                                </td>*}
                                {*                                            </tr>*}
                                {*                                            <tr>*}
                                {*                                                <td>۳</td>*}
                                {*                                                <td>۱۴۰۵/۰۹/۰۱</td>*}
                                {*                                                <td>۳,۰۰۰,۰۰۰,۰۰۰ ریال</td>*}
                                {*                                                <td>۱۲۵۸۹۶۷۸</td>*}
                                {*                                                <td><span class="cc-contract-payment-status approved">تأیید شده</span>*}
                                {*                                                </td>*}
                                {*                                                <td>*}
                                {*                                                    <button type="button" class="cc-contract-table-action">مشاهده*}
                                {*                                                    </button>*}
                                {*                                                </td>*}
                                {*                                            </tr>*}
                                {*                                            </tbody>*}
                                {*                                        </table>*}
                                {*                                    </div>*}
                                {*                                </div>*}
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>


{include 'sections/footer.tpl'}