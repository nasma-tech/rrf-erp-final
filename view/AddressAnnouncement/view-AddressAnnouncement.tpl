{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}
<style>

    .cc-address-confirm-form {
        display: flex;
        flex-direction: column;
        gap: 20px;
        width: 100%;
        font-family: inherit;
    }

    .cc-address-confirm-section {
        background: #fff;
        border: 1px solid #e8edf3;
        border-radius: 12px;
        overflow: hidden;
    }

    .cc-address-confirm-section-header {
        display: flex;
        align-items: center;
        gap: 10px;
        padding: 14px 18px;
        background: #142b49;
        color: #fff;
        font-size: 14px;
        font-weight: 600;
    }

    .cc-address-confirm-section-header i {
        font-size: 19px;
        color: #d7e4f4;
    }

    .cc-address-confirm-grid {
        display: grid;
        grid-template-columns: repeat(2, minmax(0, 1fr));
        gap: 18px;
        padding: 20px;
    }

    .cc-address-confirm-field {
        display: flex;
        flex-direction: column;
        gap: 8px;
        min-width: 0;
    }

    .cc-address-confirm-field-full {
        grid-column: 1 / -1;
    }

    .cc-address-confirm-field label {
        color: #526176;
        font-size: 12px;
        font-weight: 600;
        margin: 0;
    }

    .cc-address-confirm-field .form-control {
        width: 100%;
        min-height: 42px;
        border: 1px solid #dfe5ec;
        border-radius: 7px;
        background: #fff;
        color: #25364b;
        font-size: 13px;
        padding: 9px 12px;
        outline: none;
        box-shadow: none;
        transition: border-color .2s, box-shadow .2s;
    }

    .cc-address-confirm-field .form-control:focus {
        border-color: #315d8d;
        box-shadow: 0 0 0 3px rgba(49, 93, 141, .09);
    }

    .cc-address-confirm-field textarea.form-control {
        resize: vertical;
        min-height: 85px;
    }

    .cc-address-confirm-value {
        display: flex;
        align-items: center;
        min-height: 42px;
        padding: 10px 12px;
        border: 1px solid #e8edf3;
        border-radius: 7px;
        background: #f7f9fc;
        color: #263a52;
        font-size: 13px;
        font-weight: 500;
        overflow-wrap: anywhere;
    }

    .cc-address-confirm-products {
        padding: 20px;
    }

    .cc-address-confirm-products-placeholder {
        display: flex;
        align-items: center;
        justify-content: center;
        gap: 10px;
        min-height: 100px;
        padding: 20px;
        border: 1px dashed #d7e0eb;
        border-radius: 9px;
        background: #f8fafc;
        color: #7a8798;
        font-size: 13px;
    }

    .cc-address-confirm-products-placeholder i {
        font-size: 22px;
        color: #526e90;
    }

    @media (max-width: 768px) {
        .cc-address-confirm-grid {
            grid-template-columns: 1fr;
            padding: 15px;
            gap: 15px;
        }

        .cc-address-confirm-field-full {
            grid-column: auto;
        }

        .cc-address-confirm-section-header {
            padding: 13px 15px;
        }

        .cc-address-confirm-products {
            padding: 15px;
        }
    }
    .cc-address-confirm-file-link {
        display: inline-flex;
        align-items: center;
        gap: 7px;
        color: #315d8d;
        font-size: 13px;
        font-weight: 600;
        text-decoration: none;
    }

    .cc-address-confirm-file-link:hover {
        color: #142b49;
        text-decoration: none;
    }

    .cc-address-confirm-file-link i {
        font-size: 19px;
    }

</style>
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
            <div class="col-md-12" style="margin-top: 3px">
                {$csrf->csrfTokenInput()}
                {$cartable->getActivityLogView()}
            </div>
            <div class="col-md-12">
                <div class="cc-address-confirm-form" dir="rtl">
                    <div class="cc-address-confirm-section">
                        <div class="cc-address-confirm-section-header">
                            <i class="bx bx-map"></i>
                            <span>اطلاعات مقصد و آدرس</span>
                        </div>
                        <div class="cc-address-confirm-grid">
                            <div class="cc-address-confirm-field">
                                <label>کشور</label>
                                <input class="form-control" readonly value="{$getData.countryData.persian_title}">
                            </div>
                            <div class="cc-address-confirm-field">
                                <label>استان</label>
                                <input class="form-control" readonly value="{$getData.stateData.title}">
                            </div>
                            <div class="cc-address-confirm-field">
                                <label>شهر</label>
                                <input class="form-control" readonly value="{$getData.cityData.title}">
                            </div>
                            <div class="cc-address-confirm-field">
                                <div class="cc-address-confirm-field">
                                    <label>فایل پیوست</label>
                                    <div class="cc-address-confirm-value">
                                        <a href="" target="_blank" class="cc-address-confirm-file-link">
                                            <i class="bx bx-file"></i>
                                            مشاهده فایل پیوست
                                        </a>
                                    </div>
                                </div>
                            </div>
                            <div class="cc-address-confirm-field cc-address-confirm-field-full">
                                <label>آدرس</label>
                                <textarea name="address" class="form-control" readonly rows="5" style="resize: none">{$getData.address}</textarea>
                            </div>
                        </div>
                    </div>
                    <div class="cc-address-confirm-section">
                        <div class="cc-address-confirm-section-header">
                            <i class="bx bx-package"></i>
                            <span>اطلاعات پارت خروج</span>
                        </div>
                        <div class="cc-address-confirm-grid">
                            <div class="cc-address-confirm-field">
                                <label>وضعیت تسویه پارت</label>
                                <div class="cc-address-confirm-value">
{*                                    {$settlementStatus}*}
                                </div>
                            </div>

                            <div class="cc-address-confirm-field">
                                <label>اعلام‌کننده آدرس</label>
                                <div class="cc-address-confirm-value">
{*                                    {$addressAnnouncedBy}*}
                                </div>
                            </div>

                            <div class="cc-address-confirm-field">
                                <label>خریدار</label>
                                <div class="cc-address-confirm-value">
{*                                    {$buyer}*}
                                </div>
                            </div>

                            <div class="cc-address-confirm-field">
                                <label>شرکت خریدار</label>
                                <div class="cc-address-confirm-value">
{*                                    {$buyerCompany}*}
                                </div>
                            </div>

                            <div class="cc-address-confirm-field cc-address-confirm-field-full">
                                <label>شماره قرارداد</label>
                                <div class="cc-address-confirm-value">
{*                                    {$contractNumber}*}
                                </div>
                            </div>

                        </div>
                    </div>

                    <!-- لیست محصولات -->
                    <div class="cc-address-confirm-section">

                        <div class="cc-address-confirm-section-header">
                            <i class="bx bx-list-ul"></i>
                            <span>لیست محصولات جهت خروج</span>
                        </div>

                        <div class="cc-address-confirm-products">
                            <div class="cc-address-confirm-products-placeholder">
                                <i class="bx bx-package"></i>
                                <span>لیست محصولات در این قسمت نمایش داده می‌شود.</span>
                            </div>
                        </div>

                    </div>

                </div>

            </div>
        </div>
    </div>
</div>


{include 'sections/footer.tpl'}