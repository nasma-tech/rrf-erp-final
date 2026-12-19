{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}
<style>

    /* ================================
       Role Data Scopes
    ================================ */

    .role-scope-wrapper {
        background: #fff;
        border: 1px solid #e8edf3;
        border-radius: 10px;
        overflow: hidden;
        margin-top: 5px;
        box-shadow: 0 3px 14px rgba(20, 43, 73, .045);
    }

    /* Header */

    .role-scope-header {
        background: #142B49;
        color: #fff;
        padding: 17px 22px;
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 12px;
    }

    .role-scope-title {
        display: flex;
        align-items: center;
        gap: 13px;
    }

    .role-scope-icon {
        width: 42px;
        height: 42px;
        background: rgba(255, 255, 255, .12);
        border: 1px solid rgba(255, 255, 255, .15);
        border-radius: 9px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 23px;
    }

    .role-scope-title h5 {
        margin: 0 0 5px;
        font-size: 15px;
        font-weight: 700;
        color: #fff;
    }

    .role-scope-title small {
        color: rgba(255, 255, 255, .7);
        font-size: 11px;
    }

    .role-scope-count {
        background: rgba(255, 255, 255, .12);
        border: 1px solid rgba(255, 255, 255, .15);
        padding: 6px 12px;
        border-radius: 20px;
        font-size: 11px;
        white-space: nowrap;
    }

    /* Body */

    .role-scope-body {
        padding: 20px;
        min-height: 100px;
        background: #f8fafc;
    }

    .role-scope-body #mainForm {
        margin: 0;
    }

    /* Row Card */

    .scope-row-item {
        margin-bottom: 12px;
    }

    .scope-row-item:last-child {
        margin-bottom: 0;
    }

    .scope-row-card {
        background: #fff;
        border: 1px solid #e6ebf1;
        border-radius: 9px;
        overflow: hidden;
        transition: all .2s ease;
    }

    .scope-row-card:hover {
        border-color: #bdcddd;
        box-shadow: 0 4px 13px rgba(20, 43, 73, .055);
    }

    /* Row Header */

    .scope-row-header {
        display: flex;
        align-items: center;
        justify-content: space-between;
        padding: 10px 16px;
        background: #f8fafc;
        border-bottom: 1px solid #edf0f4;
    }

    .scope-row-heading {
        display: flex;
        align-items: center;
        gap: 9px;
        color: #263d58;
        font-size: 12px;
        font-weight: 700;
    }

    .scope-row-number {
        width: 25px;
        height: 25px;
        background: #142B49;
        color: #fff;
        border-radius: 6px;
        display: inline-flex;
        align-items: center;
        justify-content: center;
        font-size: 11px;
    }

    /* Remove Button */

    .scope-remove-btn {
        border: 1px solid #f1dada;
        background: #fff;
        color: #d34b4b;
        border-radius: 6px;
        padding: 5px 10px;
        font-size: 11px;
        display: inline-flex;
        align-items: center;
        gap: 5px;
        cursor: pointer;
        transition: all .2s;
    }

    .scope-remove-btn i {
        font-size: 15px;
    }

    .scope-remove-btn:hover {
        background: #fff1f1;
        border-color: #e7aaaa;
    }

    /* Row Content */

    .scope-row-content {
        padding: 17px 16px 10px;
    }

    .scope-row-content label {
        display: flex;
        align-items: center;
        gap: 6px;
        margin-bottom: 8px;
        color: #42546b;
        font-size: 12px;
        font-weight: 600;
    }

    .scope-row-content label i {
        font-size: 15px;
        color: #71859d;
    }

    .scope-row-content .form-control {
        height: 39px;
        border: 1px solid #dfe5ec;
        border-radius: 6px;
        font-size: 12px;
        color: #263d58;
        background-color: #fff;
        transition: all .2s;
    }

    .scope-row-content .form-control:focus {
        border-color: #476b94;
        box-shadow: 0 0 0 3px rgba(20, 43, 73, .07);
    }

    /* Footer */

    .role-scope-footer {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 12px;
        padding: 14px 20px;
        background: #fff;
        border-top: 1px solid #edf0f4;
    }

    .scope-add-btn,
    .scope-submit-btn {
        height: 39px;
        padding: 0 17px;
        border-radius: 6px;
        font-size: 12px;
        font-weight: 600;
        display: inline-flex;
        align-items: center;
        justify-content: center;
        gap: 7px;
        cursor: pointer;
        transition: all .2s;
    }

    .scope-add-btn {
        background: #fff;
        color: #142B49;
        border: 1px solid #142B49;
    }

    .scope-add-btn:hover {
        background: #142B49;
        color: #fff;
    }

    .scope-submit-btn {
        background: #142B49;
        color: #fff;
        border: 1px solid #142B49;
    }

    .scope-submit-btn:hover {
        background: #203e62;
        border-color: #203e62;
        box-shadow: 0 3px 9px rgba(20, 43, 73, .16);
    }

    .scope-add-btn i,
    .scope-submit-btn i {
        font-size: 17px;
    }

    /* Responsive */

    @media (max-width: 767px) {
        .role-scope-header {
            padding: 14px;
        }

        .role-scope-body {
            padding: 12px;
        }

        .scope-row-content {
            padding: 14px 12px 5px;
        }

        .role-scope-title small {
            font-size: 10px;
        }

        .role-scope-footer {
            padding: 12px;
        }

        .scope-add-btn,
        .scope-submit-btn {
            flex: 1;
            padding: 0 8px;
            font-size: 11px;
        }

        .scope-row-header {
            padding: 9px 11px;
        }
    }

</style>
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