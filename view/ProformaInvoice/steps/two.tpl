<div class="card shadow stepsCard cc-invoice-step-two"
     style="margin-top: 3px"
     data-step="2"
     id="step_2"
     dir="rtl">

    <div class="card-content">
        <div class="card-body">

            <!-- عنوان مرحله -->
            <div class="cc-invoice-section-heading">
                <div class="cc-invoice-section-icon">
                    <i class="bx bx-package"></i>
                </div>
                <div class="cc-invoice-section-title">
                    <span>انتخاب برند و محصول</span>
                    <small>برند، محصولات و جزئیات مالی پیش‌فاکتور را مشخص کنید</small>
                </div>
            </div>

            <!-- انتخاب برند -->
            <div class="cc-invoice-brand-section">
                <div class="cc-invoice-field">
                    <label for="brand_id">برند محصول</label>
                    <select class="form-control select2"
                            required
                            id="brand_id"
                            name="brand_id">
                        <option selected disabled>یک برند انتخاب کنید</option>
                        {foreach $brands  as $item}
                            <option value="{$item.id}"
                                    {($priceSuggestionData.brand_id|default:'' == $item.id)?'selected':''}
                                    {if $getData.brand_id|default:'' == $item.id}selected{/if}>
                                {$item.label}
                            </option>
                        {/foreach}
                    </select>
                </div>
            </div>

            <!-- محتوای اصلی -->
            <div class="cc-invoice-step-two-layout">

                <!-- ستون محصولات -->
                <div class="cc-invoice-products-column">

                    <div class="cc-invoice-panel">

                        <div class="cc-invoice-panel-header">
                            <div class="cc-invoice-panel-heading">
                                <i class="bx bx-list-ul"></i>
                                <span>محصولات پیش‌فاکتور</span>
                            </div>
                            <span class="cc-invoice-panel-description">
                                محصولات و مقادیر موردنظر را انتخاب کنید
                            </span>
                        </div>

                        <div class="cc-invoice-panel-body">
                            <div class="table-responsive cc-invoice-product-table-wrapper">

                                <table class="table cc-invoice-product-table text-center">
                                    <thead>
                                    <tr>
                                        <th class="border">ردیف</th>
                                        <th class="border">محصول</th>
                                        <th class="border">بسته‌بندی</th>
                                        <th class="border">مقدار</th>
                                        <th class="border">قیمت واحد (ریال)</th>
                                        <th class="border">مجموع</th>
                                        <th class="border">عملیات</th>
                                    </tr>
                                    </thead>

                                    <tbody id="mainProduct">

                                    {foreach $getDataProduct|default:$invoiceProduct as $key=>$item}
                                        <tr>
                                            <td class="border cc-invoice-row-number">
                                                {$key+1}
                                            </td>

                                            <td class="border cc-invoice-product-select">
                                                <select class="form-control select2 product_id"
                                                        data-selected-child="{$item.product_child_id|default:''}"
                                                        id="product_id_{$key+1}"
                                                        disabled>
                                                    {foreach $products as $product}
                                                        <option value="{$product.id}"
                                                                data-price="{$item.sale_price}"
                                                                data-unit="{$item.product.measurementUnit.label}"
                                                                {if $product.id|default:'' == $item.product_id}selected{/if}>
                                                            {$product.serial_number} - {$product.label}
                                                        </option>
                                                    {/foreach}
                                                </select>

                                                <input class="form-control"
                                                       value="{$item.product_id}"
                                                       type="hidden"
                                                       readonly
                                                       name="productList[{$key+1}][product_id]"/>
                                            </td>

                                            <td class="border">
                                                <select class="form-control product_child_id"
                                                        name="productList[{$key+1}][product_child_id]"
                                                        disabled>
                                                    <option value="">
                                                        واحد اصلی - {$item.product.measurementUnit.label}
                                                    </option>
                                                </select>

                                                <input type="hidden"
                                                       class="product_unit_id"
                                                       name="productList[{$key+1}][unit_id]"
                                                       value="{$item.unit_id|default:''}">
                                            </td>

                                            <td class="border">
                                                <input class="form-control product_amount"
                                                       dir="ltr"
                                                       value="{$numberNormalizer->floatNumberFormat($item.amount)}"
                                                       {if !$getData|default:null}readonly{/if}
                                                       required
                                                       name="productList[{$key+1}][product_amount]"/>
                                            </td>

                                            <td class="border">
                                                <input class="form-control product_unit_price"
                                                       {if !$getData|default:null}readonly{/if}
                                                       required
                                                       dir="ltr"
                                                       value="{$numberNormalizer->floatNumberFormat($item.unit_price)}"
                                                       name="productList[{$key+1}][product_unit_price]"/>
                                            </td>

                                            <td class="border cc-invoice-product-total-cell">

                                                <div class="input-group cc-invoice-money-group">
                                                    <input class="form-control text-center productSumRowWithOutDiscount"
                                                           type="hidden"
                                                           value="{$item.amount * $item.unit_price_edit}"
                                                           readonly
                                                           name="">

                                                    <input class="form-control text-center productSumRow"
                                                           value="{$numberNormalizer->floatNumberFormat($item.total_product_price)}"
                                                           readonly
                                                           name="">

                                                    <div class="input-group-append">
                                                        <span class="input-group-text">ریال</span>
                                                    </div>
                                                </div>

                                                <input class="form-control discountType"
                                                       type="hidden"
                                                       readonly
                                                       placeholder="نوع تخفیف"
                                                       value="{($item.discount_type != 'noDiscount')?$item.discount_type:null}"
                                                       name="productList[{$key+1}][discount_type]">

                                                <div class="input-group cc-invoice-discount-group">
                                                    <div class="input-group-prepend">
                                                        <span class="input-group-text">واحد تخفیف</span>
                                                    </div>
                                                    <input class="form-control discountUnitAmount text-center"
                                                           readonly
                                                           placeholder="واحد تخفیف"
                                                           value="{$numberNormalizer->floatNumberFormat($item.discount_unit_amount)}"
                                                           name="productList[{$key+1}][discount_unit_amount]">
                                                </div>

                                                <div class="input-group cc-invoice-discount-group">
                                                    <div class="input-group-prepend">
                                                        <span class="input-group-text">مجموع تخفیف</span>
                                                    </div>
                                                    <input class="form-control discountAmount text-center"
                                                           readonly
                                                           placeholder="مجموع تخفیف"
                                                           value="{$numberNormalizer->floatNumberFormat($item.discount_amount)}"
                                                           name="productList[{$key+1}][discount_amount]">
                                                    <div class="input-group-append">
                                                        <span class="input-group-text">ریال</span>
                                                    </div>
                                                </div>

                                                <div class="input-group cc-invoice-discount-group">
                                                    <div class="input-group-prepend">
                                                        <span class="input-group-text">قیمت واحد پس از تخفیف</span>
                                                    </div>
                                                    <input class="form-control text-center unitPriceAfterDiscount"
                                                           value="{$numberNormalizer->floatNumberFormat($item.total_unit_price)}"
                                                           readonly
                                                           placeholder="قیمت واحد پس از تخفیف"
                                                           name="productList[{$key+1}][unit_price_after_discount]">
                                                    <div class="input-group-append">
                                                        <span class="input-group-text">ریال</span>
                                                    </div>
                                                </div>

                                            </td>

                                            <td class="border cc-invoice-product-actions">
                                                <div class="dropup">
                                                        <span class="bx bx-dots-vertical-rounded font-medium-3 dropdown-toggle nav-hide-arrow cursor-pointer"
                                                              data-toggle="dropdown"
                                                              aria-haspopup="true"
                                                              aria-expanded="false"
                                                              role="menu">
                                                        </span>

                                                    <div class="dropdown-menu">
                                                        <a class="dropdown-item text-danger removeProductRowButton"
                                                           data-id="{$item.id}"
                                                           style="cursor: pointer">
                                                            <i class="bx bx-trash-alt text-danger mr-1"></i>
                                                            حذف ردیف
                                                        </a>

                                                        <a class="dropdown-item text-primary discountButton"
                                                           data-type="percentage"
                                                           style="cursor: pointer;{($item.discount_type != 'noDiscount')?'display: none':''}">
                                                            <i class="bx bxs-discount text-primary mr-1"></i>
                                                            تخفیف درصدی
                                                        </a>

                                                        <a class="dropdown-item text-secondary discountButton"
                                                           data-type="cash"
                                                           style="cursor: pointer;{($item.discount_type != 'noDiscount')?'display: none':''}">
                                                            <i class="bx bx-money text-secondary mr-1"></i>
                                                            تخفیف ریالی
                                                        </a>

                                                        <a class="dropdown-item text-danger removeDiscountButton"
                                                           style="cursor: pointer;{($item.discount_type != 'noDiscount')?'':'display: none'}">
                                                            <i class="bx bx-x text-danger mr-1"></i>
                                                            حذف تخفیف
                                                        </a>
                                                    </div>
                                                </div>
                                            </td>
                                        </tr>
                                        {foreachelse}

                                        {foreach $priceSuggestionData.priceSuggestionProducts as $key=>$item}
                                            <tr>
                                                <td class="border cc-invoice-row-number">
                                                    {$key+1}
                                                </td>

                                                <td class="border cc-invoice-product-select">
                                                    <select class="form-control select2 product_id"
                                                            data-selected-child="{$item.product_child_id|default:''}"
                                                            id="product_id_{$key+1}"
                                                            name="productList[{$key+1}][product_id]">
                                                        {foreach $products as $product}
                                                            <option value="{$product.id}"
                                                                    data-price="{$product.sale_price}"
                                                                    data-unit="{$product.measurementUnit.label}"
                                                                    {if $product.id|default:'' == $item.product_id}selected{/if}>
                                                                {$product.serial_number} - {$product.label}
                                                            </option>
                                                        {/foreach}
                                                    </select>

                                                    <input class="form-control"
                                                           value="{$item.product_id}"
                                                           type="hidden"
                                                           readonly
                                                           name="productList[{$key+1}][product_id]"/>
                                                </td>

                                                <td class="border">
                                                    <select class="form-control product_child_id select2"
                                                            name="productList[{$key+1}][product_child_id]"
                                                            disabled>
                                                        <option value="">واحد اصلی</option>
                                                    </select>

                                                    <input type="hidden"
                                                           class="product_unit_id"
                                                           name="productList[{$key+1}][unit_id]"
                                                           value="{$item.unit_id|default:''}">
                                                </td>

                                                <td class="border">
                                                    <input class="form-control product_amount"
                                                           dir="ltr"
                                                           value="{$numberNormalizer->floatNumberFormat($item.amount)}"
                                                           {if !$getData|default:null}readonly{/if}
                                                           required
                                                           name="productList[{$key+1}][product_amount]"/>
                                                </td>

                                                <td class="border">
                                                    <input class="form-control product_unit_price"
                                                           {if !$getData|default:null}readonly{/if}
                                                           required
                                                           dir="ltr"
                                                           value="{$numberNormalizer->floatNumberFormat($item.unit_price)}"
                                                           name="productList[{$key+1}][product_unit_price]"/>
                                                </td>

                                                <td class="border cc-invoice-product-total-cell">

                                                    <div class="input-group cc-invoice-money-group">
                                                        <input class="form-control text-center productSumRowWithOutDiscount"
                                                               type="hidden"
                                                               value="{$item.amount * $item.unit_price_edit}"
                                                               readonly
                                                               name="">

                                                        <input class="form-control text-center productSumRow"
                                                               value="{$numberNormalizer->floatNumberFormat($item.total_product_price)}"
                                                               readonly
                                                               name="">

                                                        <div class="input-group-append">
                                                            <span class="input-group-text">ریال</span>
                                                        </div>
                                                    </div>

                                                    <input class="form-control discountType"
                                                           type="hidden"
                                                           readonly
                                                           placeholder="نوع تخفیف"
                                                           value="{($item.discount_type != 'noDiscount')?$item.discount_type:null}"
                                                           name="productList[{$key+1}][discount_type]">

                                                    <div class="input-group cc-invoice-discount-group">
                                                        <div class="input-group-prepend">
                                                            <span class="input-group-text">واحد تخفیف</span>
                                                        </div>
                                                        <input class="form-control discountUnitAmount text-center"
                                                               readonly
                                                               placeholder="واحد تخفیف"
                                                               value="{$numberNormalizer->floatNumberFormat($item.discount_unit_amount)}"
                                                               name="productList[{$key+1}][discount_unit_amount]">
                                                    </div>

                                                    <div class="input-group cc-invoice-discount-group">
                                                        <div class="input-group-prepend">
                                                            <span class="input-group-text">مجموع تخفیف</span>
                                                        </div>
                                                        <input class="form-control discountAmount text-center"
                                                               readonly
                                                               placeholder="مجموع تخفیف"
                                                               value="{$numberNormalizer->floatNumberFormat($item.discount_amount)}"
                                                               name="productList[{$key+1}][discount_amount]">
                                                        <div class="input-group-append">
                                                            <span class="input-group-text">ریال</span>
                                                        </div>
                                                    </div>

                                                    <div class="input-group cc-invoice-discount-group">
                                                        <div class="input-group-prepend">
                                                            <span class="input-group-text">قیمت واحد پس از تخفیف</span>
                                                        </div>
                                                        <input class="form-control text-center unitPriceAfterDiscount"
                                                               value="{$numberNormalizer->floatNumberFormat($item.total_unit_price)}"
                                                               readonly
                                                               placeholder="قیمت واحد پس از تخفیف"
                                                               name="productList[{$key+1}][unit_price_after_discount]">
                                                        <div class="input-group-append">
                                                            <span class="input-group-text">ریال</span>
                                                        </div>
                                                    </div>

                                                </td>

                                                <td class="border cc-invoice-product-actions">
                                                    <div class="dropup">
                                                            <span class="bx bx-dots-vertical-rounded font-medium-3 dropdown-toggle nav-hide-arrow cursor-pointer"
                                                                  data-toggle="dropdown"
                                                                  aria-haspopup="true"
                                                                  aria-expanded="false"
                                                                  role="menu">
                                                            </span>

                                                        <div class="dropdown-menu">
                                                            <a class="dropdown-item text-danger removeProductRowButton"
                                                               data-id="{$item.id}"
                                                               style="cursor: pointer">
                                                                <i class="bx bx-trash-alt text-danger mr-1"></i>
                                                                حذف ردیف
                                                            </a>

                                                            <a class="dropdown-item text-primary discountButton"
                                                               data-type="percentage"
                                                               style="cursor: pointer;{($item.discount_type != 'noDiscount')?'display: none':''}">
                                                                <i class="bx bxs-discount text-primary mr-1"></i>
                                                                تخفیف درصدی
                                                            </a>

                                                            <a class="dropdown-item text-secondary discountButton"
                                                               data-type="cash"
                                                               style="cursor: pointer;{($item.discount_type != 'noDiscount')?'display: none':''}">
                                                                <i class="bx bx-money text-secondary mr-1"></i>
                                                                تخفیف ریالی
                                                            </a>

                                                            <a class="dropdown-item text-danger removeDiscountButton"
                                                               style="cursor: pointer;{($item.discount_type != 'noDiscount')?'':'display: none'}">
                                                                <i class="bx bx-x text-danger mr-1"></i>
                                                                حذف تخفیف
                                                            </a>
                                                        </div>
                                                    </div>
                                                </td>
                                            </tr>
                                        {/foreach}

                                    {/foreach}

                                    </tbody>

                                    <tfoot>
                                    <tr>
                                        <th class="border" colspan="7">
                                            <div class="cc-invoice-add-product">
                                                <button type="button"
                                                        class="btn btn-sm btn-primary btn-icon glow"
                                                        id="addProductButton">
                                                    <i class="bx bx-plus"></i>
                                                    <span>افزودن محصول</span>
                                                </button>
                                            </div>
                                        </th>
                                    </tr>
                                    </tfoot>

                                </table>
                            </div>
                        </div>
                    </div>

                </div>

                <!-- ستون تنظیمات و خلاصه مالی -->
                <div class="cc-invoice-sidebar-column">

                    <!-- خلاصه مالی -->
                    <div class="cc-invoice-panel cc-invoice-summary-panel">

                        <div class="cc-invoice-panel-header">
                            <div class="cc-invoice-panel-heading">
                                <i class="bx bx-calculator"></i>
                                <span>خلاصه مالی</span>
                            </div>
                        </div>

                        <div class="cc-invoice-panel-body">
                            <table class="table cc-invoice-summary-table">
                                <thead>
                                <tr>
                                    <th colspan="2">محاسبات پیش‌فاکتور</th>
                                </tr>
                                </thead>

                                <tbody>
                                <tr>
                                    <td>جمع محصولات</td>
                                    <td>
                                        <strong>
                                            <span id="sumAllProductRow" dir="rtl">0</span>
                                            <span>ریال</span>
                                        </strong>
                                    </td>
                                </tr>

                                <tr>
                                    <td>مجموع تخفیف</td>
                                    <td>
                                        <strong>
                                            <span id="sumAllDiscountRow" dir="rtl">0</span>
                                            <span>ریال</span>
                                        </strong>
                                    </td>
                                </tr>

                                <tr class="cc-invoice-net-row">
                                    <td>جمع خالص</td>
                                    <td>
                                        <strong>
                                            <span id="netSumAllProductRow" dir="rtl">0</span>
                                            <span>ریال</span>
                                        </strong>
                                    </td>
                                </tr>
                                </tbody>

                                <tbody id="mainChargesDeductionsSumTr">

                                {assign var="decodeChargesDeductions" value=json_decode($getData.invoiceDetail.charges_deductions|default:'[]', true)}
                                {assign var="decodeChargesDeductionsCalculate" value=json_decode($getData.invoiceDetail.invoice_sum_tax_details|default:'[]', true)}

                                {foreach $invoiceSettings|default:[] as $item}
                                    {assign var="calculate" value=0}

                                    {if $decodeChargesDeductionsCalculate|@count > 0}
                                        {foreach $decodeChargesDeductionsCalculate as $calculateItem}
                                            {if $calculateItem.charges_deduction_id == $item.charges_deduction_id}
                                                {assign var="calculate" value=$calculateItem.calculate}
                                                {break}
                                            {/if}
                                        {/foreach}
                                    {/if}
                                    <tr>
                                        <td>{$item.title|default:''}</td>
                                        <td>
                                            <strong>
                                                    <span id="{$item.identifier|default:''}_tr" dir="rtl">
                                                        {$calculate|number_format:0:'.':','}
                                                    </span>
                                                <span>ریال</span>
                                            </strong>
                                        </td>
                                    </tr>
                                {/foreach}

                                </tbody>

                                <tfoot>
                                <tr class="cc-invoice-final-row">
                                    <td>جمع کل</td>
                                    <td>
                                        <strong>
                                            <span id="finalSum" dir="rtl">0</span>
                                            <span>ریال</span>
                                        </strong>
                                    </td>
                                </tr>
                                </tfoot>
                            </table>
                        </div>
                    </div>

                    <!-- اعمال محاسبات -->
                    <div class="cc-invoice-panel">

                        <div class="cc-invoice-panel-header">
                            <div class="cc-invoice-panel-heading">
                                <i class="bx bx-slider-alt"></i>
                                <span>اعمال محاسبات</span>
                            </div>
                            <span class="cc-invoice-panel-description">
                                محاسبات موردنیاز را فعال کنید
                            </span>
                        </div>

                        <div class="cc-invoice-panel-body">
                            <table class="table cc-invoice-settings-table">
                                <tbody id="mainChargesDeductions">

                                {assign var="decodeChargesDeductions" value=json_decode($getData.invoiceDetail.charges_deductions|default:'[]', true)}

                                {foreach $invoiceSettings|default:[] as $item}
                                    {assign var="isChecked" value=false}

                                    {if !$getData}
                                        {assign var="isChecked" value=$item.netSumMerge}
                                    {/if}
                                    {foreach $decodeChargesDeductions as $selectedItem}
                                        {if $selectedItem.charges_deduction_id == $item.charges_deduction_id}
                                            {assign var="isChecked" value=true}
                                            {break}
                                        {/if}
                                    {/foreach}

                                    <tr>
                                        <td>{$item.title}</td>
                                        <td>
                                            <div class="custom-control custom-switch custom-switch-success">
                                                <input type="checkbox"
                                                       name="chargesDeductionCheckBox[{$item.identifier}]"
                                                       value="{$item.identifier}"
                                                       class="custom-control-input chargesDeductionCheckBox"
                                                       data-merge="{$item.netSumMerge}"
                                                       data-coefficient="{$item.coefficient}"
                                                       data-identifier="{$item.identifier}"
                                                       {if $isChecked || $item.charges_deduction_id == 1}checked{/if}
                                                       id="chargesDeduction_{$item.charges_deduction_id}">

                                                <label class="custom-control-label"
                                                       for="chargesDeduction_{$item.charges_deduction_id}">
                                                        <span class="switch-icon-left">
                                                            <i class="bx bx-check"></i>
                                                        </span>
                                                    <span class="switch-icon-right">
                                                            <i class="bx bx-x"></i>
                                                        </span>
                                                </label>
                                            </div>
                                        </td>
                                    </tr>
                                {/foreach}

                                </tbody>
                            </table>
                        </div>
                    </div>

                    <!-- بازاریاب -->
                    <div class="cc-invoice-panel">

                        <div class="cc-invoice-panel-header">
                            <div class="cc-invoice-panel-heading">
                                <i class="bx bx-user-check"></i>
                                <span>معرف و بازاریاب</span>
                            </div>
                        </div>

                        <div class="cc-invoice-panel-body">
                            <div class="cc-invoice-field">
                                <label for="marketer_id">انتخاب بازاریاب</label>

                                <select class="form-control select2"
                                        id="marketer_id"
                                        name="marketer_id">
                                    <option selected disabled>یک بازاریاب را انتخاب کنید</option>

                                    {foreach $marketers|default:[] as $item}
                                        <option data-percent="{$item.commissionPercentage}"
                                                value="{$item.id}"
                                                {($priceSuggestionData.marketer_id|default:'' == $item.id)?'selected':''}
                                                {($getData.marketer_id|default:null == $item.id)?'selected':''}>
                                            {$item.marketer_full_name|default:'بدون نام'}
                                        </option>
                                    {/foreach}
                                </select>
                            </div>

                            <div class="cc-invoice-marketer-percent">
                                <span>درصد پورسانت</span>
                                <strong id="marketer_percent">
                                    {$getData.marketer_commission|default:0}
                                </strong>
                            </div>
                        </div>
                    </div>

                    <!-- لوکیشن -->
                    <div class="cc-invoice-panel">

                        <div class="cc-invoice-panel-header">
                            <div class="cc-invoice-panel-heading">
                                <i class="bx bx-map"></i>
                                <span>موقعیت جغرافیایی</span>
                            </div>
                        </div>

                        <div class="cc-invoice-panel-body">
                            <div class="cc-invoice-field">
                                <label for="country_id">کشور</label>

                                <select class="form-control select2"
                                        id="country_id"
                                        name="country_id">
                                    <option selected disabled>کشور را انتخاب کنید</option>

                                    {foreach $country as $item}
                                        <option value="{$item.id}"
                                                {if $priceSuggestionData.country_id|default:null == $item.id}selected{/if}
                                                {if $getData.country_id|default:null == $item.id}selected{/if}>
                                            {$item.persian_title}
                                        </option>
                                    {/foreach}
                                </select>
                            </div>

                            <div class="cc-invoice-field">
                                <label for="state_id">استان</label>

                                <select class="form-control select2"
                                        id="state_id"
                                        name="state_id">
                                    <option selected disabled>استان را انتخاب کنید</option>

                                    {foreach $state as $item}
                                        <option value="{$item.id}"
                                                {if $priceSuggestionData.state_id|default:null == $item.id}selected{/if}
                                                {if $getData.state_id|default:null == $item.id}selected{/if}>
                                            {$item.title}
                                        </option>
                                    {/foreach}
                                </select>
                            </div>

                            <div class="cc-invoice-field">
                                <label for="city_id">شهر</label>

                                <select class="form-control select2"
                                        id="city_id"
                                        name="city_id">
                                    <option selected disabled>شهر را انتخاب کنید</option>

                                    {foreach $cities as $item}
                                        <option value="{$item.id}"
                                                {if $priceSuggestionData.city_id|default:null == $item.id}selected{/if}
                                                {if $getData.city_id|default:null == $item.id}selected{/if}>
                                            {$item.title}
                                        </option>
                                    {/foreach}
                                </select>
                            </div>
                        </div>
                    </div>

                    <!-- زمان تحویل -->
                    <div class="cc-invoice-panel">

                        <div class="cc-invoice-panel-header">
                            <div class="cc-invoice-panel-heading">
                                <i class="bx bx-time-five"></i>
                                <span>زمان تحویل</span>
                            </div>
                        </div>

                        <div class="cc-invoice-panel-body">
                            <div class="cc-invoice-field">
                                <label for="delivery_date">مدت زمان تحویل</label>

                                <div class="input-group cc-invoice-delivery-group">
                                    <input class="form-control"
                                           type="text"
                                           id="delivery_date"
                                           name="delivery_date"
                                           value="{$getData.delivery_date|default:''}" required>

                                    <div class="input-group-append">
                                        <span class="input-group-text">روز</span>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                </div>
            </div>

        </div>
    </div>
</div>
