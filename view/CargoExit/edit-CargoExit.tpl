{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<div class="app-content content">
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="card shadow">
                    <div class="card-header">
                        <h4 class="card-title" style="float: right">افزودن {$singleName} جدید</h4>
                        {$buttonHelper->reloadAndBackButton()}
                    </div>
                </div>
            </div>
            <div class="col-md-12">
                <form action="/CargoExit/add" method="post" enctype="multipart/form-data" class="erp-cargo-exit-form">
                    <input type="hidden" name="address_announcement_id" value="{$getData.id}">
                    {$csrf->csrfTokenInput()}
                    <div class="card erp-panel">
                        <div class="erp-panel-header">
                            <div class="erp-panel-header-title">
                                <i class="bx bx-truck"></i>
                                <span>اطلاعات خروج بار</span>
                            </div>
                            <div class="erp-panel-header-meta">
                                پارت P {$getData.productPartExit.productParts.id}
                            </div>
                        </div>
                        <div class="card-body">
                            <div class="erp-section">
                                <div class="erp-section-title">
                                    <i class="bx bx-package"></i>
                                    <span>محصولات این پارت</span>
                                </div>
                                <div class="table-responsive">
                                    <table class="table erp-table text-center">
                                        <thead>
                                        <tr>
                                            <th width="65%">محصول</th>
                                            <th width="35%">مقدار خروج</th>
                                        </tr>
                                        </thead>
                                        <tbody>
                                        {foreach $getData.productPartExit.productExitPartItems as $product}
                                            <tr>
                                                <td>
                                                    <div class="erp-product-name">
                                                        {$product.productPartItem.invoiceProduct.product.label}
                                                    </div>
                                                    <small class="erp-product-serial">
                                                        کد سریال:
                                                        {$product.productPartItem.invoiceProduct.product.serial_number}
                                                    </small>
                                                </td>
                                                <td>
                                                    <span class="erp-amount-badge">
                                                        {$product.exit_amount}
                                                    </span>
                                                </td>
                                            </tr>
                                        {/foreach}
                                        </tbody>
                                    </table>
                                </div>

                            </div>
                            <div class="erp-section erp-outbound-section">

                                <div class="erp-section-title">
                                    <i class="bx bx-file"></i>
                                    <span>صدور حواله خروج</span>
                                </div>

                                <div class="erp-outbound-actions">

                                    <a href="javascript:void(0)"
                                       class="erp-outbound-card erp-outbound-warehouse outboundConfirmFile"
                                       data-file_user_type="1"
                                       data-addressdata="{$getData.id}">

                                        <div class="erp-outbound-icon">
                                            <i class="bx bx-building-house"></i>
                                        </div>

                                        <div class="erp-outbound-info">
                                            <strong>حواله انباردار</strong>
                                            <span>دریافت فایل حواله مخصوص انبار</span>
                                        </div>

                                        <div class="erp-outbound-arrow">
                                            <i class="bx bx-download"></i>
                                        </div>

                                    </a>

                                    <a href="javascript:void(0)"
                                       class="erp-outbound-card erp-outbound-customer outboundConfirmFile"
                                       data-file_user_type="2"
                                       data-addressdata="{$getData.id}">

                                        <div class="erp-outbound-icon">
                                            <i class="bx bx-user"></i>
                                        </div>

                                        <div class="erp-outbound-info">
                                            <strong>پکینگ لیست مشتری</strong>
                                            <span>دریافت فایل لیست بسته‌بندی مشتری</span>
                                        </div>

                                        <div class="erp-outbound-arrow">
                                            <i class="bx bx-download"></i>
                                        </div>

                                    </a>

                                </div>

                            </div>
                            {* Driver Information *}
                            <div class="erp-section erp-driver-section">

                                <div class="erp-section-title">
                                    <i class="bx bx-user-voice"></i>
                                    <span>اطلاعات راننده و حمل</span>
                                </div>

                                <div class="exit_main_info" id="exit_main_info"></div>

                                {if !$getData.cargoExit}
                                    <div class="erp-add-driver-wrapper">
                                        <button
                                                type="button"
                                                class="btn erp-btn-outline exitPartInfoAppendButton"
                                                data-part="{$getData.productPartExit.id}">

                                            <i class="bx bx-plus-circle"></i>
                                            افزودن اطلاعات راننده
                                        </button>
                                    </div>
                                {/if}

                            </div>

                        </div>

                        {* Footer *}
                        <div class="erp-panel-footer">
                            <button type="submit" class="btn erp-btn-primary">
                                <i class="bx bx-check-circle"></i>
                                ثبت {$singleName}
                            </button>
                        </div>

                    </div>

            </div>
        </div>
    </div>
</div>
<style>
    .erp-outbound-actions {
        display: grid;
        grid-template-columns: repeat(2, minmax(0, 1fr));
        gap: 18px;
        margin-top: 20px;
    }

    .erp-outbound-card {
        display: flex;
        align-items: center;
        gap: 16px;
        padding: 22px;
        border: 1px solid #e5eaf2;
        border-radius: 14px;
        background: #fff;
        text-decoration: none !important;
        transition: all .25s ease;
    }

    .erp-outbound-card:hover {
        transform: translateY(-4px);
        box-shadow: 0 8px 24px rgba(0, 0, 0, .07);
    }

    .erp-outbound-icon {
        width: 58px;
        height: 58px;
        min-width: 58px;
        display: flex;
        align-items: center;
        justify-content: center;
        border-radius: 12px;
        font-size: 28px;
    }

    .erp-outbound-info {
        display: flex;
        flex-direction: column;
        gap: 7px;
        flex: 1;
    }

    .erp-outbound-info strong {
        font-size: 15px;
        color: #263248;
    }

    .erp-outbound-info span {
        font-size: 12px;
        color: #8492a6;
    }

    .erp-outbound-arrow {
        font-size: 22px;
        color: #8492a6;
        transition: transform .2s ease;
    }

    .erp-outbound-card:hover .erp-outbound-arrow {
        transform: translateX(-4px);
    }

    .erp-outbound-warehouse .erp-outbound-icon {
        background: #e8f1ff;
        color: #3478d4;
    }

    .erp-outbound-warehouse:hover {
        border-color: #3478d4;
    }

    .erp-outbound-customer .erp-outbound-icon {
        background: #e6f7ef;
        color: #159765;
    }

    .erp-outbound-customer:hover {
        border-color: #159765;
    }

    @media (max-width: 768px) {
        .erp-outbound-actions {
            grid-template-columns: 1fr;
        }
    }
</style>
{include 'sections/footer.tpl'}