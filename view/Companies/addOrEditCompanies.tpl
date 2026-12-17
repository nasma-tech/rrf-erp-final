{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<div class="app-content content">
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="container">
            <div class="row">
                <div class="col-md-12">
                    <div class="card shadow">
                        <div class="card-header">
                            <h4 class="card-title" style="float: right">افزودن {$singleName} جدید</h4>
                            {$buttonHelper->reloadAndBackButton()}
                        </div>
                    </div>
                </div>
                <div class="col-md-12">
                    <form
                            {if !$getData|default:''}
                                action="/Companies/add"
                            {else}
                                action="/Companies/edit/{$getData.id}"
                            {/if}
                            method="post" enctype="multipart/form-data">
                        {$csrf->csrfTokenInput()}
                        <div class="card shadow" style="margin-top: 3px">
                            <div class="card-content">
                                <div class="card-body">
                                    <div class="row">
                                        <div class="col-md-6 mt-2">
                                            <label>عنوان شرکت</label>
                                            <input class="form-control" id="company_name" name="company_name"
                                                   value="{$getData.company_name|default:''}">
                                        </div>
                                        <div class="col-md-3 mt-2">
                                            <label>شناسه ملی</label>
                                            <input class="form-control" id="national_ID" name="national_ID"
                                                   value="{$getData.national_ID|default:''}">
                                        </div>
                                        <div class="col-md-3 mt-2">
                                            <label>تاریخ تاسیس</label>
                                            <input class="form-control" id="establishment_date"
                                                   name="establishment_date"
                                                   value="{$getData.establishment_date|default:''}">
                                        </div>
                                        <div class="col-md-3 mt-2">
                                            <label>وضعیت</label>
                                            <select class="form-control select2" id="company_status"
                                                    name="company_status">
                                                <option value="فعال" {($getData.company_status|default:'' == 'فعال')?'selected':''}>
                                                    فعال
                                                </option>
                                                <option value="غیرفعال" {($getData.company_status|default:'' == 'غیرفعال')?'selected':''}>
                                                    غیرفعال
                                                </option>
                                            </select>
                                        </div>
                                        <div class="col-md-3 mt-2">
                                            <label>کد ثبت</label>
                                            <input class="form-control" id="registration_number"
                                                   name="registration_number"
                                                   value="{$getData.registration_number|default:''}">
                                        </div>
                                        <div class="col-md-3 mt-2">
                                            <label>کد اقتصادی</label>
                                            <input class="form-control" id="economic_code" name="economic_code"
                                                   value="{$getData.economic_code|default:''}">
                                        </div>
                                        <div class="col-md-3 mt-2">
                                            <label>کد پستی</label>
                                            <input class="form-control" id="postal_code" name="postal_code"
                                                   value="{$getData.economic_code|default:''}">
                                        </div>
                                        <div class="col-md-12 mt-2">
                                            <label>آدرس</label>
                                            <textarea class="form-control" id="address" name="address" rows="6"
                                                      style="resize: none">{$getData.address|default:''}</textarea>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="card-footer border-top d-flex justify-content-end">
                                <button type="submit"
                                        class="btn btn-primary btn-sm glow">
                                    ثبت اطلاعات</button>
                            </div>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
{include 'sections/footer.tpl'}