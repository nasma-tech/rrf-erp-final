<div class="erp-exit-address-wrapper">
    {foreach $exitProductData|default:[] as $item}
        {if $item.exitException || ($item.total_sum_part - $item->debtCalculate()) <= 0}
            <form
                    {if $item.addressAnnouncement|default:''}
                        action="/AddressAnnouncement/addressDelete/{$item.addressAnnouncement.id}"
                    {else}
                        action="/AddressAnnouncement/add"
                    {/if}
                    method="post"
                    enctype="multipart/form-data"
                    class="erp-exit-address-form">
                {$csrf->csrfTokenInput()}
                <input type="hidden"
                       name="product_exit_part_id"
                       value="{$item.id}">
                <input type="hidden"
                       name="proforma_invoice_id"
                       value="{$item.proforma_invoice_id}">
                <div class="erp-exit-address-card" data-exitpart="{$item.id}">
                    <div class="erp-exit-address-header">
                        <div class="erp-exit-address-heading">
                            <div class="erp-exit-address-icon">
                                <i class="bx bx-map-pin"></i>
                            </div>
                            <div>
                                <h4>اطلاعات محل آدرس تخلیه بار</h4>
                                <span>ثبت و مدیریت محل تخلیه بار محصول</span>
                            </div>
                        </div>
                        <div class="erp-exit-address-part">
                            <span>شماره پارت</span>
                            <strong>P - {$item.product_part_id}</strong>
                        </div>
                        {if $item.addressAnnouncement && !$item.addressAnnouncement.cargoExit|default:''}
                            <button class="erp-exit-address-delete">
                                <i class="bx bx-trash"></i>
                                <span>حذف آدرس</span>
                            </button>
                        {/if}
                    </div>
                    <div class="erp-exit-address-body">
                        {if $item.addressAnnouncement|default:''}
                            <div class="erp-exit-address-notice erp-exit-address-notice-success">
                                <i class="bx bx-check-circle"></i>
                                <div>
                                    <strong>آدرس این پارت ثبت شده است</strong>
                                    <span>اطلاعات ثبت‌شده در ادامه قابل مشاهده است.</span>
                                </div>
                            </div>
                        {else}
                            <div class="erp-exit-address-notice">
                                <i class="bx bx-info-circle"></i>
                                <span>لطفاً اطلاعات محل تخلیه بار را تکمیل کنید.</span>
                            </div>
                        {/if}
                        <div class="erp-exit-address-grid">
                            <div class="erp-exit-address-field">
                                <label>کشور</label>
                                <select class="form-control select2 country_id"
                                        required
                                        {($item.addressAnnouncement|default:'')?'disabled':''}
                                        name="country_id">
                                    {foreach $countries|default:[] as $country}
                                        <option value="{$country.id}"
                                                {($item.addressAnnouncement.country_id|default:'' == $country.id)?'selected':''}
                                                {($country.id == 102 && !$item.addressAnnouncement.country_id|default:'')?'selected':''}>
                                            {$item.addressAnnouncement.countryData.persian_title|default:$country.persian_title}
                                        </option>
                                    {/foreach}
                                </select>
                            </div>
                            <div class="erp-exit-address-field">
                                <label>استان</label>
                                <select class="form-control select2 state_id"
                                        {($item.addressAnnouncement|default:'')?'disabled':''}
                                        required
                                        name="state_id">
                                    <option selected disabled>یک استان را انتخاب کنید</option>
                                    {foreach $states|default:[] as $state}
                                        <option value="{$state.id}"
                                                {($item.addressAnnouncement.state_id|default:'' == $state.id)?'selected':''}>
                                            {$item.addressAnnouncement.stateData.title|default:$state.title}
                                        </option>
                                    {/foreach}
                                </select>
                            </div>
                            <div class="erp-exit-address-field">
                                <label>شهر</label>
                                <select class="form-control select2 city_id"
                                        required
                                        name="city_id"
                                        {($item.addressAnnouncement|default:'')?'disabled':'disabled'}>
                                    {if $item.addressAnnouncement.city_id|default:''}
                                        <option value="{$item.addressAnnouncement.city_id}">
                                            {$item.addressAnnouncement.cityData.title}
                                        </option>
                                    {/if}
                                </select>
                            </div>
                            <div class="erp-exit-address-field">
                                <label>فایل آدرس</label>
                                {if $item.addressAnnouncement|default:''}
                                    {if $item.addressAnnouncement.address_file}
                                        <div class="erp-exit-address-file-registered"
                                             role="button"
                                             tabindex="0"
                                                {if $item.addressAnnouncement.address_file}
                                             data-image="/Storage/AddressAnnouncement/{$item.addressAnnouncement.id}/{$item.addressAnnouncement.address_file}">
                                            {/if}
                                            <i class="bx bx-file"></i>
                                            <span>مشاهده فایل آدرس</span>
                                            <i class="bx bx-show"></i>
                                        </div>
                                    {else}
                                        <div class="erp-exit-address-file-empty">
                                        <span class="erp-exit-address-file-empty-icon">
                                            <i class="bx bx-file-blank"></i>
                                        </span>
                                            <span>فایل آدرس بارگذاری نشده است</span>
                                        </div>
                                    {/if}
                                {else}
                                    <div class="erp-exit-address-file">
                                        <i class="bx bx-cloud-upload"></i>
                                        <input type="file"
                                               class="form-control address_file"
                                               name="address_file"
                                               accept="image/*,.pdf">
                                    </div>
                                    <small>فرمت‌های مجاز: PDF، JPG و PNG</small>
                                {/if}
                            </div>
                            <div class="erp-exit-address-field erp-exit-address-full">
                                <label>آدرس دقیق محل تخلیه بار</label>
                                <textarea class="form-control address erp-exit-address-textarea"
                                          style="resize:none"
                                          required
                                          rows="4"
                                      {($item.addressAnnouncement|default:'')?'disabled':''}
                                      name="address"
                                          placeholder="آدرس کامل محل تخلیه بار را وارد کنید...">{$item.addressAnnouncement.address|default:''}</textarea>
                            </div>
                        </div>
                    </div>
                    <div class="erp-exit-address-footer">
                        {if $item.addressAnnouncement|default:''}
                            <div class="erp-exit-address-registered">
                                <i class="bx bx-user-check"></i>
                                <span>
                                ثبت شده در
                                <strong>{$item.addressAnnouncement.actionCreatedDate}</strong>
                                ساعت
                                <strong>{$item.addressAnnouncement.actionCreatedTime}</strong>
                                توسط
                                <strong>{$item.addressAnnouncement.userData.full_name}</strong>
                            </span>
                            </div>
                            <div class="erp-exit-address-done">
                                <i class="bx bx-check-circle"></i>
                                ثبت شده
                            </div>
                        {else}
                            <div class="erp-exit-address-hint">
                                <i class="bx bx-shield-check"></i>
                                اطلاعات پس از ثبت ذخیره خواهند شد.
                            </div>
                            <button type="submit" class="btn erp-exit-address-submit">
                                <i class="bx bx-save"></i>
                                ثبت آدرس
                            </button>
                        {/if}
                    </div>
                </div>
            </form>
        {else}
            <div class="erp-exit-address-empty">
                <i class="bx bx-dollar-circle"></i>
                <strong>اطلاعاتی برای نمایش وجود ندارد</strong>
                <span>پارت تسویه نشده است</span>
            </div>
        {/if}

        {foreachelse}
        <div class="erp-exit-address-empty">
            <i class="bx bx-log-out"></i>
            <strong>اطلاعاتی برای نمایش وجود ندارد</strong>
            <span>هنوز پارت خروجی برای اعلام آدرس ثبت نشده است.</span>
        </div>
    {/foreach}
</div>




