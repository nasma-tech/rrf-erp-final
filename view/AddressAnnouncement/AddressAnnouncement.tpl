{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<div class="app-content content">
    <div class="content-overlay"></div>
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="card shadow">
                    <div class="card-header">
                        <h4 class="card-title">{$pluralName}</h4>
                        <div class="heading-elements">
                            {$buttonHelper->reloadButton()}
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-12">
                <div class="erp-dispatch-panel">

                    <!-- Panel Header -->
                    <div class="erp-dispatch-heading">
                        <div class="erp-dispatch-heading-info">
                            <div class="erp-dispatch-heading-icon">
                                <i class="bx bx-package"></i>
                            </div>
                            <div>
                                <div class="erp-dispatch-heading-title">مدیریت اعلام آدرس</div>
                                <div class="erp-dispatch-heading-subtitle">
                                    بررسی و پیگیری وضعیت اعلام آدرس
                                </div>
                            </div>
                        </div>

                        <div class="erp-dispatch-heading-label">
                            <i class="bx bx-list-check"></i>
                            گزارش عملیات
                        </div>
                    </div>

                    <!-- Status Tabs -->
                    <div class="erp-dispatch-navigation">
                        <ul class="nav nav-tabs" id="myTab" role="tablist">

                            <!-- Waiting -->
                            <li class="nav-item">
                                <a class="nav-link active"
                                   id="home-tab-fill"
                                   data-toggle="tab"
                                   href="#home-fill"
                                   role="tab"
                                   aria-controls="home-fill"
                                   aria-selected="true">
                                        <span class="dispatch-tab-icon">
                                            <i class="bx bx-time-five"></i>
                                        </span>
                                    <span class="dispatch-tab-info">
                                        <span class="dispatch-tab-title">اعلام آدرس نشده</span>
                                        <span class="dispatch-tab-description">
                                            در انتظار انجام عملیات خروج
                                        </span>
                                    </span>

                                    <span class="dispatch-tab-count">
                                        {$unannouncedAddress->count()} رکورد
                                    </span>
                                </a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link"
                                   id="profile-tab-fill"
                                   data-toggle="tab"
                                   href="#profile-fill"
                                   role="tab"
                                   aria-controls="profile-fill"
                                   aria-selected="false">
                                    <span class="dispatch-tab-icon">
                                        <i class="bx bx-package"></i>
                                    </span>
                                    <span class="dispatch-tab-info">
                                        <span class="dispatch-tab-title">اعلام آدرس شده</span>
                                        <span class="dispatch-tab-description">
                                            محصولات دارای خروج ثبت شده
                                        </span>
                                    </span>
                                    <span class="dispatch-tab-count">
                                        {$addressAnnounced->count()} رکورد
                                    </span>
                                </a>
                            </li>

                        </ul>
                    </div>

                    <div class="tab-content erp-dispatch-content">
                        <div class="tab-pane active"
                             id="home-fill"
                             role="tabpanel"
                             aria-labelledby="home-tab-fill">

                            <div class="erp-table-toolbar">
                                <div class="erp-table-title">
                                    <span class="erp-table-title-indicator"></span>
                                    <span>لیست محصولات خارج نشده</span>
                                    <span class="erp-table-total">
                                        {$unannouncedAddress->count()} رکورد
                                    </span>
                                </div>
                            </div>

                            <div class="table-responsive erp-dispatch-table-wrapper">
                                <table class="table erp-dispatch-table text-center">
                                    <thead>
                                    <tr>
                                        <th class="erp-col-index">#</th>
                                        <th>شماره قرارداد</th>
                                        <th>خریدار</th>
                                        <th>برند</th>
                                        <th>کارشناس فروش</th>
                                        <th>تاریخ اعلام خروج</th>
                                        <th>ساعت اعلام خروج</th>
                                        <th>وضعیت</th>
                                        <th class="erp-col-actions">عملیات</th>
                                    </tr>
                                    </thead>

                                    <tbody>
                                    {foreach $unannouncedAddress as $key=>$item}
                                        <tr>
                                            <td>
                                                <span class="erp-row-number">
                                                    {$key+1}
                                                </span>
                                            </td>
                                            <td>
                                                <span class="erp-contract-number">
                                                    <i class="bx bx-file"></i>
                                                    {$item.proformaInvoice.invoice_number}
                                                </span>
                                            </td>
                                            <td>
                                                <span class="erp-table-primary-text">
                                                    {$item.proformaInvoice.contact.contactFullName}
                                                </span>
                                            </td>
                                            <td>
                                                <span class="erp-table-brand">
                                                    {$item.proformaInvoice.brand.label}
                                                </span>
                                            </td>
                                            <td>
                                                <span class="erp-table-secondary-text">
                                                    <i class="bx bx-user-circle"></i>
                                                    {$item.proformaInvoice.expert.full_name}
                                                </span>
                                            </td>
                                            <td>
                                                <span class="erp-table-date">
                                                    <i class="bx bx-calendar"></i>
                                                    {$item.actionCreatedDate}
                                                </span>
                                            </td>
                                            <td>
                                                <span class="erp-table-time">
                                                    <i class="bx bx-time-five"></i>
                                                    {$item.actionCreatedTime}
                                                </span>
                                            </td>
                                            <td>
                                                {if $item.status == 0}
                                                    <span class="erp-status-badge erp-status-warning">
                                                        <span class="erp-status-dot"></span>
                                                            در انتظار تایید
                                                        </span>
                                                {elseif $item.status == 1}
                                                    <span class="erp-status-badge erp-status-success">
                                                        <span class="erp-status-dot"></span>
                                                            تایید شده
                                                        </span>
                                                {/if}
                                            </td>
                                            <td>
                                                <div class="dropdown erp-table-dropdown">

                                                    <button type="button"
                                                            class="erp-action-trigger"
                                                            data-toggle="dropdown"
                                                            aria-haspopup="true"
                                                            aria-expanded="false">
                                                        <i class="bx bx-dots-vertical-rounded"></i>
                                                    </button>

                                                    <div class="dropdown-menu dropdown-menu-right erp-action-menu">

                                                        <a class="dropdown-item" href="#">
                                                            <i class="bx bx-show"></i>
                                                            مشاهده جزئیات
                                                        </a>

                                                        <div class="dropdown-divider"></div>

                                                        <a class="dropdown-item"
                                                           target="_blank"
                                                           href="/ProformaInvoice/process/{$item.proforma_invoice_id}">
                                                            <i class="bx bx-git-branch"></i>
                                                            مشاهده فرایند
                                                        </a>

                                                    </div>
                                                </div>
                                            </td>

                                        </tr>
                                        {foreachelse}
                                        <tr>
                                            <td colspan="9">
                                                <div class="erp-empty-state">
                                                    <div class="erp-empty-icon">
                                                        <i class="bx bx-package"></i>
                                                    </div>
                                                    <div class="erp-empty-title">
                                                        محصولی در انتظار خروج وجود ندارد
                                                    </div>
                                                    <div class="erp-empty-description">
                                                        در حال حاضر هیچ رکوردی برای نمایش ثبت نشده است.
                                                    </div>
                                                </div>
                                            </td>
                                        </tr>
                                    {/foreach}
                                    </tbody>

                                </table>
                            </div>

                        </div>


                        <!-- Exited -->
                        <div class="tab-pane"
                             id="profile-fill"
                             role="tabpanel"
                             aria-labelledby="profile-tab-fill">

                            <div class="erp-table-toolbar">
                                <div class="erp-table-title">
                                    <span class="erp-table-title-indicator"></span>
                                    <span>لیست محصولات خارج شده</span>
                                    <span class="erp-table-total">
                            {$addressAnnounced->count()} رکورد
                        </span>
                                </div>
                            </div>

                            <div class="table-responsive erp-dispatch-table-wrapper">
                                <table class="table erp-dispatch-table text-center">

                                    <thead>
                                    <tr>
                                        <th class="erp-col-index">#</th>
                                        <th>شماره قرارداد</th>
                                        <th>خریدار</th>
                                        <th>برند</th>
                                        <th>کارشناس فروش</th>
                                        <th>تاریخ اعلام خروج</th>
                                        <th>ساعت اعلام خروج</th>
                                        <th>تاریخ اعلام آدرس</th>
                                        <th>ساعت اعلام آدرس</th>
                                        <th>وضعیت</th>
                                        <th class="erp-col-actions">عملیات</th>
                                    </tr>
                                    </thead>

                                    <tbody>
                                    {foreach $addressAnnounced as $key=>$item}
                                        <tr>
                                            <td>
                                               <span class="erp-row-number">
                                                   {$key+1}
                                               </span>
                                            </td>

                                            <td>
                                                <span class="erp-contract-number">
                                                    <i class="bx bx-file"></i>
                                                    {$item.productPartExit.proformaInvoice.invoice_number}
                                                </span>
                                            </td>

                                            <td>
                                               <span class="erp-table-primary-text">
                                                   {$item.productPartExit.proformaInvoice.contact.contactFullName}
                                               </span>
                                            </td>

                                            <td>
                                                <span class="erp-table-brand">
                                                    {$item.productPartExit.proformaInvoice.brand.label}
                                                </span>
                                            </td>

                                            <td>
                                                <span class="erp-table-secondary-text">
                                                    <i class="bx bx-user-circle"></i>
                                                    {$item.productPartExit.proformaInvoice.expert.full_name}
                                                </span>
                                            </td>

                                            <td>
                                                 <span class="erp-table-date">
                                                     <i class="bx bx-calendar"></i>
                                                     {$item.productPartExit.actionCreatedDate}
                                                 </span>
                                            </td>

                                            <td>
                                                <span class="erp-table-time">
                                                    <i class="bx bx-time-five"></i>
                                                    {$item.productPartExit.actionCreatedTime}
                                                </span>
                                            </td>

                                            <td>
                                                 <span class="erp-table-date">
                                                     <i class="bx bx-calendar-check"></i>
                                                     {$item.actionCreatedDate}
                                                 </span>
                                            </td>

                                            <td>
                                                 <span class="erp-table-time">
                                                     <i class="bx bx-time-five"></i>
                                                     {$item.actionCreatedTime}
                                                 </span>
                                            </td>

                                            <td>
                                                {if $item.exit_status == 0}
                                                    <span class="erp-status-badge erp-status-warning">
                                                        <span class="erp-status-dot"></span>
                                                                                در انتظار تایید
                                                    </span>
                                                {elseif $item.exit_status == 1}
                                                    <span class="erp-status-badge erp-status-success">
                                                        <span class="erp-status-dot"></span>
                                                                                تایید شده
                                                    </span>
                                                {/if}
                                            </td>

                                            <td>
                                                <div class="dropdown erp-table-dropdown">

                                                    <button type="button"
                                                            class="erp-action-trigger"
                                                            data-toggle="dropdown"
                                                            aria-haspopup="true"
                                                            aria-expanded="false">
                                                        <i class="bx bx-dots-vertical-rounded"></i>
                                                    </button>

                                                    <div class="dropdown-menu dropdown-menu-right erp-action-menu">

                                                        <a class="dropdown-item" href="#">
                                                            <i class="bx bx-show"></i>
                                                            مشاهده جزئیات
                                                        </a>

                                                        <div class="dropdown-divider"></div>

                                                        <a class="dropdown-item"
                                                           target="_blank"
                                                           href="/ProformaInvoice/process/{$item.productPartExit.proforma_invoice_id}">
                                                            <i class="bx bx-git-branch"></i>
                                                            مشاهده فرایند
                                                        </a>

                                                    </div>
                                                </div>
                                            </td>

                                        </tr>
                                        {foreachelse}
                                        <tr>
                                            <td colspan="11">
                                                <div class="erp-empty-state">
                                                    <div class="erp-empty-icon">
                                                        <i class="bx bx-package"></i>
                                                    </div>
                                                    <div class="erp-empty-title">
                                                        هنوز محصولی خارج نشده است
                                                    </div>
                                                    <div class="erp-empty-description">
                                                        اطلاعاتی برای نمایش در این بخش وجود ندارد.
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
        </div>
    </div>
</div>


{include 'sections/footer.tpl'}