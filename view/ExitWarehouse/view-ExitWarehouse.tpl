{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<div class="app-content content">
    <div class="content-overlay"></div>
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}

        <div class="row">
            <div class="col-md-12">
                <div class="card">
                    <div class="card-header">
                        <h4 class="card-title">جزئیات سند خروج #{$packageData.id}</h4>
                        <div class="heading-elements">
                            {$buttonHelper->reloadAndBackButton()}
                        </div>
                    </div>
                    <div class="card-content">
                        <div class="card-body">
                            <div class="border rounded p-1 mb-2">
                                <div class="row">
                                    <div class="col-md-6 mb-1">
                                        <small class="text-muted">عنوان سند</small>
                                        <h6 class="mb-0 mt-25">{$packageData.title|default:'بدون عنوان'|escape}</h6>
                                    </div>
                                    <div class="col-md-3 mb-1">
                                        <small class="text-muted">انبار</small>
                                        <h6 class="mb-0 mt-25">
                                            <i class="bx bx-buildings text-primary"></i>
                                            {$packageData.warehouse.ware_house_name|default:'نامشخص'|escape}
                                        </h6>
                                    </div>
                                    <div class="col-md-3 mb-1">
                                        <small class="text-muted">شماره پارت</small>
                                        <div class="mt-25">
                                            {if $packageData.product_part_id}
                                                <span class="badge badge-light-primary">#{$packageData.product_part_id}</span>
                                            {else}
                                                <span class="text-muted">بدون پارت</span>
                                            {/if}
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <small class="text-muted">ثبت‌کننده سند</small>
                                        <div class="mt-25">
                                            {if $packageData.user_id}
                                                {$userHelper->getUserFullName($packageData.user_id)|escape}
                                            {else}
                                                -
                                            {/if}
                                        </div>
                                    </div>
                                    <div class="col-md-3">
                                        <small class="text-muted">تاریخ ثبت سند</small>
                                        <div class="mt-25">
                                            {if $packageData.created_at|default:''}
                                                <span dir="ltr">{jdate("Y/m/d H:i", strtotime($packageData.created_at))}</span>
                                            {else}
                                                -
                                            {/if}
                                        </div>
                                    </div>
                                    <div class="col-md-3">
                                        <small class="text-muted">وضعیت سند</small>
                                        <div class="mt-25">
                                            {if $totalItems == 0}
                                                <span class="badge badge-light-secondary">فاقد محصول</span>
                                            {elseif $completedItems == $totalItems}
                                                <span class="badge badge-light-success">خروج کامل</span>
                                            {elseif $completedItems == 0}
                                                <span class="badge badge-light-warning">در انتظار خروج</span>
                                            {else}
                                                <span class="badge badge-light-primary">خروج بخشی از سند</span>
                                            {/if}
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div class="row mb-2 text-center">
                                <div class="col-md-4 mb-1 mb-md-0">
                                    <div class="border rounded p-1">
                                        <small class="text-muted">تعداد ردیف محصولات</small>
                                        <h4 class="text-primary mb-0 mt-50">{$numberNormalizer->floatNumberFormat($totalItems)}</h4>
                                    </div>
                                </div>
                                <div class="col-md-4 mb-1 mb-md-0">
                                    <div class="border rounded p-1">
                                        <small class="text-muted">خروج انجام شده</small>
                                        <h4 class="text-success mb-0 mt-50">{$numberNormalizer->floatNumberFormat($completedItems)}</h4>
                                    </div>
                                </div>
                                <div class="col-md-4">
                                    <div class="border rounded p-1">
                                        <small class="text-muted">در انتظار خروج</small>
                                        <h4 class="text-warning mb-0 mt-50">{$numberNormalizer->floatNumberFormat($pendingItems)}</h4>
                                    </div>
                                </div>
                            </div>

                            <div class="divider divider-left">
                                <div class="divider-text">محصولات سند خروج</div>
                            </div>
                            <div class="table-responsive">
                                <table class="table table-bordered table-hover table-striped text-center mb-0">
                                    <thead class="thead-dark">
                                    <tr>
                                        <th class="border">#</th>
                                        <th class="border">کد محصول</th>
                                        <th class="border">نام محصول</th>
                                        <th class="border">بسته‌بندی</th>
                                        <th class="border">مقدار</th>
                                        <th class="border">وضعیت خروج</th>
                                        <th class="border">تاریخ خروج قطعی</th>
                                        <th class="border">ثبت‌کننده ردیف</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    {foreach $packageData.exitWarehouseItems as $key => $item}
                                        <tr>
                                            <td class="border">{$numberNormalizer->floatNumberFormat($key + 1)}</td>
                                            <td class="border" dir="ltr">
                                                {$item.product.serial_number|default:'-'|escape}
                                            </td>
                                            <td class="border text-right">
                                                {$item.product.label|default:'محصول نامشخص'|escape}
                                                {if !$item.product}
                                                    <small class="text-muted">#{$item.product_id}</small>
                                                {/if}
                                            </td>
                                            <td class="border">
                                                {if $item.product_child_id}
                                                    <span class="badge badge-light-success text-wrap">
                                                        {$item.productChild.label|default:'بسته‌بندی نامشخص'|escape}
                                                    </span>
                                                    {if $item.productChild.serial_number|default:''}
                                                        <div class="mt-25">
                                                            <small class="text-muted" dir="ltr">{$item.productChild.serial_number|escape}</small>
                                                        </div>
                                                    {/if}
                                                    {if $item.productChild.measurementUnit.label|default:''}
                                                        <div class="mt-25">
                                                            <small class="text-muted">{$item.productChild.measurementUnit.label|escape}</small>
                                                        </div>
                                                    {/if}
                                                {else}
                                                    <span class="badge badge-light-primary">
                                                        {$item.measurementUnit.label|default:'واحد اصلی نامشخص'|escape}
                                                    </span>
                                                {/if}
                                            </td>
                                            <td class="border font-weight-bold">
                                                {$numberNormalizer->floatNumberFormat($item.amount)}
                                            </td>
                                            <td class="border">
                                                {if $item.exit_status}
                                                    <span class="badge badge-light-success">خارج شده</span>
                                                {else}
                                                    <span class="badge badge-light-warning">در انتظار خروج</span>
                                                {/if}
                                            </td>
                                            <td class="border" dir="ltr">
                                                {if $item.exit_status && $item.exit_datetime}
                                                    {jdate("Y/m/d H:i", strtotime($item.exit_datetime))}
                                                {else}
                                                    -
                                                {/if}
                                            </td>
                                            <td class="border">
                                                {if $item.user_id}
                                                    {$userHelper->getUserFullName($item.user_id)|escape}
                                                {else}
                                                    -
                                                {/if}
                                            </td>
                                        </tr>
                                    {foreachelse}
                                        <tr>
                                            <td class="border text-muted" colspan="8">محصولی برای این سند ثبت نشده است.</td>
                                        </tr>
                                    {/foreach}
                                    </tbody>
                                </table>
                            </div>
                            <div class="mt-2">
                                <small class="text-muted">
                                    <i class="bx bx-info-circle"></i>
                                    ردیف‌های در انتظار خروج هنوز خروج قطعی از انبار ندارند. مقدار هر ردیف بر اساس بسته‌بندی همان ردیف نمایش داده می‌شود.
                                </small>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

{include 'sections/footer.tpl'}
