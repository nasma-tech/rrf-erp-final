{foreach $addressData|default:[] as $item}
    <form action="/CargoExit/add" method="post" enctype="multipart/form-data">
        {$csrf->csrfTokenInput()}
        <input type="hidden" name="address_announcement_id" value="{$item.addressAnnouncement.id}">
        <input type="hidden" name="invoiceCargoExit" value="{$getData.id}">
        <div class="card shadow border">
            <div class="card-content">
                <div class="card-body">
                    <div class="row">
                        <div class="col-md-12">
                            <div class="divider divider_center">
                                <div class="divider-text" style="font-size: 12px"> پارت -
                                    P {$item.productParts.id}</div>
                            </div>
                            <div class="table-responsive">
                                <table class="table table-hover table-striped text-center">
                                    <thead class="thead-dark">
                                    <tr>
                                        <th class="border">نام محصول</th>
                                        <th class="border">کد محصول</th>
                                        <th class="border">مقدار</th>
                                        <th class="border">واحد</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    {foreach $item.productExitPartItems as $product}
                                        <tr>
                                            <td class="border">{$saleProcessHelper->productLabelBadge($product.productPartItem.invoiceProduct.id)}</td>
                                            <td class="border">{$saleProcessHelper->productSerialNumberBadge($product.productPartItem.invoiceProduct.id)}</td>
                                            <td class="border">{$product.exit_amount}</td>
                                            <td class="border">{$saleProcessHelper->productUnitBadge($product.productPartItem.invoiceProduct.id)}</td>
                                        </tr>
                                    {/foreach}
                                    </tbody>
                                </table>
                            </div>
                        </div>
                        <div class="col-md-12 exit_main_info" id="exit_main_info_{$item.id}"></div>
                    </div>
                </div>
                {if !$item.addressAnnouncement.cargoExit}
                    <div class="card-footer d-flex justify-content-between border-top">
                        <button class="btn btn-sm btn-light-secondary exitPartInfoAppendButton" type="button"
                                data-part="{$item.id}">افزودن اطلاعات راننده
                        </button>
                        <button class="btn btn-sm btn-light-primary" type="submit">ثبت خروج</button>
                    </div>
                {/if}
            </div>
        </div>
    </form>
    {foreach $item.addressAnnouncement.cargoExit.cargoExitInfo|default:[] as $row}
        <div class="exit_main_info">
            <div class="card shadow border" style="margin-top: 3px">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <h6 class="card-title">اطلاعات راننده</h6>
                    <i class="bx bx-trash text-danger font-medium-3 cursor-pointer removeRowButton"
                       data-cargoexitcarinfo="{$row.id}"></i>
                </div>
                <div class="card-content border-top">
                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-3 mt-2">
                                <label>نام و نام خانوادگی راننده</label>
                                <input class="form-control" readonly value="{$row.driver_full_name}">
                            </div>
                            <div class="col-md-3 mt-2">
                                <label>شماره تماس راننده</label>
                                <input class="form-control" readonly value="{$row.driver_phone}">
                            </div>
                            <div class="col-md-3 mt-2">
                                <label>کدملی راننده</label>
                                <input class="form-control" readonly value="{$row.driver_national_id}">
                            </div>
                            <div class="col-md-3 mt-2">
                                <label>بارنامه</label>
                                <div class="avatar mr-1 avatar-xl">
                                    {if $row.cargo_file}
                                        <img class="showCargoExitCarInfo"
                                             src="/Storage/cargoExit/{$row.cargo_exit_id}/{$row.cargo_file}" alt="">
                                    {else}
                                        فایل یافت نشد
                                    {/if}
                                </div>
                            </div>
                            <div class="col-md-4 mt-2"></div>
                            <div class="col-md-4 mt-2">
                                <div class="ir-plate-wrapper">
                                    <div class="ir-plate">
                                        <div class="ir-plate-country">
                                            <div class="ir-plate-flag">
                                                <span class="ir-flag-green"></span>
                                                <span class="ir-flag-white">
                                                    <i></i>
                                                </span>
                                                <span class="ir-flag-red"></span>
                                            </div>
                                            <div class="ir-plate-country-text">
                                                I.R.<br>
                                                IRAN
                                            </div>
                                        </div>
                                        <div class="ir-plate-main">
                                            <div class="ir-plate-number">
                                                <input
                                                        readonly
                                                        type="text"
                                                        class="ir-plate-input ir-plate-first"
                                                        maxlength="2"
                                                        inputmode="numeric"
                                                        placeholder="--"
                                                        autocomplete="off"
                                                        name=""
                                                        aria-label="دو رقم اول پلاک"
                                                        value="{$row.two_left_digit_plate}"
                                                >

                                                <!-- حرف پلاک -->
                                                <input
                                                        readonly
                                                        type="text"
                                                        class="ir-plate-select"
                                                        maxlength="3"
                                                        inputmode="numeric"
                                                        placeholder="-"
                                                        autocomplete="off"
                                                        value="{$row.license_plate_letter}"
                                                >

                                                <!-- سه رقم آخر -->
                                                <input
                                                        readonly
                                                        type="text"
                                                        class="ir-plate-input ir-plate-last"
                                                        maxlength="3"
                                                        inputmode="numeric"
                                                        placeholder="---"
                                                        autocomplete="off"
                                                        value="{$row.three_digit_plate}"
                                                >

                                            </div>

                                            <span class="ir-plate-screw ir-screw-main-left"></span>
                                            <span class="ir-plate-screw ir-screw-main-right"></span>

                                        </div>

                                        <!-- کد شهر -->
                                        <div class="ir-plate-city">
                                            <div class="ir-plate-city-title">
                                                ایران
                                            </div>
                                            <input
                                                    readonly
                                                    type="text"
                                                    class="ir-plate-city-code"
                                                    maxlength="2"
                                                    inputmode="numeric"
                                                    placeholder="--"
                                                    autocomplete="off"
                                                    name="plate]"
                                                    aria-label="کد شهر"
                                                    value="{$row.two_right_digit_plate}"
                                            >
                                            <span class="ir-plate-screw ir-screw-city"></span>
                                        </div>
                                    </div>
                                </div>

                                <div class="col-md-12">
                                    <div class="divider">
                                        <div class="divider-text">
                                            فایل حواله خروج از انبار
                                        </div>
                                    </div>

                                    <div class="row g-2 justify-content-center">

                                        <button type="button"
                                                class="btn btn-sm btn-primary outboundConfirmFile"
                                                data-cargo_exit_id="{$row.cargo_exit_id}"
                                                data-cargo_exit_car_info_id="{$row.id}"
                                                data-file_user_type="1">

                                            <i class="bx bx-building-house"></i>
                                            انباردار
                                        </button>

                                        <button type="button"
                                                class="btn btn-sm btn-primary ml-1 outboundConfirmFile"
                                                data-cargo_exit_id="{$row.cargo_exit_id}"
                                                data-cargo_exit_car_info_id="{$row.id}"
                                                data-file_user_type="2">

                                            <i class="bx bx-check"></i>
                                            مشتری
                                        </button>

                                    </div>
                                </div>

                            </div>
                            <div class="col-md-4 mt-2"></div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    {/foreach}
    {foreachelse}
    <div class="erp-exit-address-empty">
        <i class="bx bx-map"></i>
        <strong>اطلاعاتی برای نمایش وجود ندارد</strong>
        <span>اعلام آدرس انجام نشده است.</span>
    </div>
{/foreach}


