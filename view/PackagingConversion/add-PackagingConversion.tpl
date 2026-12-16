{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<div class="app-content content">
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="card">
                    <div class="card-header">
                        <h4 class="card-title" style="float: right">افزودن {$singleName} جدید</h4>
                        {$buttonHelper->reloadAndBackButton()}
                    </div>
                    <hr>
                    <div class="card-content">
                        <div class="card-body">
                            <div class="row">
                                <div class="col-12">
                                    <form id="packagingConversionForm"
                                          action="/PackagingConversion/add"
                                          method="POST">

                                        {$csrf->csrfTokenInput()}

                                        <input type="hidden"
                                               name="proforma_invoice_id"
                                               value="{$proformaInvoiceId|default:''|escape}">

                                        {if $proformaInvoiceId|default:null}
                                            <div class="alert alert-info mb-2">

                                                <i class="bx bx-info-circle"></i>

                                                این تبدیل مربوط به پیش‌فاکتور شماره

                                                <strong>
                                                    {$proformaInvoiceId|escape}
                                                </strong>

                                                می‌باشد.

                                            </div>
                                        {/if}

                                        <div class="row">

                                            {* Warehouse *}

                                            <div class="col-md-6">

                                                <div class="form-group">

                                                    <label>
                                                        انبار
                                                        <span class="text-danger">*</span>
                                                    </label>

                                                    <select class="form-control select2"
                                                            name="warehouse_id"
                                                            id="warehouse_id"
                                                            required>

                                                        <option value="">
                                                            انتخاب انبار
                                                        </option>

                                                        {foreach $warehouseData as $item}
                                                            <option value="{$item.id}">
                                                                {$item.ware_house_name|escape}
                                                            </option>
                                                        {/foreach}

                                                    </select>

                                                </div>

                                            </div>

                                            {* Product *}

                                            <div class="col-md-6">

                                                <div class="form-group">

                                                    <label>
                                                        محصول
                                                        <span class="text-danger">*</span>
                                                    </label>

                                                    <select class="form-control select2"
                                                            name="product_id"
                                                            id="product_id"
                                                            disabled
                                                            required>

                                                        <option value="">
                                                            انتخاب محصول
                                                        </option>

                                                    </select>

                                                </div>

                                            </div>

                                            {* Source packaging *}

                                            <div class="col-md-6">

                                                <div class="form-group">

                                                    <label>
                                                        بسته‌بندی مبدأ
                                                        <span class="text-danger">*</span>
                                                    </label>

                                                    <select class="form-control select2"
                                                            name="source_product_child_id"
                                                            id="source_product_child_id"
                                                            disabled
                                                            required>

                                                        <option value="">
                                                            انتخاب بسته‌بندی مبدأ
                                                        </option>

                                                    </select>

                                                </div>

                                            </div>

                                            {* Target packaging *}

                                            <div class="col-md-6">

                                                <div class="form-group">

                                                    <label>
                                                        بسته‌بندی مقصد
                                                        <span class="text-danger">*</span>
                                                    </label>

                                                    <select class="form-control select2"
                                                            name="target_product_child_id"
                                                            id="target_product_child_id"
                                                            disabled
                                                            required>

                                                        <option value="">
                                                            انتخاب بسته‌بندی مقصد
                                                        </option>

                                                    </select>

                                                </div>

                                            </div>

                                        </div>

                                        {* Inventory information *}

                                        <div class="alert alert-info d-none"
                                             id="inventoryLoading">

                                            <div class="spinner-border spinner-border-sm"
                                                 role="status"></div>

                                            در حال استعلام موجودی انبار...

                                        </div>

                                        <div class="border rounded p-2 mb-2 d-none"
                                             id="inventoryInformation">

                                            <div class="row text-center">

                                                <div class="col-md-4">

                                                    <p class="text-muted mb-1">
                                                        موجودی فیزیکی
                                                    </p>

                                                    <h4 id="physicalInventory">
                                                        0
                                                    </h4>

                                                </div>

                                                <div class="col-md-4">

                                                    <p class="text-muted mb-1">
                                                        موجودی رزرو شده
                                                    </p>

                                                    <h4 class="text-warning"
                                                        id="reservedInventory">
                                                        0
                                                    </h4>

                                                </div>

                                                <div class="col-md-4">

                                                    <p class="text-muted mb-1">
                                                        موجودی قابل تبدیل
                                                    </p>

                                                    <h4 class="text-success"
                                                        id="availableInventory">
                                                        0
                                                    </h4>

                                                </div>

                                            </div>

                                        </div>

                                        {* Conversion amounts *}

                                        <div class="row">

                                            <div class="col-md-6">

                                                <div class="form-group">

                                                    <label>
                                                        مقدار تبدیل
                                                        <span class="text-danger">*</span>
                                                    </label>

                                                    <div class="input-group">

                                                        <input type="text"
                                                               id="source_amount"
                                                               class="form-control"
                                                               disabled
                                                               required>
                                                        <input type="hidden"
                                                               name="source_amount"
                                                               id="actual_source_amount">

                                                        <div class="input-group-append">

                                        <span class="input-group-text"
                                              id="sourceUnitName">

                                            واحد مبدأ

                                        </span>

                                                        </div>

                                                    </div>

                                                    <small class="form-text text-muted"
                                                           id="sourceAmountHelp">
                                                    </small>

                                                </div>

                                            </div>

                                            <div class="col-md-6">

                                                <div class="form-group">

                                                    <label>
                                                        مقدار نهایی تبدیل
                                                    </label>

                                                    <div class="input-group">

                                                        <input type="text"
                                                               class="form-control"
                                                               id="target_amount"
                                                               readonly>

                                                        <div class="input-group-append">

                                        <span class="input-group-text"
                                              id="targetUnitName">

                                            واحد مقصد

                                        </span>

                                                        </div>

                                                    </div>

                                                </div>

                                            </div>

                                        </div>

                                        {* Conversion details *}

                                        <div class="alert alert-primary d-none"
                                             id="conversionInformation">

                                            <div class="row text-center">

                                                <div class="col-md-4">
                                                    <small>نسبت تبدیل</small>
                                                    <h5 class="mb-0" id="convertRatio">0</h5>
                                                </div>

                                                <div class="col-md-4">
                                                    <small>مقدار واقعی تبدیل</small>
                                                    <h5 class="mb-0" id="actualSourceAmount">0</h5>
                                                </div>

                                                <div class="col-md-4">
                                                    <small>معادل واحد اصلی</small>
                                                    <h5 class="mb-0" id="baseAmount">0</h5>
                                                </div>

                                                <div class="col-md-6 mt-2">
                                                    <small>مقدار تبدیل نشده</small>
                                                    <h5 class="mb-0 text-warning" id="unconvertedAmount">0</h5>
                                                </div>

                                                <div class="col-md-6 mt-2">
                                                    <small>موجودی آزاد پس از تبدیل</small>
                                                    <h5 class="mb-0 text-success" id="remainingAmount">0</h5>
                                                </div>

                                            </div>

                                        </div>

                                        <div class="alert alert-warning d-none"
                                             id="conversionWarning">
                                        </div>

                                        <div class="alert alert-danger d-none"
                                             id="conversionError">
                                        </div>

                                        <div class="alert alert-danger d-none"
                                             id="conversionError">
                                        </div>

                                        {* Description *}

                                        <div class="form-group mt-1">

                                            <label>توضیحات</label>

                                            <textarea name="description"
                                                      id="description"
                                                      class="form-control"
                                                      rows="6"></textarea>

                                        </div>

                                        <hr>

                                        <div class="d-flex justify-content-end">

                                            <button type="submit"
                                                    class="btn btn-sm btn-primary"
                                                    id="submitConversion"
                                                    disabled>

                                                <i class="bx bx-transfer"></i>

                                                ثبت تبدیل

                                            </button>

                                        </div>

                                    </form>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

{include 'sections/footer.tpl'}