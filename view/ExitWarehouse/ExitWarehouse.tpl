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
                        <h4 class="card-title">لیست {$pluralName}</h4>
                        <div class="heading-elements">
                            {$buttonHelper->reloadAndBackButton()}
                        </div>
                    </div>
                    <div class="card-content">
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table tableDataShow table-hover table-striped text-center"
                                       style="background-color: #fff; border-radius: 5px;">
                                    <thead class="thead-dark">
                                    <tr>
                                        <th class="border">#</th>
                                        <th class="border">شماره سند</th>
                                        <th class="border">عنوان سند</th>
                                        <th class="border">انبار</th>
                                        <th class="border">شماره پارت</th>
                                        <th class="border">تعداد ردیف</th>
                                        <th class="border">وضعیت خروج</th>
                                        <th class="border">ثبت‌کننده</th>
                                        <th class="border">تاریخ ثبت</th>
                                        <th class="border">عملیات</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    {foreach $list as $key => $item}
                                        <tr>
                                            <td class="border">{$numberNormalizer->floatNumberFormat($key + 1)}</td>
                                            <td class="border" data-order="{$item.id}">
                                                <a href="/ExitWarehouse/viewIndex/{$item.id}"
                                                   class="font-weight-bold">#{$item.id}</a>
                                            </td>
                                            <td class="border text-right">{$item.title|default:'بدون عنوان'|escape}</td>
                                            <td class="border">{$item.warehouse.ware_house_name|default:'نامشخص'|escape}</td>
                                            <td class="border">
                                                {if $item.product_part_id}
                                                    <span class="badge badge-light-primary">#{$item.product_part_id}</span>
                                                {else}
                                                    <span class="text-muted">-</span>
                                                {/if}
                                            </td>
                                            <td class="border" data-order="{$item.exit_warehouse_items_count}">
                                                {$numberNormalizer->floatNumberFormat($item.exit_warehouse_items_count)}
                                            </td>
                                            <td class="border">
                                                {if $item.exit_warehouse_items_count == 0}
                                                    <span class="badge badge-light-secondary">فاقد محصول</span>
                                                {elseif $item.completed_items_count == $item.exit_warehouse_items_count}
                                                    <span class="badge badge-light-success">خروج کامل</span>
                                                {elseif $item.completed_items_count == 0}
                                                    <span class="badge badge-light-warning">در انتظار خروج</span>
                                                {else}
                                                    <span class="badge badge-light-primary">خروج بخشی از سند</span>
                                                {/if}
                                                {if $item.exit_warehouse_items_count > 0}
                                                    <div class="mt-50">
                                                        <small class="text-success">
                                                            {$numberNormalizer->floatNumberFormat($item.completed_items_count)}
                                                            خارج شده
                                                        </small>
                                                        <span class="text-muted">|</span>
                                                        <small class="text-warning">
                                                            {$numberNormalizer->floatNumberFormat($item.exit_warehouse_items_count - $item.completed_items_count)}
                                                            در انتظار
                                                        </small>
                                                    </div>
                                                {/if}
                                            </td>
                                            <td class="border">
                                                {if $item.user_id}
                                                    {$userHelper->getUserFullName($item.user_id)|escape}
                                                {else}
                                                    -
                                                {/if}
                                            </td>
                                            <td class="border" dir="ltr"
                                                data-order="{$item.created_at|default:''|escape}">
                                                {if $item.created_at|default:''}
                                                    {jdate("Y/m/d H:i", strtotime($item.created_at))}
                                                {else}
                                                    -
                                                {/if}
                                            </td>
                                            <td class="border">
                                                <a href="/ExitWarehouse/viewIndex/{$item.id}"
                                                   class="btn btn-sm btn-light-primary">
                                                    <i class="bx bx-show"></i>
                                                    مشاهده
                                                </a>
                                            </td>
                                        </tr>
                                    {/foreach}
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

{include 'sections/footer.tpl'}
