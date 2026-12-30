{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<div class="app-content content">
    <div class="content-overlay"></div>
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="card shadow">
                    <div class="card-header">
                        <h4 class="card-title">{$pluralName}</h4>
                        <div class="heading-elements">
                            {$buttonHelper->reloadButton()}
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-12">
                {foreach $list as $item}
                    {if empty($item.OfficialInvoicesAction.trade_comprehensive_code) || empty($item.OfficialInvoicesAction.tax_code)}
                        <div class="card shadow" style="margin-top: 10px">
                            <div class="card-header border-bottom d-flex justify-content-end">
                                {if $item.proformaInvoice.need_factor != 1}
                                    <h6 dir="rtl"><code>مشتری تمایل به دریافت فاکتور ندارد</code></h6>
                                {/if}
                                {if $item.proformaInvoice.sample_invoice == 1}
                                    <h6 dir="rtl"><code>پیشفاکتور نمونه است</code></h6>
                                {/if}
                                <h6 dir="rtl"> کد : <code>{$item.id}</code></h6>
                            </div>
                            <div class="card-content">
                                <div class="card-body">
                                    <div class="table-responsive" style="margin-top: 6px">
                                        <table class="table table-hover table-striped text-center tableDataShow"
                                               id="table"
                                               style="background-color: #fff;border-radius: 5px;">
                                            <thead class="thead-dark">
                                            <tr>
                                                <th class="border" colspan="2">شماره قرارداد :
                                                    <a target="_blank"
                                                       href="/ProformaInvoice/process/{$item.proformaInvoice.id}">
                                                        <code>{$item.proformaInvoice.invoice_number}</code>
                                                    </a>
                                                </th>
                                                <th class="border">برند :
                                                    <code>{$item.proformaInvoice.brand.label}</code>
                                                </th>
                                                <th class="border">تاریخ قرارداد :
                                                    <code>{$item.proformaInvoice.contract.actionCreatedDate}</code></th>
                                                <th class="border" colspan="3">خریدار :
                                                    <code>{$item.proformaInvoice.contact.contactFullName}</code></th>
                                                <th class="border" colspan="2">کدملی :
                                                    <code>{$item.proformaInvoice.contact.national_code}</code></th>
                                                <th class="border" colspan="2">شرکت :
                                                    <code>{$item.proformaInvoice.company.company_name|default:''}</code>
                                                </th>
                                                <th class="border" colspan="2">شناسه ملی شرکت :
                                                    <code>{$item.proformaInvoice.company.national_ID|default:''}</code>
                                                </th>
                                                <th class="border" colspan="2">شناسه اقتصادی :
                                                    <code>{$item.proformaInvoice.company.economic_code|default:''}</code>
                                                </th>
                                            </tr>
                                            <tr>
                                                <th class="border">شناسه جامع تجارت</th>
                                                <th class="border">شناسه کالا مالیاتی</th>
                                                <th class="border">شناسه کالا هاترا</th>
                                                <th class="border">عنوان کالا</th>
                                                <th class="border">مقدار خروج</th>
                                                <th class="border">قیمت واحد</th>
                                                <th class="border">لیتر</th>
                                                <th class="border">تعداد در کارتن</th>
                                                <th class="border">مقدار (جامع تجارت)</th>
                                                <th class="border">مبلغ (جامع تجارت)</th>
                                                <th class="border">مقدار (مودیان)</th>
                                                <th class="border">مبلغ (مودیان)</th>
                                                <th class="border">مبلغ تخفیف</th>
                                                <th class="border">مبلغ کل</th>
                                                <th class="border">ارزش افزوده</th>
                                            </tr>
                                            </thead>
                                            <tbody>

                                            {foreach $item.productExitPartItems as $product}

                                                {* اطلاعات فاکتور *}
                                                {assign var='invoiceProduct' value=$product.productPartItem.invoiceProduct|default:null}

                                                {* اطلاعات مالیات *}
                                                {assign var='tax' value=$product.invoice_sum_tax_details|json_decode:true}

                                                {* قیمت واحد: ابتدا قیمت ویرایش‌شده، سپس قیمت اصلی *}
                                                {assign var='unitPrice' value=''}

                                                {if isset($invoiceProduct.unit_price_edit) && $invoiceProduct.unit_price_edit != ''}
                                                    {assign var='unitPrice' value=$invoiceProduct.unit_price_edit}
                                                {elseif isset($invoiceProduct.unit_price)}
                                                    {assign var='unitPrice' value=$invoiceProduct.unit_price}
                                                {/if}

                                                {* تشخیص محصول فرعی *}
                                                {assign var='isChild' value=false}

                                                {if !empty($invoiceProduct.product_child_id)}
                                                    {assign var='isChild' value=true}
                                                {/if}

                                                {* دریافت نام محصول *}
                                                {assign var='productLabel' value=''}

                                                {if $isChild}
                                                    {if isset($invoiceProduct.productChild.label)}
                                                        {assign var='productLabel' value=$invoiceProduct.productChild.label}
                                                    {/if}
                                                {else}
                                                    {if isset($invoiceProduct.product.label)}
                                                        {assign var='productLabel' value=$invoiceProduct.product.label}
                                                    {/if}
                                                {/if}

                                                {* استخراج لیتر *}
                                                {assign var='litr' value=0}

                                                {if preg_match('/\d+(?:\.\d+)?L\b/i', $productLabel)}
                                                    {assign var='litr' value=$productLabel|regex_replace:'/^.*?(\d+(?:\.\d+)?)L.*/i':'$1'}
                                                {/if}

                                                {* استخراج تعداد بسته در محصول فرعی *}
                                                {assign var='pack' value=0}

                                                {if $isChild && preg_match('/\d+(?:\.\d+)?PCS\b/i', $productLabel)}
                                                    {assign var='pack' value=$productLabel|regex_replace:'/^.*?(\d+(?:\.\d+)?)PCS.*/i':'$1'}
                                                {/if}

                                                {* محاسبه حجم کل *}
                                                {assign var='totalVolume' value=0}

                                                {if $litr > 0}
                                                    {if $isChild}
                                                        {assign var='totalVolume' value=($litr|floatval) * ($pack|floatval) * ($product.exit_amount|floatval)}
                                                    {else}
                                                        {assign var='totalVolume' value=($litr|floatval) * ($product.exit_amount|floatval)}
                                                    {/if}
                                                {/if}

                                                {*قیمت واحد جامع تجارت*}
                                                {assign var='jameTejarat' value=0}
                                                {assign var='moadian' value=0}
                                                {assign var='moadianPrice' value=0}

                                                {if $isChild}
                                                    {if $litr|intval > 0}
                                                        {assign var="jameTejarat" value=(($unitPrice|floatval) * ($pack|floatval) * ($litr|floatval))|number_format}
                                                        {assign var="moadian" value=(($pack|floatval) * $product.exit_amount|floatval)|number_format}
                                                        {assign var="moadianPrice" value=(($unitPrice|floatval)/($pack|floatval))|number_format}
                                                    {/if}
                                                {else}
                                                    {if $litr|intval > 0}
                                                        {assign var="jameTejarat" value=(($unitPrice|floatval) * ($litr|floatval))|number_format}
                                                        {assign var="moadian" value=(($pack|floatval) * $product.exit_amount|floatval)|number_format}
                                                        {assign var="moadianPrice" value=(($unitPrice|floatval)/($litr|floatval))|number_format}
                                                    {/if}
                                                {/if}
                                                <tr>
                                                    <td class="border">
                                                        {$invoiceProduct.product.trade_comprehensive_code|default:'وارد نشده'}
                                                    </td>

                                                    <td class="border">
                                                        {$invoiceProduct.product.tax_code|default:'وارد نشده'}
                                                    </td>

                                                    <td class="border">
                                                        {$invoiceProduct.product.hotra_code|default:'وارد نشده'}
                                                    </td>

                                                    <td class="border">
                                                        {$productLabel}
                                                    </td>

                                                    <td class="border">
                                                        {$product.exit_amount|default:''}
                                                    </td>

                                                    <td class="border">{$unitPrice|default:0|number_format}</td>
                                                    <td class="border">{$litr}</td>
                                                    <td class="border">{$pack}</td>

                                                    <td class="border">
                                                        {if $litr > 0}
                                                            {$totalVolume|number_format}
                                                        {else}
                                                            -
                                                        {/if}
                                                    </td>

                                                    <td class="border">
                                                        {$jameTejarat}
                                                    </td>

                                                    <td class="border">
                                                        {$moadian}
                                                    </td>

                                                    <td class="border">{$moadianPrice}</td>

                                                    <td class="border">
                                                        {if !empty($invoiceProduct.discount_unit_amount_cash)}
                                                            {$invoiceProduct.discount_unit_amount_cash|number_format}
                                                        {else}
                                                            0
                                                        {/if}
                                                    </td>

                                                    <td class="border">
                                                        {$product.sum_unit_price|default:0|number_format}
                                                    </td>

                                                    <td class="border">
                                                        {if is_array($tax)}
                                                            {foreach $tax as $detail}
                                                                {if $detail.charges_deduction_id|default:'' == 1}
                                                                    {$detail.sum|default:0|number_format}
                                                                {else}
                                                                    0
                                                                {/if}
                                                            {/foreach}
                                                        {else}
                                                            0
                                                        {/if}
                                                    </td>
                                                </tr>
                                            {/foreach}

                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                            <div class="card-footer border-top d-flex justify-content-end">
                                {if !$item.OfficialInvoicesAction.trade_comprehensive_code|default:''}
                                    <button class="btn btn-sm btn-primary taxApplicationButton" data-exit="{$item.id}"
                                            data-type="1"
                                            style="margin-left: 3px">ثبت جامع تجارت
                                    </button>
                                {/if}
                                {if !$item.OfficialInvoicesAction.tax_code|default:''}
                                    <button class="btn btn-sm btn-primary taxApplicationButton" data-exit="{$item.id}"
                                            data-type="2">ثبت مودیان
                                    </button>
                                {/if}
                            </div>
                        </div>
                    {/if}
                {/foreach}

            </div>
        </div>
    </div>
</div>


{include 'sections/footer.tpl'}