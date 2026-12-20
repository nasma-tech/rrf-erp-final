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
                <form action="/CargoExit/add" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="address_announcement_id" value="{$getData.id}">
                    {$csrf->csrfTokenInput()}
                    <div class="card shadow" style="margin-top: 3px">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-12">
                                        <div class="divider divider_center">
                                            <div class="divider-text" style="font-size: 12px"> پارت -
                                                P {$getData.productPartExit.productParts.id}</div>
                                        </div>
                                        <div class="table-responsive">
                                            <table class="table table-hover table-striped text-center">
                                                <thead class="thead-dark">
                                                <tr>
                                                    <th class="border">محصول</th>
                                                    <th class="border">مقدار</th>
                                                </tr>
                                                </thead>
                                                <tbody>
                                                {foreach $getData.productPartExit.productExitPartItems as $product}
                                                    <tr>
                                                        <td class="border">{$product.productPartItem.invoiceProduct.product.label}
                                                            - {$product.productPartItem.invoiceProduct.product.serial_number}</td>
                                                        <td class="border">{$product.exit_amount}</td>
                                                    </tr>
                                                {/foreach}
                                                </tbody>
                                            </table>
                                        </div>
                                    </div>
                                    <div class="col-md-12 exit_main_info" id="exit_main_info"></div>
                                </div>
                            </div>
                            {if !$getData.cargoExit}
                                <div class="card-footer d-flex justify-content-between border-top">
                                    <button class="btn btn-sm btn-light-secondary exitPartInfoAppendButton" type="button"
                                            data-part="{$getData.productPartExit.id}">افزودن اطلاعات راننده
                                    </button>
                                </div>
                            {/if}
                        </div>
                        <div class="card-footer border-top d-flex justify-content-end">
                            <button type="submit"
                                    class="btn btn-primary btn-sm glow">
                                ثبت {$singleName}</button>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>
{include 'sections/footer.tpl'}