{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<div class="app-content content">
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="card shadow">
                    <div class="card-header">
                        <h4 class="card-title" style="float: right">{$singleName}</h4>
                        {$buttonHelper->refreshAndBackButton()}
                    </div>
                </div>
            </div>

            <div class="col-lg-8">

                {* Cheque Information *}
                <div class="card shadow-sm cheque-card">
                    <div class="card-header cheque-card-header">
                        <div class="cheque-section-title">
                            <i class="bx bx-detail"></i>
                            <span>اطلاعات اصلی چک</span>
                        </div>
                        <span class="cheque-step">01</span>
                    </div>
                    <div class="card-body">
                        <div class="row">

                            <div class="col-md-6 form-group">
                                <label>شماره چک</label>
                                <div class="cheque-input-icon">
                                    <i class="bx bx-barcode"></i>
                                    <input type="text" name=""
                                           class="form-control"
                                           readonly
                                           value="{$getData.cheque_number}"
                                           placeholder="شماره چک را وارد کنید">
                                </div>
                            </div>

                            <div class="col-md-6 form-group">
                                <label>مبلغ چک (ریال)</label>
                                <div class="cheque-input-icon">
                                    <i class="bx bx-wallet"></i>
                                    <input type="text" name=""
                                           class="form-control"
                                           value="{number_format($getData.cheque_amount)}"
                                           placeholder="مبلغ چک">
                                </div>
                            </div>

                            <div class="col-md-6 form-group">
                                <label>تاریخ سررسید</label>
                                <div class="cheque-input-icon">
                                    <i class="bx bx-calendar"></i>
                                    <input type="text" name=""
                                           class="form-control"
                                           readonly
                                           value="{$getData.depositDate}"
                                           placeholder="تاریخ سررسید">
                                </div>
                            </div>

                            <div class="col-md-6 form-group">
                                <label>صاحب حساب / صادرکننده</label>
                                <div class="cheque-input-icon">
                                    <i class="bx bx-user"></i>
                                    <input type="text" name="owner_name"
                                           class="form-control"
                                           value="{$getData.owner_name|default:''}"
                                            {($getData.owner_name|default:'')?'readonly':''}
                                           placeholder="نام صادرکننده">
                                </div>
                            </div>

                            <div class="col-md-6 form-group">
                                <label>شماره شبا / حساب</label>
                                <input type="text" name="account_number"
                                       class="form-control"
                                       placeholder="شماره حساب یا شبا">
                            </div>

                            <div class="col-md-6 form-group">
                                <label>شناسه صیادی</label>
                                <input type="text" name="sayad_id"
                                       class="form-control"
                                       value="{$getData.sayad_id|default:''}"
                                        {($getData.sayad_id|default:'')?'readonly':''}
                                       placeholder="شناسه ۱۶ رقمی صیادی">
                            </div>

                        </div>
                    </div>
                    <div class="card-footer border-top d-flex justify-content-end">
                        <button class="btn btn-sm btn-primary">بروزرسانی اطلاعات اصلی چک</button>
                    </div>
                </div>

                {* Cheque Status *}
                <div class="card shadow-sm cheque-card">
                    <div class="card-header cheque-card-header">
                        <div class="cheque-section-title">
                            <i class="bx bx-transfer-alt"></i>
                            <span>وضعیت چک</span>
                        </div>
                        <span class="cheque-step">02</span>
                    </div>
                    <div class="card-body">
                        <div class="cheque-status-options">
                            <label class="cheque-status-option">
                                <input type="radio" name="cheque_status" value="pending" checked>
                                <div class="cheque-status-box pending">
                                    <i class="bx bx-time-five"></i>
                                    <strong>در انتظار وصول</strong>
                                    <small>چک هنوز تعیین تکلیف نشده است</small>
                                </div>
                            </label>

                            <label class="cheque-status-option">
                                <input type="radio" name="cheque_status" value="collected">
                                <div class="cheque-status-box collected">
                                    <i class="bx bx-check-circle"></i>
                                    <strong>وصول شده</strong>
                                    <small>مبلغ چک به حساب واریز شده است</small>
                                </div>
                            </label>

                            <label class="cheque-status-option">
                                <input type="radio" name="cheque_status" value="returned">
                                <div class="cheque-status-box returned">
                                    <i class="bx bx-error-circle"></i>
                                    <strong>برگشت خورده</strong>
                                    <small>چک توسط بانک برگشت خورده است</small>
                                </div>
                            </label>

                        </div>

                        <div class="row mt-2">

                            <div class="col-md-6 form-group">
                                <label>تاریخ تعیین وضعیت</label>
                                <input type="text" name="status_date"
                                       class="form-control"
                                       placeholder="تاریخ وصول یا برگشت">
                            </div>

                            <div class="col-md-6 form-group">
                                <label>شماره سند بانکی</label>
                                <input type="text" name="bank_reference"
                                       class="form-control"
                                       placeholder="شماره سند یا پیگیری">
                            </div>

                            <div class="col-12 form-group" id="returnReasonWrapper"
                                 style="display:none">
                                <label>علت برگشت چک</label>
                                <textarea name="return_reason"
                                          class="form-control"
                                          rows="2"
                                          placeholder="علت برگشت چک را وارد کنید"></textarea>
                            </div>

                        </div>
                    </div>
                    <div class="card-footer border-top d-flex justify-content-end">
                        <button class="btn btn-sm btn-primary">ثبت وضعیت چک</button>
                    </div>
                </div>

                {* Destination Bank *}
                <div class="card shadow-sm cheque-card">
                    <div class="card-header cheque-card-header">
                        <div class="cheque-section-title">
                            <i class="bx bx-building-house"></i>
                            <span>اطلاعات بانک مقصد</span>
                        </div>
                        <span class="cheque-step">03</span>
                    </div>
                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-6 form-group">
                                <label>بانک مقصد</label>
                                <select name="destination_bank_id"
                                        class="form-control">
                                    <option value="">انتخاب بانک</option>
                                </select>
                            </div>

                            <div class="col-md-6 form-group">
                                <label>شماره حساب مقصد</label>
                                <input type="text" name="destination_account"
                                       class="form-control"
                                       placeholder="شماره حساب مقصد">
                            </div>

                            <div class="col-md-6 form-group">
                                <label>تاریخ واریز به بانک</label>
                                <input type="text" name="deposit_date"
                                       class="form-control"
                                       placeholder="تاریخ واریز">
                            </div>

                            <div class="col-md-6 form-group">
                                <label>شماره فیش واریزی</label>
                                <input type="text" name="deposit_reference"
                                       class="form-control"
                                       placeholder="شماره فیش">
                            </div>

                        </div>
                    </div>
                    <div class="card-footer border-top d-flex justify-content-end">
                        <button class="btn btn-sm btn-primary">ثبت اطلاعات بانک مقصد</button>
                    </div>
                </div>


                {* Allocated Proformas *}
                <div class="card shadow-sm cheque-card">

                    <div class="card-header cheque-card-header">
                        <div class="cheque-section-title">
                            <i class="bx bx-git-branch"></i>
                            <span>پیش‌فاکتورهای تخصیص‌یافته به چک</span>
                        </div>

                        <span class="cheque-allocation-count">
            0 پیش‌فاکتور
        </span>
                    </div>

                    <div class="card-body">
                        <div class="cheque-allocation-info">
                            <i class="bx bx-info-circle"></i>
                            فهرست پیش‌فاکتورهایی که این چک به آن‌ها تخصیص داده شده است.
                        </div>
                        <div class="table-responsive">
                            <table class="table table-striped table-hover text-center">
                                <thead class="thead-dark">
                                <tr>
                                    <th class="border">شماره پیش‌فاکتور</th>
                                    <th class="border">نام مشتری</th>
                                    <th class="border">تاریخ تخصیص</th>
                                    <th class="border">مبلغ پیش‌فاکتور</th>
                                    <th class="border">مبلغ تخصیص چک</th>
                                    <th class="border">وضعیت</th>
                                </tr>
                                </thead>
                                <tbody>
                                {assign var="sumAllocation" value=0}
                                {foreach $getData.paymentManagement.paymentAllocation|default:[] as $item}
                                    {assign var="sumAllocation" value=$sumAllocation + $item.payment_amount}
                                    <tr>
                                        <td class="border">{$item.proformaInvoice.invoice_number}</td>
                                        <td class="border">{$item.proformaInvoice.contact.contactFullName}</td>
                                        <td class="border">{$item.allocationDate}</td>
                                        <td class="border">{$item.proformaInvoice.invoiceDetail.invoice_sum_total|number_format}</td>
                                        <td class="border">{$item.payment_amount|number_format}</td>
                                        <td class="border">
                                            {if $item.status == 0}
                                                <span class="badge badge-warning">در انتظار تایید</span>
                                            {elseif $item.status == 1}
                                                <span class="badge badge-success">تایید شده</span>
                                            {elseif $item.status == 2}
                                                <span class="badge badge-danger">تایید نشده</span>
                                            {/if}
                                        </td>
                                    </tr>
                                    {foreachelse}
                                    <tr>
                                        <td class="border" colspan="6">هنوز پیش‌فاکتوری به این چک تخصیص داده نشده است
                                            !
                                        </td>
                                    </tr>
                                {/foreach}
                                </tbody>
                            </table>
                        </div>

                        <div class="cheque-allocation-summary">
                            <div>
                                <span>تعداد تخصیص</span>
                                <strong>{$getData.paymentManagement.paymentAllocation->toArray()|count}</strong>
                            </div>

                            <div>
                                <span>مجموع مبلغ تخصیص‌یافته</span>
                                <strong>{$sumAllocation|number_format} ریال</strong>
                            </div>

                            <div>
                                <span>مانده تخصیص چک</span>
                                <strong>{($getData.cheque_amount - $sumAllocation)|number_format} ریال</strong>
                            </div>
                        </div>

                    </div>
                </div>


                {* Description *}
                <div class="card shadow-sm cheque-card">
                    <div class="card-header cheque-card-header">
                        <div class="cheque-section-title">
                            <i class="bx bx-note"></i>
                            <span>توضیحات تکمیلی</span>
                        </div>
                    </div>

                    <div class="card-body">
                        <textarea name="description"
                                  class="form-control"
                                  style="resize: none"
                                  rows="6"
                                  placeholder="توضیحات مربوط به چک..."></textarea>
                    </div>
                </div>

            </div>
            <div class="col-lg-4 pl-lg-0">
                <div class="card shadow-sm cheque-summary-card">
                    <div class="card-body">

                        <div class="cheque-summary-title">
                            <i class="bx bx-pie-chart-alt-2"></i>
                            <span>خلاصه وضعیت چک</span>
                        </div>

                        <div class="cheque-amount-box">
                            <span>مبلغ کل چک</span>
                            <strong id="sidebarChequeAmount">{$getData.cheque_amount|number_format}</strong>
                            <small>ریال</small>
                        </div>

                        <div class="cheque-summary-item">
                            <span>مبلغ تخصیص‌یافته</span>
                            <strong id="sidebarAllocated">{$sumAllocation|number_format} ریال</strong>
                        </div>

                        <div class="cheque-summary-item">
                            <span>مانده تخصیص</span>
                            <strong id="sidebarRemaining">{($getData.cheque_amount - $sumAllocation)|number_format} ریال</strong>
                        </div>


                        <div class="cheque-summary-item">
                            <span>وضعیت چک</span>
                            <strong id="sidebarStatus">در انتظار وصول</strong>
                        </div>

                        <div class="cheque-summary-item">
                            <span>تعداد تخصیص</span>
                            <strong id="sidebarAllocationCount">{$getData.paymentManagement.paymentAllocation->toArray()|count}</strong>
                        </div>

                    </div>
                </div>

                <div class="card shadow-sm cheque-card">
                    <div class="card-header cheque-card-header">
                        <div class="cheque-section-title">
                            <i class="bx bx-shield-alt-2"></i>
                            <span>کنترل‌های مالی</span>
                        </div>
                    </div>

                    <div class="card-body">
                        <div class="cheque-control-item">
                            <i class="bx bx-check-shield"></i>
                            <div>
                                <strong>کنترل مبلغ تخصیص</strong>
                                <small>مجموع تخصیص‌ها نباید بیشتر از مبلغ چک باشد.</small>
                            </div>
                        </div>

                        <div class="cheque-control-item">
                            <i class="bx bxs-bank"></i>
                            <div>
                                <strong>اطلاعات بانک مقصد</strong>
                                <small>بانک و حساب مقصد را برای چک وصول‌شده ثبت کنید.</small>
                            </div>
                        </div>

                        <div class="cheque-control-item">
                            <i class="bx bx-history"></i>
                            <div>
                                <strong>سوابق تغییرات</strong>
                                <small>تغییر وضعیت چک باید در سوابق مالی ثبت شود.</small>
                            </div>
                        </div>
                    </div>
                </div>

            </div>
        </div>
    </div>
</div>

{include 'sections/footer.tpl'}
