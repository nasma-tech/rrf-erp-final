{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}
<div class="app-content content payment-create-page">
    <div class="content-wrapper">
        <div class="container">

            {$flashMessageHelper->formCallBack()}

            <div class="payment-page-header">
                <div class="payment-header-info">
                    <div class="payment-header-icon">
                        <i class="bx bx-wallet"></i>
                    </div>

                    <div>
                        <h4>افزودن واریزی جدید</h4>
                        <p>ثبت و مدیریت اطلاعات واریزی مشتریان</p>
                    </div>
                </div>

                <div class="payment-header-actions">
                    <a href="javascript:void(0)"
                       class="payment-add-btn"
                       id="addPaymentRow">
                        <i class="bx bx-plus"></i>
                        <span>افزودن واریزی</span>
                    </a>
                    {$buttonHelper->refreshAndBackButton()}
                </div>
            </div>

            <form action="/PaymentManagement/add"
                  id="mainForm"
                  method="post"
                  enctype="multipart/form-data">

                {$csrf->csrfTokenInput()}

                <div class="payment-form-container">

                    <div class="payment-form-heading">
                        <div>
                            <i class="bx bx-list-plus"></i>
                            <span>اطلاعات واریزی‌ها</span>
                        </div>

                        <span class="payment-form-hint">
                            برای ثبت، اطلاعات هر واریزی را وارد کنید.
                        </span>
                    </div>

                    <div class="row" id="mainRowPayment"></div>

                </div>

            </form>

        </div>
    </div>
</div>


{include 'sections/footer.tpl'}