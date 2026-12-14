<div class="card shadow stepsCard" style="margin-top: 3px" data-step="2" id="step_2">
    <div class="card-content">
        <div class="card-body">
            <div class="divider divider-left">
                <div class="divider-text" style="font-size: 12px">انتخاب برند و محصول</div>
            </div>
            <div class="row">
                <div class="col-md-3 mt-2">
                    <label for="">برند محصول</label>
                    <select class="form-control select2" required id="brand_id" name="brand_id">
                        <option selected disabled>یک برند انتخاب کنید</option>
                        {foreach $brands as $item}
                            <option value="{$item.id}" {($priceSuggestionData.brand_id|default:'' == $item.id)?'selected':''} {if $getData.brand_id|default:'' == $item.id}selected{/if}>{$item.label}</option>
                        {/foreach}
                    </select>
                </div>
            </div>
            <div class="row mt-5">
                <div class="col-md-8">
                    <div class="card border">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="divider divider-left">
                                    <div class="divider-text" style="font-size: 12px">انتخاب محصول</div>
                                </div>
                                <div class="table-responsive-md table-responsive">
                                    <table class="table table-striped table-hover text-center">
                                        <thead class="thead-dark">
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
                                                <td class="border">
                                                    {$key+1}
                                                </td>
                                                <td class="border">
                                                    <select class="form-control select2 product_id"
                                                            data-selected-child="{$item.product_child_id|default:''}"
                                                            id="product_id_{$key+1}"
                                                            name="productList[{$key+1}][product_id]">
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
                                                           value="{$item.id}"
                                                           type="hidden"
                                                           readonly
                                                           name="productList[{$key+1}][productId]"/>
                                                </td>
                                                <td class="border">
                                                    <select
                                                            class="form-control product_child_id"
                                                            name="productList[{$key+1}][product_child_id]"
                                                            disabled
                                                    >
                                                        <option value="">واحد اصلی
                                                            - {$item.product.measurementUnit.label}</option>
                                                    </select>

                                                    <input
                                                            type="hidden"
                                                            class="product_unit_id"
                                                            name="productList[{$key+1}][unit_id]"
                                                            value="{$item.unit_id|default:''}"
                                                    >
                                                </td>
                                                <td class="border">
                                                    <input class="form-control product_amount" dir="ltr"
                                                           value="{$numberNormalizer->floatNumberFormat($item.amount)}"
                                                           {if !$getData|default:null}readonly{/if} required
                                                           id="" name="productList[{$key+1}][product_amount]"/>
                                                </td>
                                                <td class="border">
                                                    <input class="form-control product_unit_price"
                                                           {if !$getData|default:null}readonly{/if}
                                                           required id="" dir="ltr"
                                                           value="{$numberNormalizer->floatNumberFormat($item.unit_price)}"
                                                           name="productList[{$key+1}][product_unit_price]"/>
                                                </td>
                                                <td class="border">
                                                    <div class="input-group">
                                                        <input class="form-control text-center productSumRowWithOutDiscount"
                                                               type="hidden"
                                                               value="{$item.amount * $item.unit_price_edit}" readonly
                                                               id="" name="">
                                                        <input class="form-control text-center productSumRow"
                                                               value="{$numberNormalizer->floatNumberFormat($item.total_product_price)}"
                                                               readonly id="" name="">
                                                        <div class="input-group-append">
                                                            <span class="input-group-text font-small-2">ریال</span>
                                                        </div>
                                                    </div>
                                                    <input class="form-control discountType" type="hidden"
                                                           readonly placeholder="نوع تحفیف"
                                                           value="{($item.discount_type != 'noDiscount')?$item.discount_type:null}"
                                                           name="productList[{$key+1}][discount_type]">
                                                    <div class="input-group" style="margin-top: 3px">
                                                        <div class="input-group-append">
                                                            <span class="input-group-text font-small-2">واحد تخفیف</span>
                                                        </div>
                                                        <input class="form-control discountUnitAmount text-center"
                                                               readonly placeholder="واحد تخفیف"
                                                               value="{$numberNormalizer->floatNumberFormat($item.discount_unit_amount)}"
                                                               name="productList[{$key+1}][discount_unit_amount]">
                                                    </div>
                                                    <div class="input-group" style="margin-top: 3px">
                                                        <div class="input-group-append">
                                                            <span class="input-group-text font-small-2">مجموع تخفیف</span>
                                                        </div>
                                                        <input class="form-control discountAmount text-center"
                                                               readonly placeholder="مجموع تخفیف"
                                                               value="{$numberNormalizer->floatNumberFormat($item.discount_amount)}"
                                                               name="productList[{$key+1}][discount_amount]">
                                                        <div class="input-group-append">
                                                            <span class="input-group-text font-small-2">ریال</span>
                                                        </div>
                                                    </div>
                                                    <div class="input-group" style="margin-top: 3px">
                                                        <div class="input-group-append">
                                                                    <span class="input-group-text font-small-2">
                                                                        قیمت واحد پس از تخفیف
                                                                    </span>
                                                        </div>
                                                        <input class="form-control text-center unitPriceAfterDiscount"
                                                               value="{$numberNormalizer->floatNumberFormat($item.total_unit_price)}"
                                                               readonly placeholder="قیمت واحد پس از تخفیف"
                                                               name="productList[{$key+1}][unit_price_after_discount]">
                                                        <div class="input-group-append">
                                                                    <span class="input-group-text font-small-2">
                                                                        ریال
                                                                    </span>
                                                        </div>
                                                    </div>
                                                </td>
                                                <td class="border">
                                                    <div class="dropup">
                                                                <span class="bx bx-dots-vertical-rounded font-medium-3 dropdown-toggle nav-hide-arrow cursor-pointer"
                                                                      data-toggle="dropdown" aria-haspopup="true"
                                                                      aria-expanded="false" role="menu">
                                                                </span>
                                                        <div class="dropdown-menu" x-placement="bottom-start">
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
                                                    <td class="border">
                                                        {$key+1}
                                                    </td>
                                                    <td class="border">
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
                                                               value="{$item.id}"
                                                               type="hidden"
                                                               readonly
                                                               name="productList[{$key+1}][productId]"/>
                                                    </td>
                                                    <td class="border">
                                                        <select
                                                                class="form-control product_child_id select2"
                                                                name="productList[{$key+1}][product_child_id]"
                                                                disabled>
                                                            <option value="">واحد اصلی</option>
                                                        </select>
                                                        <input
                                                                type="hidden"
                                                                class="product_unit_id"
                                                                name="productList[{$key+1}][unit_id]"
                                                                value="{$item.unit_id|default:''}"
                                                        >
                                                    </td>
                                                    <td class="border">
                                                        <input class="form-control product_amount" dir="ltr"
                                                               value="{$numberNormalizer->floatNumberFormat($item.amount)}"
                                                               {if !$getData|default:null}readonly{/if} required
                                                               id="" name="productList[{$key+1}][product_amount]"/>
                                                    </td>
                                                    <td class="border">
                                                        <input class="form-control product_unit_price"
                                                               {if !$getData|default:null}readonly{/if}
                                                               required id="" dir="ltr"
                                                               value="{$numberNormalizer->floatNumberFormat($item.unit_price)}"
                                                               name="productList[{$key+1}][product_unit_price]"/>
                                                    </td>
                                                    <td class="border">
                                                        <div class="input-group">
                                                            <input class="form-control text-center productSumRowWithOutDiscount"
                                                                   type="hidden"
                                                                   value="{$item.amount * $item.unit_price_edit}"
                                                                   readonly
                                                                   id="" name="">
                                                            <input class="form-control text-center productSumRow"
                                                                   value="{$numberNormalizer->floatNumberFormat($item.total_product_price)}"
                                                                   readonly id="" name="">
                                                            <div class="input-group-append">
                                                                <span class="input-group-text font-small-2">ریال</span>
                                                            </div>
                                                        </div>
                                                        <input class="form-control discountType" type="hidden"
                                                               readonly placeholder="نوع تحفیف"
                                                               value="{($item.discount_type != 'noDiscount')?$item.discount_type:null}"
                                                               name="productList[{$key+1}][discount_type]">
                                                        <div class="input-group" style="margin-top: 3px">
                                                            <div class="input-group-append">
                                                                <span class="input-group-text font-small-2">واحد تخفیف</span>
                                                            </div>
                                                            <input class="form-control discountUnitAmount text-center"
                                                                   readonly placeholder="واحد تخفیف"
                                                                   value="{$numberNormalizer->floatNumberFormat($item.discount_unit_amount)}"
                                                                   name="productList[{$key+1}][discount_unit_amount]">
                                                        </div>
                                                        <div class="input-group" style="margin-top: 3px">
                                                            <div class="input-group-append">
                                                                <span class="input-group-text font-small-2">مجموع تخفیف</span>
                                                            </div>
                                                            <input class="form-control discountAmount text-center"
                                                                   readonly placeholder="مجموع تخفیف"
                                                                   value="{$numberNormalizer->floatNumberFormat($item.discount_amount)}"
                                                                   name="productList[{$key+1}][discount_amount]">
                                                            <div class="input-group-append">
                                                                <span class="input-group-text font-small-2">ریال</span>
                                                            </div>
                                                        </div>
                                                        <div class="input-group" style="margin-top: 3px">
                                                            <div class="input-group-append">
                                                                                                            <span class="input-group-text font-small-2">
                                                                                                                قیمت واحد پس از تخفیف
                                                                                                            </span>
                                                            </div>
                                                            <input class="form-control text-center unitPriceAfterDiscount"
                                                                   value="{$numberNormalizer->floatNumberFormat($item.total_unit_price)}"
                                                                   readonly placeholder="قیمت واحد پس از تخفیف"
                                                                   name="productList[{$key+1}][unit_price_after_discount]">
                                                            <div class="input-group-append">
                                                      <span class="input-group-text font-small-2">
                                                          ریال
                                                      </span>
                                                            </div>
                                                        </div>
                                                    </td>
                                                    <td class="border">
                                                        <div class="dropup">
                                                    <span class="bx bx-dots-vertical-rounded font-medium-3 dropdown-toggle nav-hide-arrow cursor-pointer"
                                                          data-toggle="dropdown"
                                                          aria-haspopup="true"
                                                          aria-expanded="false"
                                                          role="menu">
                                                    </span>
                                                            <div class="dropdown-menu" x-placement="bottom-start">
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
                                                <div class="d-flex flex-column justify-content-end">
                                                    <button type="button"
                                                            class="btn btn-sm btn-primary btn-icon glow"
                                                            id="addProductButton">
                                                        <i class="bx bx-plus"></i>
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
                </div>
                <div class="col-md-4 pl-md-0">
                    <div class="card border">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="table-responsive">
                                    <table class="table">
                                        <thead class="thead-dark">
                                        <tr>
                                            <th class="border text-center" colspan="2">
                                                مجموع
                                            </th>
                                        </tr>
                                        </thead>
                                        <tbody>
                                        <tr>
                                            <td>جمع</td>
                                            <td class="text-right">
                                                <span id="sumAllProductRow" dir="rtl">0</span><span> ریال</span>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>تخفیف</td>
                                            <td class="text-right">
                                                <span id="sumAllDiscountRow" dir="rtl">0</span><span> ریال</span>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>جمع خالص</td>
                                            <td class="text-right">
                                                <span id="netSumAllProductRow" dir="rtl">0</span><span> ریال</span>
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
                                                <td class="text-right">
                                                             <span id="{$item.identifier|default:''}_tr" dir="rtl">
                                                                 {$calculate|number_format:0:'.':','}
                                                             </span>
                                                    <span> ریال</span>
                                                </td>
                                            </tr>
                                        {/foreach}
                                        </tbody>
                                        <tfoot>
                                        <tr class="border-top">
                                            <td>جمع کل</td>
                                            <td class="text-right">
                                                <span id="finalSum" dir="rtl">0</span><span> ریال</span>
                                            </td>
                                        </tr>
                                        </tfoot>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="card border" style="margin-top: 3px">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="table-responsive">
                                    <table class="table table-hover table-striped text-center">
                                        <thead class="thead-dark">
                                        <tr>
                                            <th class="border text-center" colspan="2">
                                                اعمال محاسبات
                                            </th>
                                        </tr>
                                        </thead>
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
                                                <td class="border">{$item.title}</td>
                                                <td class="border">
                                                    <div class="custom-control custom-switch custom-switch-success">
                                                        <input type="checkbox"
                                                               name="chargesDeductionCheckBox[{$item.identifier}]"
                                                               value="{$item.identifier}"
                                                               class="custom-control-input chargesDeductionCheckBox"
                                                               data-merge="{$item.netSumMerge}"
                                                               data-coefficient="{$item.coefficient}"
                                                               data-identifier="{$item.identifier}"
                                                               {if $isChecked}checked{/if}
                                                               id="chargesDeduction_{$item.charges_deduction_id}">

                                                        <label class="custom-control-label"
                                                               for="chargesDeduction_{$item.charges_deduction_id}">
                                                            <span class="switch-icon-left"><i
                                                                        class="bx bx-check"></i></span>
                                                            <span class="switch-icon-right"><i
                                                                        class="bx bx-x"></i></span>
                                                        </label>
                                                    </div>
                                                </td>
                                            </tr>
                                        {/foreach}
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="card border" style="margin-top: 3px">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="table-responsive">
                                    <table class="table table-striped table-hover text-center">
                                        <thead class="thead-dark">
                                        <tr>
                                            <th class="border text-center" colspan="2">
                                                معرف
                                            </th>
                                        </tr>
                                        </thead>
                                        <tbody>
                                        <tr>
                                            <td>معرف</td>
                                            <td>
                                                <select class="form-control select2" id="marketer_id"
                                                        name="marketer_id">
                                                    <option selected disabled>یک بازاریاب را انتخاب کنید</option>
                                                    {foreach $marketers|default:[] as $item}
                                                        <option data-percent="{$item.commissionPercentage}"
                                                                value="{$item.id}" {($priceSuggestionData.marketer_id|default:'' == $item.id)?'selected':''} {($getData.marketer_id|default:null == $item.id)?'selected':''}>{$item.marketer_full_name|default:'بدون نام'}</option>
                                                    {/foreach}
                                                </select>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>درصد</td>
                                            <td id="marketer_percent">{$getData.marketer_commission|default:0}</td>
                                        </tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="card border" style="margin-top: 3px">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="table-responsive">
                                    <table class="table">
                                        <thead class="thead-dark">
                                        <tr>
                                            <th class="border text-center" colspan="2">
                                                لوکیشن
                                            </th>
                                        </tr>
                                        </thead>
                                        <tbody>
                                        <tr>
                                            <td>کشور</td>
                                            <td>
                                                <select class="form-control select2" id="country_id" name="country_id">
                                                    <option selected disabled>کشور را انتخاب کنید</option>
                                                    {foreach $country as $item}
                                                        <option value="{$item.id}"
                                                                {if $priceSuggestionData.country_id|default:null == $item.id}selected{/if}
                                                                {if $getData.country_id|default:null == $item.id}selected{/if}
                                                        >{$item.persian_title}</option>
                                                    {/foreach}
                                                </select>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>استان</td>
                                            <td>
                                                <select class="form-control select2" id="state_id" name="state_id">
                                                    <option selected disabled>استان را انتخاب کنید</option>
                                                    {foreach $state as $item}
                                                        <option value="{$item.id}"
                                                                {if $priceSuggestionData.state_id|default:null == $item.id}selected{/if}
                                                                {if $getData.state_id|default:null == $item.id}selected{/if}
                                                        >{$item.title}</option>
                                                    {/foreach}
                                                </select>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>شهر</td>
                                            <td>
                                                <select class="form-control select2" id="city_id" name="city_id">
                                                    <option selected disabled>شهر را انتخاب کنید</option>
                                                    {foreach $cities as $item}
                                                        <option value="{$item.id}"
                                                                {if $priceSuggestionData.city_id|default:null == $item.id}selected{/if}
                                                                {if $getData.city_id|default:null == $item.id}selected{/if}
                                                        >{$item.title}</option>
                                                    {/foreach}
                                                </select>
                                            </td>
                                        </tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="card border" style="margin-top: 3px">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="table-responsive">
                                    <table class="table">
                                        <thead class="thead-dark">
                                        <tr>
                                            <th class="border text-center" colspan="2">
                                                تحویل
                                            </th>
                                        </tr>
                                        </thead>
                                        <tbody>
                                        <tr>
                                            <td>تحویل در</td>
                                            <td>
                                                <div class="input-group">
                                                    <input class="form-control" type="number" id="delivery_date"
                                                           name="delivery_date"
                                                           value="{$getData.delivery_date|default:''}">
                                                    <div class="input-group-append">
                                                        <span class="input-group-text">روز</span>
                                                    </div>
                                                </div>
                                            </td>
                                        </tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>