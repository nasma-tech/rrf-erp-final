{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}


<div class="app-content content cc-dashboard">
    <div class="content-overlay"></div>
    <div class="content-wrapper">
        <div class="row">

            <!-- Profile -->
            <div class="col-lg-4 col-md-5">
                <div class="card shadow h-100 cc-dashboard-profile">
                    <div class="cc-dashboard-profile-header"></div>
                    <div class="cc-dashboard-profile-body">
                        <div class="cc-dashboard-avatar">
                            <img src="{$userHelper->getUserImage($smarty.session.userId)}"
                                 alt="تصویر کاربر">
                        </div>

                        <h4 class="cc-dashboard-profile-name">
                            {$user->full_name}
                        </h4>

                        <div class="cc-dashboard-profile-role">
                            <i class="bx bx-shield-quarter align-middle"></i>
                            {((isset($smarty.session.roleTitle)) ? $smarty.session.roleTitle : 'کاربر سیستم')}
                        </div>

                        <div class="cc-dashboard-profile-stats">

                            <div class="cc-dashboard-profile-stat">
                                <i class="bx bx-camera"></i>
                                <strong>0</strong>
                                <span>تصاویر</span>
                            </div>

                            <div class="cc-dashboard-profile-stat">
                                <i class="bx bx-heart"></i>
                                <strong>0</strong>
                                <span>علاقه‌مندی‌ها</span>
                            </div>

                            <div class="cc-dashboard-profile-stat">
                                <i class="bx bx-user"></i>
                                <strong>0</strong>
                                <span>ارتباطات</span>
                            </div>

                        </div>
                    </div>

                </div>
            </div>

            <!-- Cartable -->
            <div class="col-lg-8 col-md-7 pl-md-0">
                <div class="card shadow-sm h-100 cc-dashboard-cartable">

                    <div class="cc-dashboard-cartable-header">

                        <div class="cc-dashboard-section-title">
                            <i class="bx bx-layer"></i>
                            <span>کارتابل و درخواست‌های من</span>
                        </div>
                        <ul class="nav nav-tabs cc-dashboard-tabs" role="tablist">
                            {foreach $tabData as $tabItem}
                                {if $tabItem['condition']}
                                    <li class="nav-item">
                                        <a class="nav-link {(($tabItem['isActive']) ? 'active' : '')}"
                                           id="{$tabItem['englishTitle']}-tab"
                                           data-toggle="tab"
                                           href="#{$tabItem['englishTitle']}"
                                           aria-controls="{$tabItem['englishTitle']}"
                                           role="tab"
                                           aria-selected="{(($tabItem['isActive']) ? 'true' : 'false')}">

                                            <i class="bx {$tabItem['tabIcon']}"></i>

                                            <span>{$tabItem['persianTitle']}</span>

                                            <span class="cc-dashboard-tab-count">
                                                {count($tabItem['data'])}
                                            </span>
                                        </a>
                                    </li>
                                {/if}
                            {/foreach}
                        </ul>

                    </div>

                    <div class="card-body p-0">
                        <div class="tab-content" style="height: 400px;overflow-y: auto">
                            {foreach $tabData as $tabItem}
                                {if $tabItem['condition']}
                                    <div class="tab-pane fade {(($tabItem['isActive']) ? 'show active' : '')}"
                                         id="{$tabItem['englishTitle']}"
                                         aria-labelledby="{$tabItem['englishTitle']}-tab"
                                         role="tabpanel">
                                        <div class="cc-dashboard-table-wrapper">
                                            <div class="table-responsive">
                                                <table class="table cc-dashboard-table">

                                                    <thead>
                                                    <tr>
                                                        {foreach $tabItem['tabHeaders'] as $tabHeader}
                                                            <th class="text-center">
                                                                {$tabHeader}
                                                            </th>
                                                        {/foreach}
                                                    </tr>
                                                    </thead>

                                                    <tbody>
                                                    {foreach $tabItem['data'] as $cartableItem}
                                                        <tr class="text-center {$labelColorData[$cartableItem['statusData']['code']]}">

                                                            <td>
                                                                {$cartableItem['cartableData']['persianTitle']}
                                                            </td>

                                                            <td>
                                                                {(($cartableItem['reference']) ? $cartableItem['reference'] : '-')}
                                                            </td>

                                                            <td>
                                                                {$cartableItem['statusData']['title']}
                                                            </td>

                                                            <td>
                                                                {$cartableItem['requesterData']['userFullName']}
                                                            </td>

                                                            <td>
                                                                {$cartableItem['senderData']['userFullName']}
                                                            </td>

                                                            <td>
                                                                {$cartableItem['dateSend']}
                                                            </td>

                                                            <td>
                                                                {$cartableItem['timeSend']}
                                                            </td>

                                                            <td>
                                                                <a class="btn btn-primary cc-dashboard-view-btn"
                                                                   href="{$cartableItem['viewAddress']}"
                                                                   title="مشاهده درخواست">
                                                                    <i class="bx bx-show align-bottom"></i>
                                                                </a>
                                                            </td>

                                                        </tr>
                                                        {foreachelse}
                                                        <tr>
                                                            <td colspan="{count($tabItem['tabHeaders'])}"
                                                                class="cc-dashboard-empty">
                                                                <i class="bx bx-inbox"></i>
                                                                <span>درخواستی برای نمایش وجود ندارد.</span>
                                                            </td>
                                                        </tr>
                                                    {/foreach}
                                                    </tbody>

                                                </table>
                                            </div>
                                        </div>

                                    </div>
                                {/if}
                            {/foreach}
                        </div>
                    </div>

                </div>
            </div>
        </div>

        {if $smarty.session.roleId|in_array:$allowShowDashboardRoles}
            <!-- Sales Statistics -->
            <div class="row cc-dashboard-sales" style="margin-top: 3px">

                <div class="col-md-12">
                    <div class="sales-funnel-card shadow">
                        <div class="sales-funnel-header">
                            <div class="sales-funnel-title">
                                <i class="bx bx-git-branch"></i>
                                <span>نرخ تبدیل قیف فروش</span>
                            </div>

                            <span class="sales-funnel-period">
                ماه جاری
            </span>
                        </div>

                        <div class="sales-funnel-steps">

                            <div class="sales-funnel-step">
                                <div class="sales-funnel-icon funnel-blue">
                                    <i class="bx bx-phone-call"></i>
                                </div>
                                <div class="sales-funnel-label">تعداد پیگیری</div>
                                <div class="sales-funnel-count">{$dashboardStats['SalesFunnel']['followUpCount']}</div>
                                <div class="sales-funnel-description">مرحله اول</div>
                            </div>

                            <div class="sales-funnel-arrow">
                                <div class="sales-funnel-rate">{(($dashboardStats['SalesFunnel']['followUpCount']) ? number_format(($dashboardStats['SalesFunnel']['proposalCount'] / $dashboardStats['SalesFunnel']['followUpCount'])*100) : '0')}
                                    %
                                </div>
                                <i class="bx bx-left-arrow-alt"></i>
                            </div>

                            <div class="sales-funnel-step">
                                <div class="sales-funnel-icon funnel-purple">
                                    <i class="bx bx-file"></i>
                                </div>
                                <div class="sales-funnel-label">پیشنهاد قیمت</div>
                                <div class="sales-funnel-count">{$dashboardStats['SalesFunnel']['proposalCount']}</div>
                                <div class="sales-funnel-description">تبدیل از پیگیری</div>
                            </div>

                            <div class="sales-funnel-arrow">
                                <div class="sales-funnel-rate">{(($dashboardStats['SalesFunnel']['proposalCount'] > 0) ? number_format(($dashboardStats['SalesFunnel']['proformaCount'] / $dashboardStats['SalesFunnel']['proposalCount']) * 100) : '0')}
                                    %
                                </div>
                                <i class="bx bx-left-arrow-alt"></i>
                            </div>

                            <div class="sales-funnel-step">
                                <div class="sales-funnel-icon funnel-orange">
                                    <i class="bx bx-receipt"></i>
                                </div>
                                <div class="sales-funnel-label">پیش‌فاکتور</div>
                                <div class="sales-funnel-count">{$dashboardStats['SalesFunnel']['proformaCount']}</div>
                                <div class="sales-funnel-description">تبدیل از پیشنهاد</div>
                            </div>

                            <div class="sales-funnel-arrow">
                                <div class="sales-funnel-rate">{(($dashboardStats['SalesFunnel']['proformaCount']) ? number_format(($dashboardStats['SalesFunnel']['contractCount'] / $dashboardStats['SalesFunnel']['proformaCount'])*100) : '0')}
                                    %
                                </div>
                                <i class="bx bx-left-arrow-alt"></i>
                            </div>

                            <div class="sales-funnel-step">
                                <div class="sales-funnel-icon funnel-green">
                                    <i class="bx bx-check-circle"></i>
                                </div>
                                <div class="sales-funnel-label">قرارداد</div>
                                <div class="sales-funnel-count">{$dashboardStats['SalesFunnel']['contractCount']}</div>
                                <div class="sales-funnel-description">تبدیل از پیش‌فاکتور</div>
                            </div>

                        </div>

                        <div class="sales-funnel-footer">

                            <div class="sales-funnel-total">
                                <div>
                                    <span>نرخ تبدیل کل قیف فروش</span>
                                    <small>از پیگیری تا عقد قرارداد</small>
                                </div>
                                <strong>{(($dashboardStats['SalesFunnel']['followUpCount']) ? number_format(($dashboardStats['SalesFunnel']['contractCount'] / $dashboardStats['SalesFunnel']['followUpCount'])*100) : '0')}
                                    %</strong>
                            </div>

                        </div>

                    </div>
                </div>

                <!-- Today -->
                <div class="col-md-12">
                    <div class="card shadow" style="margin-top: 3px">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="cc-dashboard-stats-heading">
                                    <div class="cc-dashboard-stats-heading-icon today">
                                        <i class="bx bx-calendar-check"></i>
                                    </div>
                                    <div>
                                        <h5>عملکرد امروز</h5>
                                        <p>خلاصه فعالیت‌های فروش در امروز</p>
                                    </div>
                                </div>
                                <div class="cc-dashboard-stats-grid">
                                    <div class="cc-dashboard-stat-card blue">
                                        <div class="cc-dashboard-stat-top">
                                            <span>پیشنهاد قیمت</span>
                                            <div class="cc-dashboard-stat-icon">
                                                <i class="bx bx-file"></i>
                                            </div>
                                        </div>
                                        <div class="cc-dashboard-stat-value">
                                            {$dashboardStats['today']['proposalCount']}
                                        </div>
                                        <div class="cc-dashboard-stat-footer">
                                            <span>تعداد ثبت‌شده امروز</span>
                                        </div>
                                    </div>

                                    <div class="cc-dashboard-stat-card purple">
                                        <div class="cc-dashboard-stat-top">
                                            <span>پیش‌فاکتور</span>
                                            <div class="cc-dashboard-stat-icon">
                                                <i class="bx bx-receipt"></i>
                                            </div>
                                        </div>
                                        <div class="cc-dashboard-stat-value">
                                            {$dashboardStats['today']['proformaCount']}
                                        </div>
                                        <div class="cc-dashboard-stat-footer">
                                            <span>تعداد ثبت‌شده امروز</span>
                                        </div>
                                    </div>

                                    <div class="cc-dashboard-stat-card green">
                                        <div class="cc-dashboard-stat-top">
                                            <span>قرارداد</span>
                                            <div class="cc-dashboard-stat-icon">
                                                <i class="bx bx-file-blank"></i>
                                            </div>
                                        </div>
                                        <div class="cc-dashboard-stat-value">
                                            {$dashboardStats['today']['contractCount']}
                                        </div>
                                        <div class="cc-dashboard-stat-footer">
                                            <span>تعداد ثبت‌شده امروز</span>
                                        </div>
                                    </div>

                                    <div class="cc-dashboard-stat-card orange">
                                        <div class="cc-dashboard-stat-top">
                                            <span>مبلغ پیش‌فاکتورها</span>
                                            <div class="cc-dashboard-stat-icon">
                                                <i class="bx bx-wallet"></i>
                                            </div>
                                        </div>
                                        <div class="cc-dashboard-stat-value amount">
                                            {$dashboardStats['today']['proformaAmount']}
                                        </div>
                                        <div class="cc-dashboard-stat-footer">
                                            <span>مجموع مبلغ امروز</span>
                                        </div>
                                    </div>

                                    <div class="cc-dashboard-stat-card teal">
                                        <div class="cc-dashboard-stat-top">
                                            <span>مبلغ قراردادها</span>
                                            <div class="cc-dashboard-stat-icon">
                                                <i class="bx bx-money"></i>
                                            </div>
                                        </div>
                                        <div class="cc-dashboard-stat-value amount">
                                            {$dashboardStats['today']['contractAmount']}
                                        </div>
                                        <div class="cc-dashboard-stat-footer">
                                            <span>مجموع مبلغ امروز</span>
                                        </div>
                                    </div>

                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Monthly -->
                <div class="col-md-12" style="margin-top: 3px">
                    <div class="card shadow">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="cc-dashboard-stats-heading">
                                    <div class="cc-dashboard-stats-heading-icon month">
                                        <i class="bx bx-calendar"></i>
                                    </div>
                                    <div>
                                        <h5>عملکرد ماه جاری</h5>
                                        <p>خلاصه فعالیت‌های فروش در ماه جاری</p>
                                    </div>
                                </div>
                                <div class="cc-dashboard-stats-grid">

                                    <div class="cc-dashboard-stat-card blue">
                                        <div class="cc-dashboard-stat-top">
                                            <span>پیشنهاد قیمت</span>
                                            <div class="cc-dashboard-stat-icon">
                                                <i class="bx bx-file"></i>
                                            </div>
                                        </div>
                                        <div class="cc-dashboard-stat-value">
                                            {$dashboardStats['month']['proposalCount']}
                                        </div>
                                        <div class="cc-dashboard-stat-footer">
                                            <span>تعداد ثبت‌شده ماه جاری</span>
                                        </div>
                                    </div>

                                    <div class="cc-dashboard-stat-card purple">
                                        <div class="cc-dashboard-stat-top">
                                            <span>پیش‌فاکتور</span>
                                            <div class="cc-dashboard-stat-icon">
                                                <i class="bx bx-receipt"></i>
                                            </div>
                                        </div>
                                        <div class="cc-dashboard-stat-value">
                                            {$dashboardStats['month']['proformaCount']}
                                        </div>
                                        <div class="cc-dashboard-stat-footer">
                                            <span>تعداد ثبت‌شده ماه جاری</span>
                                        </div>
                                    </div>

                                    <div class="cc-dashboard-stat-card green">
                                        <div class="cc-dashboard-stat-top">
                                            <span>قرارداد</span>
                                            <div class="cc-dashboard-stat-icon">
                                                <i class="bx bx-file-blank"></i>
                                            </div>
                                        </div>
                                        <div class="cc-dashboard-stat-value">
                                            {$dashboardStats['month']['contractCount']}
                                        </div>
                                        <div class="cc-dashboard-stat-footer">
                                            <span>تعداد ثبت‌شده ماه جاری</span>
                                        </div>
                                    </div>

                                    <div class="cc-dashboard-stat-card orange">
                                        <div class="cc-dashboard-stat-top">
                                            <span>مبلغ پیش‌فاکتورها</span>
                                            <div class="cc-dashboard-stat-icon">
                                                <i class="bx bx-wallet"></i>
                                            </div>
                                        </div>
                                        <div class="cc-dashboard-stat-value amount">
                                            {$dashboardStats['month']['proformaAmount']}
                                        </div>
                                        <div class="cc-dashboard-stat-footer">
                                            <span>مجموع مبلغ ماه جاری</span>
                                        </div>
                                    </div>

                                    <div class="cc-dashboard-stat-card teal">
                                        <div class="cc-dashboard-stat-top">
                                            <span>مبلغ قراردادها</span>
                                            <div class="cc-dashboard-stat-icon">
                                                <i class="bx bx-money"></i>
                                            </div>
                                        </div>
                                        <div class="cc-dashboard-stat-value amount">
                                            {$dashboardStats['month']['contractAmount']}
                                        </div>
                                        <div class="cc-dashboard-stat-footer">
                                            <span>مجموع مبلغ ماه جاری</span>
                                        </div>
                                    </div>

                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-md-6">
                    <div class="cc-sales-alert-card shadow" style="margin-top: 3px">
                        <div class="cc-sales-alert-header">
                            <div class="cc-sales-alert-heading">
                                <div class="cc-sales-alert-main-icon">
                                    <i class="bx bx-bell"></i>
                                </div>

                                <div>
                                    <h5>هشدارهای فروش</h5>
                                    <span>فرصت‌هایی که نیاز به اقدام دارند</span>
                                </div>
                            </div>
                        </div>

                        <div class="cc-sales-alert-list">
                            <div class="cc-sales-alert-item warning">
                                <div class="cc-sales-alert-icon">
                                    <i class="bx bx-calendar-alt"></i>
                                </div>

                                <div class="cc-sales-alert-content">
                                    <strong>پیش‌فاکتورهای نزدیک به انقضا</strong>
                                    <span>در آستانه پایان اعتبار</span>
                                </div>

                                <div class="cc-sales-alert-action">
                                    <strong>{$dashboardStats['alarms']['invoiceValidityCount']} مورد</strong>
                                    <a href="#">مشاهده</a>
                                </div>
                            </div>

                            <div class="cc-sales-alert-item danger">
                                <div class="cc-sales-alert-icon">
                                    <i class="bx bx-user-x"></i>
                                </div>

                                <div class="cc-sales-alert-content">
                                    <strong>مشتریان بدون پیگیری</strong>
                                    <span>بدون فعالیت در چند روز اخیر</span>
                                </div>

                                <div class="cc-sales-alert-action">
                                    <strong>{$dashboardStats['alarms']['contactFollowUpCount']} مورد</strong>
                                    <a href="#">مشاهده</a>
                                </div>
                            </div>

                            <div class="cc-sales-alert-item purple">
                                <div class="cc-sales-alert-icon">
                                    <i class="bx bx-file"></i>
                                </div>

                                <div class="cc-sales-alert-content">
                                    <strong>پیشنهادهای بلاتکلیف</strong>
                                    <span>منتظر پاسخ مشتری</span>
                                </div>

                                <div class="cc-sales-alert-action">
                                    <strong>{$dashboardStats['alarms']['priceSuggestionUndecidedCount']} مورد</strong>
                                    <a href="#">مشاهده</a>
                                </div>
                            </div>

                            <div class="cc-sales-alert-item danger">
                                <div class="cc-sales-alert-icon">
                                    <i class="bx bxs-alarm"></i>
                                </div>

                                <div class="cc-sales-alert-content">
                                    <strong>پیگیری‌های عقب‌افتاده</strong>
                                    <span>موعد پیگیری گذشته است</span>
                                </div>

                                <div class="cc-sales-alert-action">
                                    <strong>{$dashboardStats['alarms']['overdueFollowUpsCount']} مورد</strong>
                                    <a href="#">مشاهده</a>
                                </div>
                            </div>
                        </div>
                        <div class="cc-sales-alert-footer">
                        <span>
                            <i class="bx bx-refresh"></i>
                            آخرین به‌روزرسانی: {jdate("Y/m/d")}
                        </span>
                            <a href="/SalesAlerts">
                                مشاهده همه هشدارها
                                <i class="bx bx-left-arrow-alt"></i>
                            </a>
                        </div>

                    </div>
                </div>
                <div class="col-md-6 pl-md-0">

                    <div class="erp-overdue" style="margin-top: 3px">

                        <div class="erp-overdue-header">
                            <div class="erp-overdue-heading">
                                <div class="erp-overdue-icon">
                                    <i class="bx bx-calendar-event"></i>
                                </div>
                                <div>
                                    <h5>چک‌های سررسید گذشته</h5>
                                    <span>چک‌های نیازمند پیگیری و تعیین وضعیت</span>
                                </div>
                            </div>

                            <span class="erp-overdue-status">
                            <span class="erp-overdue-status-dot"></span>
                                نیازمند اقدام
                            </span>
                        </div>

                        <div class="erp-overdue-summary">
                            <div class="erp-overdue-stat">
                                <div class="erp-overdue-stat-label">
                                    <i class="bx bx-file"></i>
                                    تعداد چک‌های معوق بدون وضعیت
                                </div>
                                <div class="erp-overdue-stat-value">
                                    {$dashboardStats['cheque']['overdueCount']}
                                    <small>فقره</small>
                                </div>
                            </div>

                            <div class="erp-overdue-stat erp-overdue-stat-amount">
                                <div class="erp-overdue-stat-label">
                                    <i class="bx bx-wallet"></i>
                                    مجموع مبلغ چک‌ها
                                </div>
                                <div class="erp-overdue-stat-value">
                                    {$dashboardStats['cheque']['overdueSumAmount']|default:0|number_format}
                                    <small>ریال</small>
                                </div>
                            </div>

                        </div>

                        <div class="erp-overdue-list-header">
                            <div>
                                <h6>آخرین چک‌های سررسید گذشته</h6>
                                <span>بر اساس بیشترین میزان تأخیر</span>
                            </div>
                            <span class="erp-overdue-count">{$dashboardStats['cheque']['overdueCount']} چک</span>
                        </div>

                        <div class="erp-overdue-items">
                            {foreach $dashboardStats['cheque']['overdueData']|default:[] as $item}
                                <a href="/ChequeManagement/viewIndex/{$item.id}" target="_blank"
                                   class="erp-overdue-item">
                                    <div class="erp-overdue-item-icon">
                                        <i class="bx bx-receipt"></i>
                                    </div>
                                    <div class="erp-overdue-item-info">
                                        <div class="erp-overdue-customer">
                                            {$item.paymentManagement.contact.contactFullName|default:'ثبت نشده'}
                                        </div>
                                        <div class="erp-overdue-meta">
                                            <span>شماره چک: {$item.cheque_number}</span>
                                            <span class="erp-overdue-separator"></span>
                                            <span class="erp-overdue-delay">
                                            <i class="bx bx-time-five"></i>
                                                {floor((strtotime('today') - $item.cheque_deposit_date) / 86400)} روز تأخیر
                                        </span>
                                        </div>
                                    </div>

                                    <div class="erp-overdue-item-amount">
                                        <strong>{$item.cheque_amount|default:0|number_format}</strong>
                                        <span>تومان</span>
                                    </div>

                                    <div class="erp-overdue-arrow">
                                        <i class="bx bx-chevron-left"></i>
                                    </div>

                                </a>
                            {/foreach}
                        </div>
                        <a href="/ChequeManagement/overdueList" target="_blank" class="erp-overdue-footer">
                            <span>
                                <i class="bx bx-list-ul"></i>
                                مشاهده تمام چک‌های سررسید گذشته
                            </span>
                            <i class="bx bx-left-arrow-alt"></i>
                        </a>
                    </div>

                </div>

                <div class="col-md-6">
                    <div class="cc-sales-alert-card shadow" style="margin-top: 3px">
                        <div class="cc-sales-alert-header">
                            <div class="cc-sales-alert-heading">
                                <div class="cc-sales-alert-main-icon">
                                    <i class="bx bx-git-branch"></i>
                                </div>
                                <div>
                                    <h5>نقاط توقف عملیات</h5>
                                    <span>قراردادهای متوقف‌شده در مراحل عملیاتی</span>
                                </div>
                            </div>
                        </div>
                        <div class="cc-sales-alert-list">
                            <div class="cc-sales-alert-item danger">
                                <div class="cc-sales-alert-icon">
                                    <i class="bx bx-package"></i>
                                </div>

                                <div class="cc-sales-alert-content">
                                    <strong>قراردادهای بدون تخصیص محصول</strong>
                                    <span>قرارداد ثبت شده ولی محصولی تخصیص داده نشده</span>
                                </div>

                                <div class="cc-sales-alert-action">
                                    <strong>{$dashboardStats['points']['noAllocation']} مورد</strong>
                                    <a href="/ProductPart/main" target="_blank">مشاهده</a>
                                </div>
                            </div>

                            <div class="cc-sales-alert-item warning">
                                <div class="cc-sales-alert-icon">
                                    <i class="bx bx-exit"></i>
                                </div>

                                <div class="cc-sales-alert-content">
                                    <strong>در انتظار اعلام خروج</strong>
                                    <span>تخصیص محصول انجام شده ولی اعلام خروج ثبت نشده</span>
                                </div>

                                <div class="cc-sales-alert-action">
                                    <strong>{$dashboardStats['points']['watingExit']} مورد</strong>
                                    <a href="/ProductExitParts/main" target="_blank">مشاهده</a>
                                </div>
                            </div>

                            <div class="cc-sales-alert-item purple">
                                <div class="cc-sales-alert-icon">
                                    <i class="bx bx-map-pin"></i>
                                </div>

                                <div class="cc-sales-alert-content">
                                    <strong>در انتظار اعلام آدرس</strong>
                                    <span>اعلام خروج ثبت شده ولی آدرسی تعیین نشده</span>
                                </div>

                                <div class="cc-sales-alert-action">
                                    <strong>{$dashboardStats['points']['watingAddress']} مورد</strong>
                                    <a href="/AddressAnnouncement/main" target="_blank">مشاهده</a>
                                </div>
                            </div>

                            <div class="cc-sales-alert-item danger">
                                <div class="cc-sales-alert-icon">
                                    <i class="bx bx-truck"></i>
                                </div>

                                <div class="cc-sales-alert-content">
                                    <strong>در انتظار خروج بار</strong>
                                    <span>آدرس ثبت شده ولی خروج بار انجام نشده</span>
                                </div>

                                <div class="cc-sales-alert-action">
                                    <strong>{$dashboardStats['points']['watingCargoExit']} مورد</strong>
                                    <a href="/CargoExit/main" target="_blank">مشاهده</a>
                                </div>
                            </div>
                        </div>
                        <div class="cc-sales-alert-footer">
                        <span>
                            <i class="bx bx-refresh"></i>
                            آخرین به‌روزرسانی: {jdate("Y/m/d")}
                        </span>
                        </div>
                    </div>
                </div>


                <div class="col-md-6 pl-md-0">
                    <div class="cc-sales-alert-card shadow" style="margin-top: 3px">

                        <div class="cc-sales-alert-header">
                            <div class="cc-sales-alert-heading">
                                <div class="cc-sales-alert-main-icon">
                                    <i class="bx bx-file"></i>
                                </div>

                                <div>
                                    <h5>آخرین قراردادها</h5>
                                    <span>آخرین قراردادهای واردشده به چرخه عملیات</span>
                                </div>
                            </div>

                            <span class="cc-sales-alert-total">
                             {$contracts->count()} قرارداد اخیر
                        </span>
                        </div>

                        <div class="cc-sales-alert-list cc-latest-contracts">
                            {foreach $contracts|default:[] as $item}
                                <div class="cc-latest-contract-item">
                                    <div class="cc-latest-contract-number">
                                        <i class="bx bx-file-blank"></i>
                                    </div>
                                    <div class="cc-latest-contract-info">
                                        <div class="cc-latest-contract-title">
                                            <strong>
                                                قرارداد شماره {$item.proformaInvoice.invoice_number}
                                                - {$item.proformaInvoice.company.company_name|default:$item.proformaInvoice.contact.contactFullName}
                                            </strong>
                                            <span>
                                            {$item.proformaInvoice.contact.full_name}
                                        </span>
                                        </div>
                                        <div class="cc-latest-contract-meta">
                                        <span>
                                            <i class="bx bx-calendar"></i>
                                            {$item.actionCreatedDate|default:'-' }
                                        </span>
                                            <span>
                                            <i class="bx bx-user"></i>
                                            {$item.proformaInvoice.expert.full_name|default:'-' }
                                        </span>
                                        </div>
                                    </div>
                                    <div class="cc-latest-contract-status">
                                    <span class="cc-latest-stage {$item.stage_color}">
                                        {$item.current_stage}
                                    </span>
                                        <a href="/SaleContracts/saleContractDetail/{$item.id}"
                                           target="_blank"
                                           title="مشاهده قرارداد">
                                            <i class="bx bx-left-arrow-alt"></i>
                                        </a>
                                    </div>
                                </div>
                                {foreachelse}
                                <div class="text-center p-4 text-muted">
                                    <i class="bx bx-folder-open" style="font-size: 30px"></i>
                                    <div>قراردادی برای نمایش وجود ندارد.</div>
                                </div>
                            {/foreach}
                        </div>
                        <div class="cc-sales-alert-footer">
                        <span>
                            <i class="bx bx-refresh"></i>
                            آخرین به‌روزرسانی: {jdate("Y/m/d")}
                        </span>
                            <a href="/SaleContracts/main" target="_blank">
                                مشاهده همه قراردادها
                                <i class="bx bx-left-arrow-alt"></i>
                            </a>
                        </div>

                    </div>
                </div>


            </div>
        {/if}
    </div>
</div>

{include 'sections/footer.tpl'}
