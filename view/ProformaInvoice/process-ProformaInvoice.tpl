{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}


<div class="app-content content proforma-detail">
    <div class="content-wrapper">

        {$flashMessageHelper->formCallBack()}

        <!-- PAGE HEADER -->
        <div class="card pd-page-header">
            <div class="pd-header-content">

                <!-- عنوان و شماره پیش‌فاکتور -->
                <div class="pd-header-title">

                    <div class="pd-header-icon">
                        <i class="bx bx-file"></i>
                    </div>

                    <div class="pd-header-text">
                        <h4>{$singleName}</h4>

                        <span class="pd-invoice-number">
                    <i class="bx bx-hash"></i>
                    {$getData->invoice_number}
                </span>
                    </div>

                </div>

                <!-- دکمه‌های عملیات -->
                <div class="pd-header-actions">
                    <div class="dropdown pd-process-dropdown">
                        <button class="btn btn-sm btn-primary dropdown-toggle"
                                type="button"
                                id="dropdownMenuButtonIcon"
                                data-toggle="dropdown"
                                aria-haspopup="true"
                                aria-expanded="false">

                            <i class="bx bx-slider-alt"></i>
                            <span>گزینه‌های فرایند</span>
                            <i class="bx bx-chevron-down pd-dropdown-arrow"></i>

                        </button>

                        <div class="dropdown-menu dropdown-menu-right pd-process-menu"
                             aria-labelledby="dropdownMenuButtonIcon">

                            <div class="pd-menu-header">
                                <i class="bx bx-cog"></i>
                                عملیات قابل انجام
                            </div>

                            {foreach $optionsConfig as $optionConfig}
                                {if $optionConfig['show']|default:null}
                                    {if !isset($optionConfig['type']) || $optionConfig['type'] == 'a'}
                                        <a href="{$optionConfig['href']|default:'#'}"
                                           target="{$optionConfig['target']|default:"_self"}"
                                           data-toggle="tooltip"
                                           id="option_{$optionConfig['name']}"
                                           data-original-title="{$optionConfig['description']}"
                                           class="dropdown-item">
                                            <i class="bx {$optionConfig['icon']|default:"bx-dots-vertical-rounded"}"></i>
                                            <span>{$optionConfig['title']}</span>
                                        </a>
                                    {elseif $optionConfig['type'] == 'button'}
                                        <button type="button"
                                                id="option_{$optionConfig['name']}"
                                                data-toggle="tooltip"
                                                data-original-title="{$optionConfig['description']}"
                                                class="dropdown-item">
                                            <i class="bx {$optionConfig['icon']|default:"bx-dots-vertical-rounded"}"></i>
                                            <span>{$optionConfig['title']}</span>
                                        </button>
                                    {/if}
                                {/if}
                            {/foreach}
                        </div>
                    </div>
                    <div class="pd-header-navigation">
                        {$buttonHelper->reloadAndBackButton()}
                    </div>
                </div>
            </div>
        </div>
        {if $getData.contract.contractStatus.status|default:'' == 'cancelContract'}
            <!-- CANCELLED CONTRACT -->
            <div class="card pd-card">
                <div class="card-body">

                    <div class="cc-contract-cancelled">

                        <div class="cc-contract-cancelled-icon">
                            <i class="bx bx-file-blank"></i>

                            <span class="cc-contract-cancelled-mark">
                                <i class="bx bx-x"></i>
                            </span>
                        </div>

                        <div class="cc-contract-cancelled-content">

                            <div class="cc-contract-cancelled-title">
                                <strong>این قرارداد لغو شده است</strong>

                                <span class="cc-contract-cancelled-badge">
                                    <i class="bx bx-x-circle"></i>
                                    لغو شده
                                </span>
                            </div>

                            <p>
                                این قرارداد به دلیل لغو شدن، از اعتبار خارج شده است و
                                <strong>
                                    امکان انجام هیچ‌گونه عملیات یا ویرایشی روی آن وجود ندارد.
                                </strong>
                            </p>

                        </div>

                        <div class="cc-contract-cancelled-lock">
                            <i class="bx bx-lock-alt"></i>
                            <span>دسترسی غیرفعال</span>
                        </div>

                    </div>

                </div>
            </div>
        {else}
            <div style="display:none">
                <input type="hidden" id="invoiceId" value="{$getData.id}">
                <input type="hidden" id="contactId" value="{$getData.contact_id}">
            </div>
            <!-- INFORMATION CARDS -->
            <div class="row">

                <!-- BRAND -->
                <div class="col-12 col-md-3">
                    <div class="card pd-card pd-brand-card">

                        <img class="p-1"
                             src="{(($brand) ? "/Storage/brands/{$brand->logo_address}" : "/public/images/logo/logo-side-menu.png")}"
                             alt="logo">

                    </div>
                </div>

                <!-- EXPERT -->
                <div class="col-12 col-md-3 pl-md-0">

                    <div class="card pd-card pd-info-card">
                        <div class="card-body">

                            <div class="pd-info-icon">
                                <i class="bx bx-support"></i>
                            </div>

                            <h6 class="pd-info-title">
                                مشخصات کارشناس
                            </h6>

                            <div class="pd-info-content">

                                <strong>{$expert->full_name}</strong>

                                |

                                {$saleTeam->team_title|default:'<span class="danger">بدون تیم</span>'}

                                <div>
                                    بازاریاب: -
                                </div>

                            </div>

                        </div>
                    </div>

                </div>

                <!-- CUSTOMER -->
                <div class="col-12 col-md-3 pl-md-0">

                    <div class="card pd-card pd-info-card">
                        <div class="card-body">

                            <div class="pd-info-icon">
                                <i class="bx bx-user-voice"></i>
                            </div>

                            <h6 class="pd-info-title">
                                اطلاعات مشتری
                            </h6>

                            <div class="pd-info-content">

                                <a target="_blank"
                                   href="/CustomerContactInformation/contactDetail/{$contact->id}">

                                    {$contact->contact_code}
                                    |
                                    {$contact->contactFullName}

                                </a>

                                <div>
                                    {$company->company_name|default:''}
                                </div>

                            </div>

                        </div>
                    </div>

                </div>

                <!-- INVOICE -->
                <div class="col-12 col-md-3 pl-md-0">

                    <div class="card pd-card pd-info-card">
                        <div class="card-body">

                            <div class="pd-info-icon">
                                <i class="bx bx-file"></i>
                            </div>

                            <h6 class="pd-info-title">
                                اطلاعات پیش‌فاکتور
                            </h6>

                            <div class="pd-info-content">

                                <div>
                                    تاریخ و ساعت صدور:
                                    <span dir="ltr">
                                        {jdate("Y/m/d H:i" , strtotime($getData->created_at))}
                                    </span>
                                </div>

                                <div>
                                    زمان تحویل:
                                    <strong>{$getData->delivery_date}</strong>
                                    روز کاری
                                </div>

                                <div>
                                    استان و شهر:
                                    {$state->title} - {$city->title}
                                </div>

                            </div>

                        </div>
                    </div>

                </div>

            </div>
            {if $getData.sample_invoice}
                <div class="row">
                    <div class="col-12">
                        <div class="card pd-card pd-brand-card wizard-sample-alert">
                            <div class="wizard-sample-alert-content">
                                <div class="wizard-sample-alert-icon">
                                    <i class="bx bx-file"></i>
                                </div>
                                <div class="wizard-sample-alert-text">
                                    <h4>پیش‌فاکتور مدنظر سمپل است</h4>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            {/if}
            {* {if $getData->checkInvoiceValidity()} *}
            {if true}

                {$csrf->csrfTokenInput()}

                <!-- SECTION NAVIGATION -->
                <div class="pd-navigation">

                    <ul class="nav nav-pills nav-justified pd-nav-list">

                        {foreach $sectionsConfig['mainSections']|default:[] as $mainSection}
                            <li class="nav-item">

                                <a class="nav-link pd-nav-link {((isset($mainSection['activeStep']) && $mainSection['activeStep']) ? 'active' : '')}"
                                   id="{$mainSection['name']}-tab-justified"
                                   data-toggle="pill"
                                   href="#{$mainSection['name']}-justified"
                                   aria-expanded="{((isset($mainSection['activeStep']) && $mainSection['activeStep']) ? 'true' : 'false')}">

                                    <i class="bx {$mainSection['icon']}"></i>

                                    <span>{$mainSection['title']}</span>

                                </a>

                            </li>
                        {/foreach}

                        <!-- MORE MENU -->
                        <li class="nav-item dropdown pd-nav-more">

                            <a class="nav-link pd-nav-link pd-nav-more-link dropdown-toggle"
                               data-toggle="dropdown"
                               href="#"
                               role="button"
                               aria-haspopup="true"
                               aria-expanded="false">

                                <i class="bx bx-dots-horizontal-rounded"></i>
                                <span>بیشتر</span>

                            </a>

                            <div class="dropdown-menu pd-nav-dropdown">

                                <div class="pd-nav-dropdown-header">
                                    <i class="bx bx-grid-alt"></i>
                                    سایر بخش‌ها
                                </div>

                                {foreach $sectionsConfig['moreSections']|default:[] as $moreSection}
                                    <a class="dropdown-item pd-nav-dropdown-item"
                                       id="{$moreSection['name']}-tab-justified"
                                       href="#{$moreSection['name']}-justified"
                                       data-toggle="pill"
                                       role="tab">

                                        <i class="bx {$moreSection['icon']}"></i>

                                        <span>{$moreSection['title']}</span>

                                    </a>
                                    {if isset($moreSection['appendAfterDivider']) && $moreSection['appendAfterDivider']}
                                        <div class="dropdown-divider"></div>
                                    {/if}

                                {/foreach}

                            </div>

                        </li>

                    </ul>

                </div>
                <!-- TAB CONTENT -->
                <div class="tab-content pd-tab-content">

                    {foreach $sectionsConfig|default:[] as $mainSectionData}

                        {foreach $mainSectionData as $mainSectionDatum}
                            <div class="tab-pane {((isset($mainSectionDatum['activeStep']) && $mainSectionDatum['activeStep']) ? 'active' : '')}"
                                 id="{$mainSectionDatum['name']}-justified"
                                 role="tabpanel"
                                 aria-labelledby="{$mainSectionDatum['name']}-tab-justified"
                                 aria-expanded="{((isset($mainSectionDatum['activeStep']) && $mainSectionDatum['activeStep']) ? 'true' : 'false')}">

                                {include $mainSectionDatum['sectionFile']}

                            </div>
                        {/foreach}

                    {/foreach}

                </div>
            {else}
                <div class="card pd-card mt-1 text-center">
                    <div class="card-body">

                        <div class="bg-rgba-danger rounded p-2">
                            <h6 class="my-1">
                                اعتبار پیش فاکتور به پایان رسیده است
                            </h6>
                        </div>

                    </div>
                </div>
            {/if}

        {/if}

    </div>
</div>
<script src="/public/vendors/js/extensions/jquery.steps.min.js"></script>
<script src="/public/vendors/js/forms/validation/jquery.validate.min.js"></script>
<script src="/public/js/scripts/forms/wizard-steps.js"></script>

{include 'sections/footer.tpl'}