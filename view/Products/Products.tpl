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
                            {$buttonHelper->createAndBackButton()}
                        </div>
                    </div>
                    <div class="card-content">
                        <div class="card-body">


                            <ul class="nav nav-tabs nav-justified" id="myTab2" role="tablist">
                                {foreach $getData->groupBy('brand_id') as $brandId => $brandProducts}
                                    <li class="nav-item">
                                        <a class="nav-link {if $brandProducts@first}active{/if}"
                                           id="{$brandId}-tab"
                                           data-toggle="tab"
                                           href="#brand-{$brandId}"
                                           role="tab">
                                            {$brandProducts->first()->brand->label}
                                        </a>
                                    </li>
                                {/foreach}
                            </ul>

                            <div class="tab-content pt-1">
                                {foreach $getData->groupBy('brand_id') as $brandId => $brandProducts}
                                    <div class="tab-pane fade {if $brandProducts@first}show active{/if}"
                                         id="brand-{$brandId}"
                                         role="tabpanel">

                                        <div class="table-responsive">
                                            <table class="table table-hover table-striped tableDataShow">
                                                <thead class="thead-dark">
                                                <tr>
                                                    <th class="border">#</th>
                                                    <th class="border">برند</th>
                                                    <th class="border">کد محصول</th>
                                                    <th class="border">عنوان محصول</th>
                                                    <th class="border">گروه محصول</th>
                                                    <th class="border">جامع تجارت</th>
                                                    <th class="border">کد مالیاتی</th>
                                                    <th class="border">کد هاترا</th>
                                                    <th class="border">عملیات</th>
                                                </tr>
                                                </thead>
                                                <tbody>
                                                {foreach $brandProducts as $key => $product}
                                                    <tr>
                                                        <td class="border text-center">{$key +1}</td>
                                                        <td class="border">{$product->brand->label}</td>
                                                        <td class="border">{$product->serial_number}</td>
                                                        <td class="border">{$product->label}</td>
                                                        <td class="border">{$product->productGroup->label}</td>
                                                        <td class="border">
                                                            <input class="form-control changeCode"
                                                                   data-last="{$product->trade_comprehensive_code|default:''}"
                                                                   value="{$product->trade_comprehensive_code|default:''}"
                                                                   data-type="trade_comprehensive_code"
                                                                   data-id="{$product->id}">
                                                        </td>
                                                        <td class="border">
                                                            <input class="form-control changeCode"
                                                                   data-last="{$product->tax_code|default:''}"
                                                                   value="{$product->tax_code|default:''}"
                                                                   data-type="tax_code"
                                                                   data-id="{$product->id}">
                                                        </td>
                                                        <td class="border">
                                                            <input class="form-control changeCode"
                                                                   data-last="{$product->hotra_code|default:''}"
                                                                   value="{$product->hotra_code|default:''}"
                                                                   data-type="hotra_code"
                                                                   data-id="{$product->id}">
                                                        </td>
                                                        <td class="border text-center">
                                                            {$buttonHelper->mainButton($product->id)}
                                                        </td>
                                                    </tr>
                                                {/foreach}
                                                </tbody>
                                            </table>
                                        </div>
                                    </div>
                                {/foreach}
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

{include 'sections/footer.tpl'}
