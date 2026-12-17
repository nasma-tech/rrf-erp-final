<div class="card shadow stepsCard cc-invoice-step-card active"
     data-step="1"
     id="step_1"
     style="margin-top: 3px"
     dir="rtl">

    <div class="card-content">
        <div class="card-body">

            <!-- Section Header -->
            <div class="cc-invoice-section-heading">
                <div class="cc-invoice-section-icon">
                    <i class="bx bx-file"></i>
                </div>

                <div class="cc-invoice-section-title">
                    <span>اطلاعات اولیه</span>
                    <small>اطلاعات پایه پیش‌فاکتور را وارد کنید</small>
                </div>
            </div>

            <div class="cc-invoice-basic-fields">

                <!-- Hidden Fields -->
                <div class="cc-invoice-hidden-fields">
                    <input name="contact_id"
                           readonly
                           type="hidden"
                           value="{$priceSuggestionData.contact_id|default:$getData.contact_id}">

                    <input name="price_suggestion_id"
                           readonly
                           type="hidden"
                           value="{$priceSuggestionData.id|default:$getData.price_suggestion_id}">

                    <input name="contact_project_followup_id"
                           readonly
                           type="hidden"
                           value="{$priceSuggestionData.followUpData.id|default:$getData.contact_project_followup_id}">
                </div>

                <!-- Sales Team -->
                <div class="cc-invoice-field cc-invoice-field-team">
                    <label for="sale_team_id">انتخاب تیم فروش</label>

                    <select class="form-control select2"
                            id="sale_team_id"
                            name="sale_team_id">
                        <option selected disabled>یک تیم را انتخاب کنید</option>

                        {foreach $salesTeam|default:[] as $item}
                            <option value="{$item.id}"
                                    {($priceSuggestionData.sale_team_id|default:'' == $item.id)?'selected':''}
                                    {($getData.sale_team_id|default:null == $item.id)?'selected':''}>
                                {$item.team_title}
                            </option>
                        {/foreach}
                    </select>
                </div>

                <!-- Customer -->
                <div class="cc-invoice-field cc-invoice-field-customer">
                    <label for="contact_name">مشتری</label>

                    <div class="cc-invoice-customer-group">

                        <div class="cc-invoice-input-icon cc-invoice-customer-input">
                            <i class="bx bx-user"></i>

                            <input class="form-control"
                                   required
                                   readonly
                                   id="contact_name"
                                   value="{$priceSuggestionData.contactData.first_name|default:$getData.contact.first_name} {$priceSuggestionData.contactData.last_name|default:$getData.contact.last_name}">
                        </div>
                        <a class="cc-invoice-icon-button"
                           href="/CustomerContactInformation/contactDetail/{$priceSuggestionData.contact_id}"
                           id="editCustomerButton"
                           type="button"
                           data-toggle="tooltip"
                           data-placement="top"
                           title="ویرایش اطلاعات مشتری">
                            <i class="bx bx-edit-alt"></i>
                        </a>

                    </div>
                </div>

                <!-- Customer Company -->
                <div class="cc-invoice-field cc-invoice-field-company">
                    <label for="customer_company_title">شرکت مشتری</label>

                    <div class="cc-invoice-company-group">

                        <button class="cc-invoice-icon-button"
                                id="quickAddCustomerCompanyButton"
                                type="button"
                                data-toggle="tooltip"
                                data-placement="top"
                                title="افزودن شرکت">
                            <i class="bx bx-plus"></i>
                        </button>

                        <div class="cc-invoice-input-icon cc-invoice-company-input">
                            <i class="bx bx-buildings"></i>

                            <input type="text"
                                   class="form-control"
                                   id="customer_company_title"
                                   readonly
                                    {if $customerCompany|default:''}
                                        value="{$customerCompany.national_ID|default:''} - {$customerCompany.company_name|default:''}"
                                    {/if}
                                   placeholder="انتخاب نشده است">
                        </div>

                        <button class="cc-invoice-icon-button"
                                id="searchCustomerCompanyButton"
                                type="button"
                                data-toggle="tooltip"
                                data-placement="top"
                                title="جستجوی شرکت">
                            <i class="bx bx-search"></i>
                        </button>

                    </div>

                    <input readonly="readonly"
                           id="customer_company_id"
                           value="{$getData.company_id|default:''}"
                           name="customer_company_id"
                           type="hidden">
                </div>

                <!-- Issue Date -->
                <div class="cc-invoice-field cc-invoice-field-date">
                    <label for="invoice_issue_date">تاریخ صدور</label>

                    <div class="cc-invoice-input-icon">
                        <i class="bx bx-calendar"></i>

                        <input class="form-control"
                               id="invoice_issue_date"
                               value="{jdate("Y/m/d")}"
                               readonly="readonly">
                    </div>
                </div>

                <!-- Validity -->
                <div class="cc-invoice-field cc-invoice-field-validity">
                    <label for="day_validity">مدت اعتبار</label>

                    <select class="form-control select2"
                            id="day_validity"
                            name="day_validity">
                        {for $i=1 to 30}
                            <option value="{$i}">{$i} روز</option>
                        {/for}
                    </select>
                </div>
                {if !$getData|default:''}
                    <div class="cc-invoice-sample-wrapper">
                        <div class="cc-invoice-sample-content">
                            <div class="cc-invoice-sample-icon">
                                <i class="bx bx-package"></i>
                            </div>
                            <div class="cc-invoice-sample-info">
                                <strong>ارسال نمونه</strong>
                                <span>این پیش‌فاکتور مربوط به ارسال نمونه است</span>
                            </div>
                            <div class="cc-invoice-sample-switch">
                                <input type="checkbox"
                                       value="1"
                                       class="custom-control-input"
                                       name="sample_invoice"
                                       id="sample_invoice">
                                <label for="sample_invoice"></label>
                            </div>
                        </div>
                    </div>
                {/if}
                <div class="cc-invoice-sample-wrapper">
                    <div class="cc-invoice-sample-content">
                        <div class="cc-invoice-sample-icon">
                            <i class="bx bxs-news"></i>
                        </div>
                        <div class="cc-invoice-sample-info">
                            <strong>تمایل به صدور فاکتور</strong>
                            <span>مشتری تمایل به دریافت و ثبت فاکتور دارد</span>
                        </div>
                        <div class="cc-invoice-sample-switch">
                            <input type="checkbox"
                                    {(($getData.need_factor|default:1 == 1)?'checked':'')}
                                   value="1"
                                   class="custom-control-input"
                                   name="need_factor"
                                   id="need_factor">
                            <label for="need_factor"></label>
                        </div>
                    </div>
                </div>

            </div>
        </div>
    </div>
</div>
