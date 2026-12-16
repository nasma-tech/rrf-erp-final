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
                        <h4 class="card-title">افزودن {$singleName} جدید</h4>
                        {$buttonHelper->reloadAndBackButton()}
                    </div>
                    <div class="card-content role-form-content">
                        <div class="card-body role-form-body">

                            <form action="/roles/add" method="post">
                                {$csrf->csrfTokenInput()}
                                <div class="role-info-section">
                                    <div class="role-block-heading">
                                        <div class="role-heading-icon">
                                            <i class="bx bx-shield"></i>
                                        </div>
                                        <div>
                                            <h5>اطلاعات مجوز</h5>
                                            <p>مشخصات اصلی مجوز جدید را وارد کنید.</p>
                                        </div>
                                    </div>

                                    <div class="row">

                                        <div class="col-md-6 col-lg-5 mb-2">
                                            <label for="title" class="role-field-label">
                                                نام مجوز
                                                <span>*</span>
                                            </label>

                                            <div class="role-input-wrapper">
                                                <i class="bx bx-rename"></i>
                                                <input type="text"
                                                       id="title"
                                                       name="title"
                                                       class="form-control role-input"
                                                       autofocus
                                                       placeholder="نام مجوز را وارد کنید"
                                                       required>
                                            </div>
                                        </div>

                                        <div class="col-md-6 col-lg-4 mb-2">
                                            <label for="status" class="role-field-label">
                                                وضعیت مجوز
                                                <span>*</span>
                                            </label>

                                            <div class="role-input-wrapper role-select-wrapper">
                                                <i class="bx bx-toggle-right"></i>
                                                <select class="form-control select2 role-input"
                                                        name="status"
                                                        id="status"
                                                        required>
                                                    <option value="1">فعال</option>
                                                    <option value="0">غیرفعال</option>
                                                </select>
                                            </div>
                                        </div>

                                    </div>
                                </div>

                                <!-- مدیریت دسترسی ها -->
                                <div class="role-access-section">

                                    <div class="role-access-header">

                                        <div class="role-block-heading">
                                            <div class="role-heading-icon">
                                                <i class="bx bx-lock-alt"></i>
                                            </div>
                                            <div>
                                                <h5>سطح دسترسی بخش‌ها</h5>
                                                <p>دسترسی‌های موردنظر را برای هر آیتم مشخص کنید.</p>
                                            </div>
                                        </div>

                                        <div class="role-access-info">
                                            <i class="bx bx-list-check"></i>
                                            مدیریت دسترسی‌ها
                                        </div>

                                    </div>

                                    <div class="role-table-container">
                                        <div class="table-responsive role-table-responsive">

                                            <table class="table role-access-table text-center">

                                                <thead>
                                                <tr>
                                                    <th class="role-first-column">عنوان بخش</th>
                                                    <th>
                                                        <i class="bx bx-menu"></i>
                                                        نمایش در منو
                                                    </th>
                                                    <th>
                                                        <i class="bx bx-plus-circle"></i>
                                                        ساختن
                                                    </th>
                                                    <th>
                                                        <i class="bx bx-edit"></i>
                                                        ویرایش
                                                    </th>
                                                    <th>
                                                        <i class="bx bx-show"></i>
                                                        نمایش
                                                    </th>
                                                    <th>
                                                        <i class="bx bx-trash"></i>
                                                        حذف
                                                    </th>
                                                </tr>
                                                </thead>

                                                <tbody>

                                                {$counter = 0}

                                                {foreach $menuList::query()->where('menu_parent','=',0)->get() as $item}
                                                    <tr class="role-category-row">
                                                        <td colspan="6">
                                                            <div class="role-category-title">
                                                                <i class="bx bx-folder-open"></i>
                                                                <span>{$item->menu_persian_name}</span>
                                                            </div>
                                                        </td>
                                                    </tr>
                                                    {foreach $menuList::query()->where('menu_parent','=',$item->id)->get() as $row}
                                                        <tr class="role-access-row">

                                                            <td class="role-menu-title">
                                                                <i class="bx bx-chevron-left"></i>
                                                                {$row->menu_persian_name}
                                                            </td>

                                                            <td>
                                                                <label class="role-custom-checkbox">
                                                                    <input type="checkbox"
                                                                           value="0"
                                                                           name="parentMenu[{$row->id}][menu]"
                                                                           id="menu_{$counter}">
                                                                    <span></span>
                                                                </label>
                                                            </td>

                                                            <td>
                                                                <label class="role-custom-checkbox">
                                                                    <input type="checkbox"
                                                                           value="0"
                                                                           name="parentMenu[{$row->id}][create]"
                                                                           id="create_{$counter}">
                                                                    <span></span>
                                                                </label>
                                                            </td>

                                                            <td>
                                                                <label class="role-custom-checkbox">
                                                                    <input type="checkbox"
                                                                           name="parentMenu[{$row->id}][edit]"
                                                                           value="0"
                                                                           id="edit_{$counter}">
                                                                    <span></span>
                                                                </label>
                                                            </td>

                                                            <td>
                                                                <label class="role-custom-checkbox">
                                                                    <input type="checkbox"
                                                                           name="parentMenu[{$row->id}][view]"
                                                                           value="0"
                                                                           id="view_{$counter}">
                                                                    <span></span>
                                                                </label>
                                                            </td>

                                                            <td>
                                                                <label class="role-custom-checkbox">
                                                                    <input type="checkbox"
                                                                           name="parentMenu[{$row->id}][delete]"
                                                                           value="0"
                                                                           id="delete_{$counter}">
                                                                    <span></span>
                                                                </label>
                                                            </td>

                                                        </tr>
                                                        {$counter = $counter + 1}

                                                    {/foreach}

                                                {/foreach}

                                                </tbody>

                                            </table>

                                        </div>
                                    </div>

                                    <div class="role-table-footer">
                                        <div>
                                            <i class="bx bx-info-circle"></i>
                                            دسترسی‌های انتخاب‌شده برای این مجوز اعمال خواهند شد.
                                        </div>
                                    </div>

                                </div>

                                <!-- دکمه ثبت -->
                                <div class="role-form-actions">

                                    <div class="role-form-note">
                                        <i class="bx bx-shield-quarter"></i>
                                        لطفاً قبل از ثبت، سطح دسترسی‌ها را بررسی کنید.
                                    </div>

                                    <button type="submit" class="btn role-save-button">
                                        <i class="bx bx-check-circle"></i>
                                        ثبت {$singleName}
                                    </button>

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