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
                            {$buttonHelper->refreshAndAddButton({$singleName})}
                        </div>
                    </div>
                    <div class="card-content">
                        <div class="card-body">
                            <table class="table tableDataShow"
                                   style="background-color: #fff;border-radius: 5px;">
                                <thead class="thead-dark">
                                <tr>
                                    <th class="border">#</th>
                                    <th class="border">انبار</th>
                                    <th class="border">محصول</th>
                                    <th class="border">مقدار مبدا</th>
                                    <th class="border">مقدار مقصد</th>
                                    <th class="border">پیش فاکتور</th>
                                    <th class="border">کاربر</th>
                                    <th class="border">تاریخ - ساعت</th>
                                    <th class="border">عملیات</th>
                                </tr>
                                </thead>
                                <tbody>
                                {foreach $getData as $item}
                                    <tr>
                                        <td class="border">{counter}</td>
                                        <td class="border">{$item->warehouse->ware_house_name}</td>
                                        <td class="border" dir="ltr">{$item->product->serial_number}
                                            - {$item->product->label}</td>
                                        <td class="border">
                                            <div class="input-group">
                                                <input class="form-control" readonly type="text"
                                                       value="{$numberNormalizer->floatNumberFormat($item->source_amount)}">
                                                <div class="input-group-append">
                                                    <span class="input-group-text">{$item->sourceUnit()->label}</span>
                                                </div>
                                            </div>
                                        </td>
                                        <td class="border">
                                            <div class="input-group">
                                                <input class="form-control" readonly type="text"
                                                       value="{$numberNormalizer->floatNumberFormat($item->target_amount)}">
                                                <div class="input-group-append">
                                                    <span class="input-group-text">{$item->targetUnit()->label}</span>
                                                </div>
                                            </div>
                                        </td>
                                        <td class="border">
                                            {if $item.invoice}
                                                <a target="_blank"
                                                   href="/ProformaInvoice/process/{$item.invoice.id}">{$item.invoice.invoice_number|default:''}</a>
                                            {else}
                                                تبدیل مستقیم
                                            {/if}
                                        </td>
                                        <td class="border">
                                            {$userHelper->getUserFullName($item->user_id)}
                                        </td>
                                        <td class="border" dir="ltr">
                                            {jdate("Y/m/d H:i" , strtotime($item->conversion_datetime))}
                                        </td>
                                        <td class="border">
                                            <button type="button"
                                                    class="btn btn-icon rounded-circle btn-warning showDescription"
                                                    data-value="{$item->description}">
                                                <i class="bx bx-show"></i>
                                            </button>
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


{include 'sections/footer.tpl'}