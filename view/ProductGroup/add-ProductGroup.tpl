{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<div class="app-content content">
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="card">
                    <div class="card-header">
                        <h4 class="card-title" style="float: right">افزودن {$singleName} جدید</h4>
                        {$buttonHelper->refreshAndBackButton()}
                    </div>
                    <hr>
                    <div class="card-content">
                        <div class="card-body">
                            <form action="/ProductGroup/add" method="post" enctype="multipart/form-data">
                                {$csrf->csrfTokenInput()}
                                <div class="row">
                                    <div class="col-md-3">
                                        <label for="label">عنوان</label>
                                        <input type="text" class="form-control" name="label" id="label" required></div>
                                    <div class="col-md-3">
                                        <label for="category_id">دسته بندی</label>
                                        <select name="category_id" id="category_id" required class="form-control select2">
                                            <option value="" selected disabled>یکی از موارد را انتخاب کنید</option>
                                            {foreach $categories AS $data}
                                                <option value="{$data['id']}">{$data['label']}</option>
                                            {/foreach}
                                        </select>
                                </div>
                                <div class="col-12 d-flex flex-sm-row flex-column justify-content-end mt-1">
                                    <button type="submit"
                                            class="btn btn-sm btn-primary glow">
                                        ثبت {$singleName}</button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>


{include 'sections/footer.tpl'}