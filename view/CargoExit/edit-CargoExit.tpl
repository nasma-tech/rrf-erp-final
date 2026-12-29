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
{include 'sections/footer.tpl'}