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
                    {$buttonHelper->reloadAndBackButton()}
                </div>
                <hr>
                <div class="card-content">
                    <div class="card-body">
                        <form action="edit/{$getData->id}" method="post" enctype="multipart/form-data">
                            {$csrf->csrfTokenInput()}
                            <div class="row">
                                <div class="col-md-2">
                                    <label>نام واحد</label>
                                    <input class="form-control" name="unite_name" value="{$getData->unite_name}">
                                </div>
                                <div class="col-md-2">
                                    <label>شناسه واحد</label>
                                    <input class="form-control" name="unit_symbol" value="{$getData->unit_symbol}">
                                </div>
                                <div class="col-md-8">
                                    <label>فرمول</label>
                                    <input class="form-control" name="unit_formula" value="{$getData->unit_formula}">
                                </div>
                            </div>
                            <div class="col-12 d-flex flex-sm-row flex-column justify-content-end mt-1">
                                <button type="submit"
                                        class="btn btn-success glow btn-sm">
                                    ویرایش {$singleName}</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
{include 'sections/footer.tpl'}