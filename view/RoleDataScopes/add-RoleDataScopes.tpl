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
                        {$buttonHelper->reloadAndBackButton()}
                    </div>
                </div>
            </div>
            <div class="col-md-12">
                <form method="post" action="/RoleDataScopes/add" enctype="multipart/form-data">
                    {$csrf->csrfTokenInput()}

                    <div class="role-scope-wrapper">
                        <div class="role-scope-header">
                            <div class="role-scope-title">
                                <span class="role-scope-icon">
                                    <i class="bx bx-shield-alt-2"></i>
                                </span>
                                <div>
                                    <h5>مدیریت سطح دسترسی اطلاعات</h5>
                                    <small>تعیین محدوده دسترسی نقش‌ها به اطلاعات سیستم</small>
                                </div>
                            </div>

                            <span class="role-scope-count" id="rowCounter">
                                ۰ ردیف
                            </span>
                        </div>

                        <div class="role-scope-body">
                            <div class="row" id="mainForm"></div>
                        </div>

                        <div class="role-scope-footer">
                            <button type="button" id="addedRow" class="scope-add-btn">
                                <i class="bx bx-plus"></i>
                                افزودن ردیف
                            </button>

                            <button type="submit" class="scope-submit-btn">
                                <i class="bx bx-check-circle"></i>
                                ثبت {$singleName}
                            </button>
                        </div>

                    </div>

                </form>
            </div>
        </div>
    </div>
</div>

<script>
    const role = {$role|json_encode:JSON_UNESCAPED_UNICODE nofilter};
    const tablesName = {$table|json_encode:JSON_UNESCAPED_UNICODE nofilter};
    const surface = {$surface|json_encode:JSON_UNESCAPED_UNICODE nofilter};
</script>
{include 'sections/footer.tpl'}