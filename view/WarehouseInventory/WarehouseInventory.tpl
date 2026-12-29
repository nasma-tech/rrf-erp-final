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
                        <h4 class="card-title" style="float: right">
                            گزارش {$singleName}
                        </h4>

                        {$buttonHelper->reloadAndBackButton()}
                    </div>

                    <hr>

                    <div class="card-content">
                        <div class="card-body">

                            <form action="/WarehouseInventory/main" method="POST">
                                {$csrf->csrfTokenInput()}
                                <div class="row">

                                    <div class="col-md-3">
                                        <div class="form-group">
                                            <label>انبار</label>

                                            <select name="warehouse_id"
                                                    class="form-control select2">

                                                <option value="">همه انبارها</option>

                                                {foreach $warehouseData as $item}
                                                    <option value="{$item.id}"
                                                            {if $selectedWarehouseId == $item.id}selected{/if}>
                                                        {$item.ware_house_name|escape}
                                                    </option>
                                                {/foreach}

                                            </select>
                                        </div>
                                    </div>

                                    <div class="col-md-3">
                                        <div class="form-group">
                                            <label>برند</label>

                                            <select name="brand_id"
                                                    class="form-control select2">

                                                <option value="">همه برندها</option>

                                                {foreach $brandData as $item}
                                                    <option value="{$item.id}"
                                                            {if $selectedBrandId == $item.id}selected{/if}>
                                                        {$item.label|escape}
                                                    </option>
                                                {/foreach}

                                            </select>
                                        </div>
                                    </div>

                                    <div class="col-md-3">
                                        <div class="form-group">
                                            <label>محصول</label>

                                            <select name="product_id"
                                                    class="form-control select2">

                                                <option value="">همه محصولات</option>

                                                {foreach $productData as $item}
                                                    <option value="{$item.id}"
                                                            {if $selectedProductId == $item.id}selected{/if}>
                                                        {$item.serial_number|escape} - {$item.label|escape}
                                                    </option>
                                                {/foreach}

                                            </select>
                                        </div>
                                    </div>

                                    <div class="col-md-3">
                                        <div class="form-group">
                                            <label>وضعیت موجودی</label>

                                            <select name="inventory_status"
                                                    class="form-control select2">

                                                <option value="">همه وضعیت‌ها</option>

                                                <option value="available"
                                                        {if $selectedInventoryStatus == 'available'}selected{/if}>
                                                    دارای موجودی آزاد
                                                </option>

                                                <option value="unavailable"
                                                        {if $selectedInventoryStatus == 'unavailable'}selected{/if}>
                                                    بدون موجودی آزاد
                                                </option>

                                                <option value="reserved"
                                                        {if $selectedInventoryStatus == 'reserved'}selected{/if}>
                                                    دارای موجودی رزرو شده
                                                </option>

                                                <option value="negative"
                                                        {if $selectedInventoryStatus == 'negative'}selected{/if}>
                                                    موجودی منفی
                                                </option>

                                            </select>
                                        </div>
                                    </div>

                                </div>

                                <div class="d-flex justify-content-end">

                                    <div class="d-flex justify-content-end">

                                        <a href="/WarehouseInventory/main"
                                           class="btn btn-sm btn-light-secondary mr-1">
                                            <i class="bx bx-reset"></i>
                                            حذف فیلترها
                                        </a>

                                        <button type="submit"
                                                class="btn btn-sm btn-primary">
                                            <i class="bx bx-search"></i>
                                            نمایش گزارش
                                        </button>

                                    </div>

                                </div>

                            </form>

                            <hr>

                            {* Report summary *}

                            <div class="border rounded p-2 mb-2">

                                <div class="row text-center">

                                    <div class="col-md-4">
                                        <p class="text-muted mb-1">
                                            تعداد محصولات
                                        </p>

                                        <h4 class="mb-0">
                                            {$numberNormalizer->floatNumberFormat($reportSummary.total_products)}
                                        </h4>
                                    </div>

                                    <div class="col-md-4">
                                        <p class="text-muted mb-1">
                                            ردیف‌های دارای موجودی آزاد
                                        </p>

                                        <h4 class="mb-0 text-success">
                                            {$numberNormalizer->floatNumberFormat($reportSummary.available_items)}
                                        </h4>
                                    </div>

                                    <div class="col-md-4">
                                        <p class="text-muted mb-1">
                                            ردیف‌های بدون موجودی آزاد
                                        </p>

                                        <h4 class="mb-0 text-danger">
                                            {$numberNormalizer->floatNumberFormat($reportSummary.unavailable_items)}
                                        </h4>
                                    </div>

                                </div>

                            </div>

                            {* Inventory report table *}

                            <h5 class="mb-1">موجودی به تفکیک انبار</h5>

                            <div class="table-responsive">

                                <table class="table table-bordered table-hover"
                                       id="warehouseInventoryTable">

                                    <thead class="thead-dark">
                                    <tr class="text-center">
                                        <th rowspan="2" class="border">#</th>
                                        <th rowspan="2" class="border">انبار</th>
                                        <th rowspan="2" class="border">کد محصول</th>
                                        <th rowspan="2" class="border">عنوان محصول</th>
                                        <th rowspan="2" class="border">واحد</th>
{*                                        <th rowspan="2" class="border">ضریب</th>*}
                                        <th colspan="3" class="text-success border">گردش ورود</th>
                                        <th colspan="3" class="text-danger border">گردش خروج</th>
                                        <th rowspan="2" class="border">موجودی فیزیکی</th>
                                        <th rowspan="2" class="border">موجودی رزرو شده</th>
                                        <th rowspan="2" class="border">موجودی آزاد</th>
                                        <th rowspan="2" class="border">معادل واحد اصلی</th>
                                        <th rowspan="2" class="border">وضعیت</th>
                                    </tr>

                                    <tr class="text-center">
                                        <th class="border">ورود واقعی</th>
                                        <th class="border">ورود از تبدیل</th>
                                        <th class="border">مجموع ورود</th>
                                        <th class="border">خروج واقعی</th>
                                        <th class="border">خروج بابت تبدیل</th>
                                        <th class="border">مجموع خروج</th>
                                    </tr>
                                    </thead>

                                    <tbody>

                                    {foreach $reportData as $item}
                                        <tr>
                                            <td class="text-center">
                                                {$numberNormalizer->floatNumberFormat($item@index + 1)}
                                            </td>
                                            <td>
                                                {$item.warehouse_name|escape}
                                            </td>
                                            <td>
                                                {if $item.product_child_id}
                                                    <span class="badge badge-light-success">{$item.serial_number|escape}</span>
                                                {else}
                                                    <span class="badge badge-light-primary">{$item.serial_number|escape}</span>
                                                {/if}
                                            </td>
                                            <td>
                                                {if $item.product_child_id}
                                                    <span class="badge badge-light-success">
                                                        {$item.product_label|escape}
                                                    </span>
                                                {else}
                                                    <span class="badge badge-light-primary">
                                                        {$item.product_label|escape}
                                                    </span>
                                                {/if}
                                            </td>
                                            <td class="text-center">
                                                {if $item.product_child_id}
                                                    <span class="badge badge-light-success">
                                                        {$item.packaging_label|escape} {$item.convert_ratio} عددی
                                                    </span>
                                                {else}
                                                    <span class="badge badge-light-primary">
                                                        {$item.packaging_label|escape}
                                                    </span>
                                                {/if}
                                            </td>
{*                                            <td class="text-center" data-order="{$item.convert_ratio}">*}
{*                                                {$numberNormalizer->floatNumberFormat($item.convert_ratio)}*}
{*                                            </td>*}
                                            <td class="text-center"
                                                data-order="{$item.real_entry}">
                                                {$numberNormalizer->floatNumberFormat($item.real_entry)}
                                            </td>
                                            <td class="text-center text-info"
                                                data-order="{$item.conversion_entry}">
                                                {$numberNormalizer->floatNumberFormat($item.conversion_entry)}
                                            </td>
                                            <td class="text-center font-weight-bold"
                                                data-order="{$item.total_entry}">
                                                {$numberNormalizer->floatNumberFormat($item.total_entry)}
                                            </td>
                                            <td class="text-center"
                                                data-order="{$item.real_exit}">
                                                {$numberNormalizer->floatNumberFormat($item.real_exit)}
                                            </td>
                                            <td class="text-center text-warning"
                                                data-order="{$item.conversion_exit}">
                                                {$numberNormalizer->floatNumberFormat($item.conversion_exit)}
                                            </td>
                                            <td class="text-center font-weight-bold"
                                                data-order="{$item.total_exit}">
                                                {$numberNormalizer->floatNumberFormat($item.total_exit)}
                                            </td>
                                            <td class="text-center font-weight-bold"
                                                data-order="{$item.physical_inventory}">

                                                {$numberNormalizer->floatNumberFormat($item.physical_inventory)}

                                            </td>
                                            <td class="text-center text-warning"
                                                data-order="{$item.total_reserved}">

                                                {$numberNormalizer->floatNumberFormat($item.total_reserved)}

                                            </td>
                                            <td class="text-center font-weight-bold
                                                {if $item.total_remaining > 0}
                                                    text-success
                                                {else}
                                                    text-danger
                                                {/if}"
                                                data-order="{$item.total_remaining}">

                                                {$numberNormalizer->floatNumberFormat($item.total_remaining)}

                                            </td>
                                            <td class="text-center"
                                                data-order="{$item.base_total_remaining}">

                                                {$numberNormalizer->floatNumberFormat($item.base_total_remaining)}
                                                {$item.base_unit|escape}

                                            </td>
                                            <td class="text-center">

                                                {if $item.total_remaining < 0}
                                                    <span class="badge badge-danger">
                                                        مغایرت موجودی
                                                    </span>
                                                {elseif $item.total_remaining > 0}
                                                    <span class="badge badge-light-success">
                                                        موجود
                                                    </span>
                                                {elseif $item.physical_inventory > 0 && $item.total_reserved > 0}
                                                    <span class="badge badge-light-warning">
                                                        رزرو کامل
                                                    </span>
                                                {else}
                                                    <span class="badge badge-light-danger">
                                                        ناموجود
                                                    </span>
                                                {/if}

                                            </td>
                                        </tr>
                                    {/foreach}

                                    </tbody>

                                </table>

                            </div>

                            <hr>

                            <h5 class="mb-1">خلاصه موجودی به تفکیک انبار و محصول</h5>
                            <p class="text-muted">تمام مقادیر هر ردیف بر حسب واحد اصلی همان محصول و بر اساس فیلترهای
                                گزارش محاسبه شده‌اند.</p>

                            <div class="table-responsive">
                                <table class="table table-bordered table-hover" id="warehouseInventorySummaryTable">
                                    <thead class="thead-dark">
                                    <tr class="text-center">
                                        <th rowspan="2">#</th>
                                        <th rowspan="2">انبار</th>
                                        <th rowspan="2">کد محصول</th>
                                        <th rowspan="2">محصول</th>
                                        <th rowspan="2">واحد اصلی</th>
                                        <th colspan="3" class="text-success">گردش ورود</th>
                                        <th colspan="3" class="text-danger">گردش خروج</th>
                                        <th rowspan="2">موجودی فیزیکی</th>
                                        <th rowspan="2">رزرو شده</th>
                                        <th rowspan="2">موجودی آزاد</th>
                                    </tr>
                                    <tr class="text-center">
                                        <th>ورود واقعی</th>
                                        <th>ورود از تبدیل</th>
                                        <th>مجموع ورود</th>
                                        <th>خروج واقعی</th>
                                        <th>خروج بابت تبدیل</th>
                                        <th>مجموع خروج</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    {foreach $inventorySummaryData as $item}
                                        <tr>
                                            <td class="text-center">{$numberNormalizer->floatNumberFormat($item@index + 1)}</td>
                                            <td>{$item.warehouse_name|escape}</td>
                                            <td>{$item.serial_number|escape}</td>
                                            <td>{$item.product_label|escape}</td>
                                            <td class="text-center"><span
                                                        class="badge badge-light-primary">{$item.base_unit|escape}</span>
                                            </td>
                                            <td class="text-center " data-order="{$item.real_entry}">
                                                {$numberNormalizer->floatNumberFormat($item.real_entry)}
                                            </td>
                                            <td class="text-center text-info" data-order="{$item.conversion_entry}">
                                                {$numberNormalizer->floatNumberFormat($item.conversion_entry)}
                                            </td>
                                            <td class="text-center font-weight-bold" data-order="{$item.total_entry}">
                                                {$numberNormalizer->floatNumberFormat($item.total_entry)}
                                            </td>
                                            <td class="text-center " data-order="{$item.real_exit}">
                                                {$numberNormalizer->floatNumberFormat($item.real_exit)}
                                            </td>
                                            <td class="text-center text-warning" data-order="{$item.conversion_exit}">
                                                {$numberNormalizer->floatNumberFormat($item.conversion_exit)}
                                            </td>
                                            <td class="text-center font-weight-bold" data-order="{$item.total_exit}">
                                                {$numberNormalizer->floatNumberFormat($item.total_exit)}
                                            </td>
                                            <td class="text-center font-weight-bold"
                                                data-order="{$item.physical_inventory}">
                                                {$numberNormalizer->floatNumberFormat($item.physical_inventory)}
                                            </td>
                                            <td class="text-center text-warning" data-order="{$item.total_reserved}">
                                                {$numberNormalizer->floatNumberFormat($item.total_reserved)}
                                            </td>
                                            <td class="text-center font-weight-bold {if $item.total_remaining > 0}text-success{elseif $item.total_remaining < 0}text-danger{/if}"
                                                data-order="{$item.total_remaining}">
                                                {$numberNormalizer->floatNumberFormat($item.total_remaining)}
                                            </td>
                                        </tr>
                                    {/foreach}
                                    </tbody>
                                </table>
                            </div>

                            <hr>

                            <div class="border rounded p-2 mb-1">
                                <h5><i class="bx bx-info-circle"></i> راهنمای گزارش موجودی انبار</h5>
                                <p class="mb-1">این گزارش وضعیت فعلی موجودی و گردش ثبت‌شده کالا را به تفکیک انبار، محصول
                                    و بسته‌بندی نمایش می‌دهد.</p>
                                <h6 class="mt-2">واحدها و بسته‌بندی‌ها</h6>
                                <p><span class="badge badge-light-primary">واحد اصلی</span> واحد پایه محصول با ضریب یک
                                    است. <span class="badge badge-light-success">بسته‌بندی</span> واحد فرعی محصول است.
                                    ضریب بسته‌بندی تعداد واحد اصلی در یک بسته را مشخص می‌کند؛ برای مثال کارتن با ضریب ۹
                                    معادل ۹ واحد اصلی است.</p>
                                <h6 class="mt-2">گردش ورود و خروج</h6>
                                <div class="table-responsive">
                                    <table class="table table-sm table-bordered mb-1">
                                        <tbody>
                                        <tr>
                                            <th class="border" scope="row">ورود واقعی</th>
                                            <td>مجموع ورودهای ثبت‌شده به جز ورود ناشی از تبدیل بسته‌بندی.</td>
                                        </tr>
                                        <tr>
                                            <th class="border" scope="row">ورود از تبدیل</th>
                                            <td>مقدار بسته‌بندی تولیدشده از سایر بسته‌بندی‌های همان محصول.</td>
                                        </tr>
                                        <tr>
                                            <th class="border" scope="row">مجموع ورود</th>
                                            <td>ورود واقعی + ورود از تبدیل.</td>
                                        </tr>
                                        <tr>
                                            <th class="border" scope="row">خروج واقعی</th>
                                            <td>مجموع خروج‌های قطعی به جز خروج ناشی از تبدیل بسته‌بندی؛ رزرو در این ستون
                                                نیست.
                                            </td>
                                        </tr>
                                        <tr>
                                            <th class="border" scope="row">خروج بابت تبدیل</th>
                                            <td>مقدار بسته‌بندی مصرف‌شده در عملیات تبدیل.</td>
                                        </tr>
                                        <tr>
                                            <th class="border" scope="row">مجموع خروج</th>
                                            <td>خروج واقعی + خروج بابت تبدیل.</td>
                                        </tr>
                                        <tr>
                                            <th class="border" scope="row">موجودی فیزیکی</th>
                                            <td>مجموع ورود − مجموع خروج.</td>
                                        </tr>
                                        <tr>
                                            <th class="border" scope="row">موجودی رزرو شده</th>
                                            <td>مقدار تخصیص‌یافته که هنوز خروج قطعی نشده است.</td>
                                        </tr>
                                        <tr>
                                            <th class="border" scope="row">موجودی آزاد</th>
                                            <td>موجودی فیزیکی − موجودی رزرو شده.</td>
                                        </tr>
                                        <tr>
                                            <th class="border" scope="row">معادل واحد اصلی</th>
                                            <td>موجودی آزاد هر ردیف × ضریب بسته‌بندی.</td>
                                        </tr>
                                        </tbody>
                                    </table>
                                </div>
                                <h6 class="mt-2">وضعیت موجودی</h6>
                                <p class="mb-1"><span class="badge badge-light-success">موجود</span> موجودی آزاد مثبت
                                    است.</p>
                                <p class="mb-1"><span class="badge badge-light-warning">رزرو کامل</span> موجودی فیزیکی
                                    مثبت است اما تمام آن رزرو شده است.</p>
                                <p class="mb-1"><span class="badge badge-light-danger">ناموجود</span> موجودی آزاد و
                                    فیزیکی صفر است.</p>
                                <p class="mb-1"><span class="badge badge-danger">مغایرت موجودی</span> موجودی آزاد منفی
                                    است و نیاز به بررسی اسناد دارد.</p>
                                <h6 class="mt-2">نحوه مطالعه خلاصه گزارش</h6>
                                <p>در جدول خلاصه، مقادیر هر بسته‌بندی ابتدا در ضریب آن ضرب و سپس فقط برای همان محصول و
                                    همان انبار جمع می‌شوند. جمع محصولات مختلف حتی با نام واحد یکسان انجام نمی‌شود.</p>
                                <p>برای مثال تبدیل ۴۹۵ گالن به ۵۵ کارتن ۹ عددی، ۴۹۵ گالن خروج تبدیل و ۵۵ کارتن ورود
                                    تبدیل ایجاد می‌کند. در خلاصه هر دو معادل ۴۹۵ گالن هستند. حجم تبدیل را از یکی از دو
                                    سمت بخوانید؛ جمع دو سمت باعث دوباره‌شماری می‌شود. در صورت نمایش تمام بسته‌بندی‌ها و
                                    ثابت بودن ضرایب و صحت اسناد، تبدیل داخلی موجودی کل محصول را تغییر نمی‌دهد.</p>
                                <p class="mb-0">خلاصه بر اساس فیلترهای فرم گزارش است، نه جستجو یا صفحه‌بندی محلی
                                    DataTables. فیلتر وضعیت ممکن است بعضی بسته‌بندی‌ها را حذف کند؛ در این صورت خلاصه فقط
                                    ردیف‌های مشمول فیلتر را نشان می‌دهد. ردیف‌های بدون سابقه گردش نمایش داده نمی‌شوند.
                                    معادل‌ها بر اساس ضرایب فعلی بسته‌بندی هستند، نه ضرایب تاریخی زمان تبدیل.</p>
                            </div>


                        </div>
                    </div>

                </div>
            </div>
        </div>

    </div>
</div>

{include 'sections/footer.tpl'}