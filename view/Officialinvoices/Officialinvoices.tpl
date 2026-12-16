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
                <div class="card shadow" style="margin-top: 3px">
                    <div class="card-content">
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table table-hover table-striped text-center tableDataShow" id="table"
                                       style="background-color: #fff;border-radius: 5px;">
                                    <thead class="thead-dark">
                                    <tr>
                                        <th class="border">شماره قرارداد</th>
                                        <th class="border">برند</th>
                                        <th class="border">تاریخ قرارداد</th>
                                        <th class="border">خریدار</th>
                                        <th class="border">کدملی</th>
                                        <th class="border">شرکت</th>
                                        <th class="border">شناسه ملی شرکت</th>
                                        <th class="border">شناسه اقتصادی</th>
                                        <th class="border">شماره تماس</th>
                                        <th class="border">شناسه جامع تجارت</th>
                                        <th class="border">شناسه کالا مالیاتی</th>
                                        <th class="border">شناسه کالا هاترا</th>
                                        <th class="border">عنوان کالا</th>
                                        <th class="border">مقدار</th>
                                        <th class="border">مبلغ واحد</th>
                                        <th class="border">مبلغ تخفیف</th>
                                        <th class="border">مبلغ کل</th>
                                        <th class="border">ارزش افزوده</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    {foreach $exitPartItems as $item}
                                        {assign var="decodeTax" value=json_decode($item.invoice_sum_tax_details,true)}
                                        <tr>
                                            <td class="border">{$item.productPartItem.invoiceProduct.proformaInvoice.invoice_number}</td>
                                            <td class="border">{$item.productPartItem.invoiceProduct.proformaInvoice.brand.label}</td>
                                            <td class="border">{$item.productPartItem.invoiceProduct.proformaInvoice.contract.createContractDate}</td>
                                            <td class="border">{$item.productPartItem.invoiceProduct.proformaInvoice.contact.contactFullName}</td>
                                            <td class="border">{$item.productPartItem.invoiceProduct.proformaInvoice.contact.national_code|default:'-'}</td>
                                            <td class="border">{$item.productPartItem.invoiceProduct.proformaInvoice.company.company_name|default:'-'}</td>
                                            <td class="border">{$item.productPartItem.invoiceProduct.proformaInvoice.company.national_ID|default:'-'}</td>
                                            <td class="border">{$item.productPartItem.invoiceProduct.proformaInvoice.company.economic_code|default:'-'}</td>
                                            <td class="border">{$item.productPartItem.invoiceProduct.proformaInvoice.contact.contactPhones->first()->phone_number|default:'-'}</td>
                                            <td class="border">-</td>
                                            <td class="border">-</td>
                                            <td class="border">-</td>
                                            <td class="border">{$item.productPartItem.invoiceProduct.product.productFullLabel}</td>
                                            <td class="border">{number_format($item.exit_amount|default:0)}</td>
                                            <td class="border">{number_format($item.productPartItem.invoiceProduct.total_unit_price|default:0)}</td>
                                            <td class="border">{number_format($item.productPartItem.invoiceProduct.discount_amount|default:0)}</td>
                                            <td class="border">{number_format($item.productPartItem.invoiceProduct.total_product_price|default:0)}</td>
                                            <td class="border">
                                                {foreach $decodeTax as $detail}
                                                    {if $detail['charges_deduction_id'] == 1}
                                                        {number_format($detail['sum'])}
                                                    {/if}
                                                {/foreach}
                                            </td>
                                        </tr>
                                    {/foreach}
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                    <div class="card-footer border-top d-flex justify-content-center">
                        <small class="font-size-xsmall">لیست اطلاعات {$pluralName}</small>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>


{include 'sections/footer.tpl'}