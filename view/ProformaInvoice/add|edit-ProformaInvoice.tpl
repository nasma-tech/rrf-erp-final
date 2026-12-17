
{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<div class="app-content content cc-invoice-page">
    <div class="content-wrapper">

        <!-- Page Header -->
        <div class="cc-invoice-page-header">
            <div class="cc-invoice-header-main">
                <div class="cc-invoice-header-icon">
                    <i class="bx bx-receipt"></i>
                </div>
                <div class="cc-invoice-header-info">
                    <div class="cc-invoice-header-title">
                        <h4>
                            {if $getData.contract|default}
                                الحاقیه قرارداد
                            {elseif $getData|default:null}
                                ویرایش {$singleName}
                            {else}
                                صدور {$singleName}
                            {/if}
                        </h4>

                        {if $getData.contract|default}
                            <span class="cc-invoice-header-status">
                                <i class="bx bx-check-circle"></i>
                                قرارداد فعال
                            </span>
                        {elseif $getData|default:null}
                            <span class="cc-invoice-header-status cc-invoice-status-edit">
                                <i class="bx bx-edit"></i>
                                حالت ویرایش
                            </span>
                        {else}
                            <span class="cc-invoice-header-status cc-invoice-status-new">
                                <i class="bx bx-plus-circle"></i>
                                پیش‌فاکتور جدید
                            </span>
                        {/if}
                    </div>
                    <div class="cc-invoice-header-customer">
                        <i class="bx bx-user"></i>
                        <span>مشتری:</span>
                        <strong>
                            {$priceSuggestionData.contactData.first_name|default:$getData.contact.first_name}
                            {$priceSuggestionData.contactData.last_name|default:$getData.contact.last_name}
                        </strong>
                        <input type="hidden" readonly value="{$priceSuggestionData.contactData.national_code|default:''}" id="customerNationalCode">
                    </div>

                </div>
            </div>

            <div class="cc-invoice-header-actions">
                {$buttonHelper->reloadAndBackButton()}
            </div>

        </div>

        <!-- Contract Notice -->
        {if $getData.contract|default:null}
            <div class="cc-invoice-contract-notice">

                <div class="cc-invoice-contract-icon">
                    <i class="bx bx-file-blank"></i>
                    <span>
                        <i class="bx bx-check"></i>
                    </span>
                </div>

                <div class="cc-invoice-contract-content">

                    <div class="cc-invoice-contract-heading">
                        <strong>این پیش‌فاکتور به قرارداد تبدیل شده است</strong>
                        <span class="cc-invoice-contract-badge">
                            <i class="bx bx-check-circle"></i>
                            قرارداد فعال
                        </span>
                    </div>

                    <p>
                        از این پس، هرگونه ویرایش یا تغییر در اطلاعات این پیش‌فاکتور،
                        به‌عنوان <strong>الحاقیه قرارداد</strong> محسوب شده و
                        در سوابق قرارداد ثبت خواهد شد.
                    </p>

                </div>

                <div class="cc-invoice-contract-decoration">
                    <i class="bx bx-file-blank"></i>
                    <i class="bx bx-left-arrow-alt"></i>
                    <i class="bx bx-file"></i>
                </div>

            </div>
        {/if}

        <!-- Flash Messages -->
        <div class="cc-invoice-form-message">
            {$flashMessageHelper->formCallBack()}
        </div>

        <!-- Invoice Form -->
        <form action="{if $getData|default:null}/ProformaInvoice/edit/{$getData.id}{else}/ProformaInvoice/add{/if}"
              method="post"
              class="cc-invoice-form"
              dir="rtl">

            {$csrf->csrfTokenInput()}

            <div class="cc-invoice-steps-container">

                {include 'ProformaInvoice/steps/one.tpl'}
                {include 'ProformaInvoice/steps/two.tpl'}
                {include 'ProformaInvoice/steps/three.tpl'}
                {include 'ProformaInvoice/steps/four.tpl'}

            </div>

            <!-- Navigation -->
            <div class="cc-invoice-navigation">
                <button class="btn cc-invoice-previous previousStepButton"
                        type="button">
                    <i class="bx bx-right-arrow-alt"></i>
                    مرحله قبل
                </button>
                <button class="btn cc-invoice-submit submitButton"
                        type="submit"
                        style="display:none">
                    ثبت نهایی پیش‌فاکتور
                    <i class="bx bx-check-circle"></i>
                </button>

                <button class="btn cc-invoice-next nextStepButton"
                        type="button">
                    مرحله بعد
                    <i class="bx bx-left-arrow-alt"></i>
                </button>


            </div>

        </form>

    </div>
</div>

{include 'sections/footer.tpl'}
