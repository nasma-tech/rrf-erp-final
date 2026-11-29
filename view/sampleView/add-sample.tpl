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
                        <h4 class="card-title" style="float: right">افزودن {$singleName} جدید</h4>
                        {$buttonHelper->refreshAndBackButton()}
                    </div>
                </div>
            </div>
            <div class="col-md-12">
                <form action="" enctype="multipart/form-data">
                    {$csrf->csrfTokenInput()}
                    <div class="card shadow" style="margin-top: 3px">
                        <div class="card-content">
                            <div class="card-body">
                                <div class="row">

                                </div>
                            </div>
                        </div>
                        <div class="card-footer border-top d-flex justify-content-end">
                            <button type="submit"
                                    class="btn btn-primary btn-sm glow">
                                ثبت {$singleName}</button>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>
{include 'sections/footer.tpl'}