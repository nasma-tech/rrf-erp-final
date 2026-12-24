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
                <form method="post" action="/RoleDataScopes/edit/{$getData.id}" enctype="multipart/form-data">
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
                        </div>
                        <div class="role-scope-body">
                            <div class="row" id="mainForm">
                                <div class="col-12 scope-row-item">
                                    <div class="scope-row-card">
                                        <div class="scope-row-header">
                                            <div class="scope-row-heading">
                                                <span class="scope-row-number"></span>
                                                <span>تنظیم دسترسی</span>
                                            </div>
                                        </div>
                                        <div class="scope-row-content">
                                            <div class="row">
                                                <div class="col-lg-3 col-md-6 mb-2">
                                                    <label>
                                                        <i class="bx bx-user"></i>
                                                        نقش
                                                    </label>
                                                    <select class="form-control select2"
                                                            id="role_id"
                                                            name="role_id">
                                                        {foreach $role|default:[] as $item}
                                                            <option value="{$item.id}" {($getData.role_id|default:'' == $item.id)?'selected':''}>{$item.title}</option>
                                                        {/foreach}
                                                    </select>
                                                </div>

                                                <div class="col-lg-4 col-md-6 mb-2">
                                                    <label>
                                                        <i class="bx bx-data"></i>
                                                        مدل (عنوان جدول دیتابیس)
                                                    </label>
                                                    <select class="form-control select2"
                                                            id="module_key"
                                                            name="module_key">
                                                        {foreach $table|default:[] as $tableName}
                                                            <option value="{$tableName}" {($getData.module_key|default:'' == $tableName)?'selected':''}>{$tableName}</option>
                                                        {/foreach}
                                                    </select>
                                                </div>

                                                <div class="col-lg-5 col-md-12 mb-2">
                                                    <label for="scope">
                                                        <i class="bx bx-lock-alt"></i>
                                                        سطح دسترسی به اطلاعات
                                                    </label>
                                                    <select class="form-control select2"
                                                            id="scope"
                                                            name="scope">
                                                        {foreach $surface as $title=>$name}
                                                            <option value="{$title}" {($getData.scope|default:'' == $name)?'selected':''}>{$name}</option>
                                                        {/foreach}
                                                    </select>
                                                </div>

                                            </div>
                                        </div>

                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="role-scope-footer d-flex justify-content-end">
                            <button type="submit" class="scope-submit-btn">
                                <i class="bx bx-check-circle"></i>
                                ویرایش {$singleName}
                            </button>
                        </div>

                    </div>

                </form>
            </div>
        </div>
    </div>
</div>
{include 'sections/footer.tpl'}