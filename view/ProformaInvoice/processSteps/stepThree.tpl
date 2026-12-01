{$showAddPartButton = false}

<form action="/ProformaInvoice/addProductPartForm/{$getData.id}" method="POST" id="allocationForm">

    {$csrf->csrfTokenInput()}

    <div class="row">

        <div class="col-12 col-md-4">
            <div class="form-group">
                <label for="allocationWarehouseId">انتخاب انبار</label>
                <select class="form-control select2" name="allocation_warehouse_id" required id="allocationWarehouseId">
                    <option value="" disabled selected>لطفا یک مورد را انتخاب کنید</option>
                    {foreach $warehouses as $warehouse}
                        <option value="{$warehouse.id}">{$warehouse.ware_house_name|escape}</option>
                    {/foreach}
                </select>
            </div>
        </div>
        <div class="col-md-12" id="allocationInquiryElement" style="display: none"></div>

        <div class="col-12 mt-1">
            <div class="divider">
                <div class="divider-text">تخصیص محصولات</div>
            </div>
            <div class="table-responsive">
                <table class="table table-striped table-hover text-center">

                    <thead class="thead-dark">
                        <tr>
                            <th class="border">#</th>
                            <th class="border">نام محصول</th>
                            <th class="border">بسته‌بندی</th>
                            <th class="border">مقدار قرارداد</th>
                            <th class="border">مقدار تخصیص داده شده</th>
                            <th class="border">مانده قرارداد</th>
                            <th class="border">موجودی قابل تخصیص</th>
                            <th class="border">مقدار تخصیص</th>
                            <th class="border">وضعیت</th>
                        </tr>
                    </thead>

                    <tbody>
                        {foreach $getData.invoiceProduct as $item}
                            {$allocationData = $getAllocationData[$item.id]|default:[]}
                            {$productChildId = $item.product_child_id|default:0}
                            {$contractAmount = $allocationData.contract_amount|default:0}
                            {$reservedAmount = $allocationData.reserved_amount|default:0}
                            {$remainingAmount = $allocationData.remaining_amount|default:0}
                            {if $productChildId}
                                {$unitName = $item.productChild.label|default:'بسته‌بندی نامشخص'}
                            {else}
                                {$unitName = $item.product.measurementUnit.label}
                            {/if}
                            {if $remainingAmount > 0}
                                {$showAddPartButton = true}
                            {/if}
                            <tr>
                                <td class="border">
                                    <div class="checkbox checkbox-primary">
                                        <input class="allocationSelectInvoiceProduct"
                                               data-id="{$item.id}"
                                               type="checkbox"
                                               id="allocationSelectInvoiceProduct_{$item.id}"
                                               disabled>
                                        <label for="allocationSelectInvoiceProduct_{$item.id}"></label>
                                    </div>
                                </td>
                                <td class="border">{$item.product.serial_number|escape} - {$item.product.label|escape}</td>
                                <td class="border">
                                    {if $productChildId}
                                        <span class="badge badge-light-success">{$unitName|escape}</span>
                                    {else}
                                        <span class="badge badge-light-primary">{$unitName|escape}</span>
                                    {/if}
                                </td>
                                <td class="border">
                                    <input class="form-control text-center" type="text" readonly value="{$numberNormalizer->floatNumberFormat($contractAmount)}">
                                </td>
                                <td class="border">
                                    <input class="form-control text-center"
                                           type="text"
                                           id="allocationReservedAmountInput_{$item.id}"
                                           readonly
                                           value="{$numberNormalizer->floatNumberFormat($reservedAmount)}">
                                </td>
                                <td class="border">
                                    <input class="form-control text-center" type="text" readonly value="{$numberNormalizer->floatNumberFormat($remainingAmount)}">
                                </td>
                                <td class="border">
                                    <input class="form-control text-center" type="text" id="allocationAvailableAmountInput_{$item.id}" readonly value="0">
                                </td>
                                <td class="border">
                                    <input class="form-control text-center allocationEnteredAmountInput"
                                           type="text"
                                           name="allocation_data[{$item.id}][amount]"
                                           id="allocationEnteredAmountInput_{$item.id}"
                                           data-id="{$item.id}"
                                           data-product_id="{$item.product_id}"
                                           data-product_child_id="{$productChildId}"
                                           data-max="{$remainingAmount}"
                                           placeholder="{$numberNormalizer->floatNumberFormat($remainingAmount)}"
                                           required
                                           disabled
                                           value="">
                                </td>
                                <td class="border" id="allocationStatus_{$item.id}">
                                    {if $remainingAmount <= 0}
                                        <span class="badge badge-light-success">تخصیص کامل</span>
                                    {else}
                                        <span class="badge badge-light-secondary">در انتظار استعلام</span>
                                    {/if}
                                </td>
                            </tr>
                        {foreachelse}
                            <tr>
                                <td class="border" colspan="9">محصولی یافت نشد !!!</td>
                            </tr>
                        {/foreach}
                    </tbody>
                </table>

                <button type="submit" class="btn btn-sm btn-success float-right" id="submitProductPart" disabled>ثبت پارت</button>
            </div>
        </div>

        {* Product parts *}

        <div class="col-12 mt-2">
            <div class="divider">
                <div class="divider-text">
                    <i class="bx bx-package"></i>
                    پارت‌های تخصیص‌یافته
                    <span class="badge badge-light-primary">{$numberNormalizer->floatNumberFormat(count($productPart))}</span>
                </div>
            </div>
        </div>
        {if count($productPart) > 0}
            {foreach $productPart as $productPartDatum}
                {$partItems = $productPartDatum.productPartItems|default:[]}
                <div class="col-12">
                    <div class="card border shadow-none mb-2">
                        <div class="card-header bg-light">
                            <div class="d-flex align-items-center justify-content-between">
                                <div class="d-flex align-items-center">
                                    <div class="avatar bg-rgba-primary m-0 mr-1">
                                        <div class="avatar-content">
                                            <i class="bx bx-buildings text-primary font-medium-3"></i>
                                        </div>
                                    </div>
                                    <div>
                                        <h6 class="mb-25">{$productPartDatum->warehouse->ware_house_name|escape}</h6>
                                        <small class="text-muted">
                                            شماره پارت: {$productPartDatum.id}
                                            |
                                            تعداد ردیف محصول:
                                            {$numberNormalizer->floatNumberFormat(count($partItems))}
                                        </small>
                                    </div>
                                </div>
                                <button class="btn btn-sm btn-light-danger deleteAllocationPart"
                                        data-id="{$productPartDatum.id}"
                                        type="button"
                                        data-toggle="tooltip"
                                        data-original-title="حذف کامل پارت">
                                    <i class="bx bx-trash"></i>
                                    حذف پارت
                                </button>
                            </div>
                        </div>
                        <div class="card-content">
                            <div class="card-body">
                                <div class="row mb-1">
                                    {if $productPartDatum.created_at|default:''}
                                        <div class="col-md-6">
                                            <small class="text-muted">
                                                <i class="bx bx-calendar"></i>
                                                تاریخ و ساعت ثبت پارت:
                                            </small>
                                            <span dir="ltr">{jdate("Y/m/d H:i", strtotime($productPartDatum.created_at))}</span>
                                        </div>
                                    {/if}
                                    {if $productPartDatum.user_id|default:0}
                                        <div class="col-md-6">
                                            <small class="text-muted">
                                                <i class="bx bx-user"></i>
                                                ثبت‌کننده:
                                            </small>
                                            {$userHelper->getUserFullName($productPartDatum.user_id)|escape}
                                        </div>
                                    {/if}
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-bordered table-hover text-center mb-0">

                                        <thead class="thead-dark">
                                            <tr>
                                                <th class="border">#</th>
                                                <th class="border">کد محصول</th>
                                                <th class="border">نام محصول</th>
                                                <th class="border">بسته‌بندی</th>
                                                <th class="border">ضریب بسته‌بندی</th>
                                                <th class="border">مقدار تخصیص</th>
                                            </tr>
                                        </thead>

                                        <tbody>
                                            {foreach $partItems as $key => $productPartItem}
                                                {$invoiceProduct = $productPartItem.invoiceProduct}
                                                <tr>
                                                    <td class="border">{$numberNormalizer->floatNumberFormat($key + 1)}</td>
                                                    <td class="border" dir="ltr">{$invoiceProduct.product.serial_number|escape}</td>
                                                    <td class="border">{$invoiceProduct.product.label|escape}</td>
                                                    <td class="border">
                                                        {if $invoiceProduct.product_child_id}
                                                            <span class="badge badge-light-success">{$invoiceProduct.productChild.label|default:'بسته‌بندی نامشخص'|escape}</span>
                                                        {else}
                                                            <span class="badge badge-light-primary">{$invoiceProduct.product.measurementUnit.label|escape}</span>
                                                        {/if}
                                                    </td>
                                                    <td class="border" dir="ltr">
                                                        {if $invoiceProduct.product_child_id}
                                                            {if $invoiceProduct.productChild}
                                                                {$numberNormalizer->floatNumberFormat($invoiceProduct.productChild.convert_ratio)}
                                                            {else}
                                                                -
                                                            {/if}
                                                        {else}
                                                            {$numberNormalizer->floatNumberFormat(1)}
                                                        {/if}
                                                    </td>
                                                    <td class="border font-weight-bold text-primary">{$numberNormalizer->floatNumberFormat($productPartItem.amount)}</td>
                                                </tr>
                                            {foreachelse}
                                                <tr>
                                                    <td class="border text-muted" colspan="6">ردیف محصولی برای این پارت یافت نشد.</td>
                                                </tr>
                                            {/foreach}
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            {/foreach}
        {else}
            <div class="col-12">
                <div class="card cc-convert-card">
                    <div class="card-content">
                        <div class="card-body">
                            <div class="cc-convert-info">
                                <div class="cc-convert-icon">
                                    <i class="bx bx-package"></i>
                                </div>
                                <div class="cc-convert-text">
                                    <h6>هنوز پارتی ثبت نشده است!</h6>
                                    <small class="text-muted">پس از تخصیص محصولات، اطلاعات پارت‌ها در این بخش نمایش داده می‌شود.</small>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        {/if}

        {* Packaging conversions *}

        <div class="col-12 mt-2">
            <div class="divider">
                <div class="divider-text">
                    <i class="bx bx-transfer"></i>
                    سوابق تبدیل بسته‌بندی پیش‌فاکتور
                    <span class="badge badge-light-primary">{$numberNormalizer->floatNumberFormat(count($packagingConversions))}</span>
                </div>
            </div>
        </div>
        {if count($packagingConversions) > 0}
            {foreach $packagingConversions as $item}
                <div class="col-12">
                    <div class="card border shadow-none mb-2">
                        <div class="card-header bg-light">
                            <div class="d-flex justify-content-between align-items-center">
                                <div class="d-flex align-items-center">
                                    <div class="avatar bg-rgba-primary m-0 mr-1">
                                        <div class="avatar-content">
                                            <i class="bx bx-transfer text-primary font-medium-3"></i>
                                        </div>
                                    </div>
                                    <div>
                                        <h6 class="mb-25">تبدیل بسته‌بندی شماره {$item.id}</h6>
                                        <small class="text-muted">{$item->warehouse->ware_house_name|escape}</small>
                                    </div>
                                </div>
                                <small class="text-muted" dir="ltr">{jdate("Y/m/d H:i", strtotime($item->conversion_datetime))}</small>
                            </div>
                        </div>
                        <div class="card-content">
                            <div class="card-body">
                                <div class="text-center mb-2">
                                    <small class="text-muted">محصول</small>
                                    <h6 class="mt-25 mb-0" dir="ltr">{$item->product->serial_number|escape} - {$item->product->label|escape}</h6>
                                </div>
                                <div class="row align-items-center text-center">

                                    {* Source packaging *}
                                    <div class="col-md-5">
                                        <div class="border rounded p-2">
                                            <p class="text-muted mb-1">مقدار مبدأ</p>
                                            {if $item.source_product_child_id}
                                                <span class="badge badge-light-success mb-1">{$item->sourceProductChild->label|default:'بسته‌بندی نامشخص'|escape}</span>
                                            {else}
                                                <span class="badge badge-light-primary mb-1">{$item->measurementUnit->label|escape}</span>
                                            {/if}
                                            <h3 class="text-primary mb-0">{$numberNormalizer->floatNumberFormat($item.source_amount)}</h3>
                                        </div>
                                    </div>

                                    {* Conversion ratio *}
                                    <div class="col-md-2 py-1">
                                        <i class="bx bx-transfer font-large-1 text-primary"></i>
                                        <p class="text-muted mb-25">نسبت تبدیل</p>
                                        <h6 class="mb-0" dir="ltr">
                                            {$numberNormalizer->floatNumberFormat($item.source_convert_ratio)}:{$numberNormalizer->floatNumberFormat($item.target_convert_ratio)}
                                        </h6>
                                    </div>

                                    {* Target packaging *}
                                    <div class="col-md-5">
                                        <div class="border rounded p-2">
                                            <p class="text-muted mb-1">مقدار مقصد</p>
                                            {if $item.target_product_child_id}
                                                <span class="badge badge-light-success mb-1">{$item->targetProductChild->label|default:'بسته‌بندی نامشخص'|escape}</span>
                                            {else}
                                                <span class="badge badge-light-primary mb-1">{$item->measurementUnit->label|escape}</span>
                                            {/if}
                                            <h3 class="text-success mb-0">{$numberNormalizer->floatNumberFormat($item.target_amount)}</h3>
                                        </div>
                                    </div>
                                </div>
                                <hr>

                                {* Conversion documents *}
                                <div class="row text-center">
                                    <div class="col-md-4">
                                        <small class="text-muted">
                                            <i class="bx bx-log-out"></i>
                                            شناسه سند خروج
                                        </small>
                                        <h6 class="mt-25 mb-0 text-warning">#{$item.exit_package_id}</h6>
                                    </div>
                                    <div class="col-md-4">
                                        <small class="text-muted">
                                            <i class="bx bx-log-in"></i>
                                            شناسه سند ورود
                                        </small>
                                        <h6 class="mt-25 mb-0 text-success">#{$item.entry_package_id}</h6>
                                    </div>
                                    <div class="col-md-4">
                                        <small class="text-muted">
                                            <i class="bx bx-user"></i>
                                            ثبت‌کننده
                                        </small>
                                        <h6 class="mt-25 mb-0">{$userHelper->getUserFullName($item.user_id)|escape}</h6>
                                    </div>
                                </div>
                                {if $item.description|default:''|trim != ''}
                                    <div class="alert alert-secondary mt-2 mb-0">
                                        <div class="d-flex align-items-start">
                                            <i class="bx bx-message-detail mr-1"></i>
                                            <div>
                                                <strong>توضیحات تبدیل:</strong>
                                                <p class="mb-0 mt-25">{$item.description|escape|nl2br}</p>
                                            </div>
                                        </div>
                                    </div>
                                {/if}
                            </div>
                        </div>
                    </div>
                </div>
            {/foreach}
        {else}
            <div class="col-12">
                <div class="card cc-convert-card">
                    <div class="card-content">
                        <div class="card-body">
                            <div class="cc-convert-info">
                                <div class="cc-convert-icon">
                                    <i class="bx bx-transfer"></i>
                                </div>
                                <div class="cc-convert-text">
                                    <h6>هنوز تبدیلی برای این پیش‌فاکتور ثبت نشده است!</h6>
                                    <small class="text-muted">در صورت انجام تبدیل بسته‌بندی برای تأمین موجودی، جزئیات آن در این بخش نمایش داده می‌شود.</small>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        {/if}

        {* Allocation and conversion information *}

        <div class="col-12">
            <div class="alert alert-info mb-0">
                <div class="d-flex align-items-start">
                    <i class="bx bx-info-circle mr-1"></i>
                    <div>
                        <strong>راهنمای تخصیص و تبدیل بسته‌بندی</strong>
                        <p class="mt-50 mb-0">
                            پارت‌های ثبت‌شده نشان‌دهنده مقادیر تخصیص‌یافته به پیش‌فاکتور هستند.
                            تبدیل بسته‌بندی صرفاً جهت تغییر نوع بسته‌بندی و تأمین موجودی
                            موردنیاز انجام می‌شود و به‌تنهایی به معنای تخصیص یا رزرو کالا نیست.
                            حذف یک پارت نیز باعث برگشت خودکار عملیات تبدیل بسته‌بندی نخواهد شد.
                        </p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</form>
