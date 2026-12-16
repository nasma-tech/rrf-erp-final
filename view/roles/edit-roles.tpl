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

                            <form action="/roles/edit/{$getData->id}" method="post">
                                {$csrf->csrfTokenInput()}

                                <!-- اطلاعات اصلی -->
                                <div class="role-info-section">

                                    <div class="role-block-heading">
                                        <div class="role-heading-icon">
                                            <i class="bx bx-shield"></i>
                                        </div>
                                        <div>
                                            <h5>ویرایش اطلاعات مجوز</h5>
                                            <p>مشخصات و وضعیت مجوز را ویرایش کنید.</p>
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
                                                       name="title"
                                                       id="title"
                                                       value="{$getData->title}"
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

                                                    <option value="1"
                                                            {(($getData->per_status == "1")?'selected':'')}>
                                                        فعال
                                                    </option>

                                                    <option value="0"
                                                            {(($getData->per_status == "0")?'selected':'')}>
                                                        غیرفعال
                                                    </option>

                                                </select>
                                            </div>
                                        </div>

                                    </div>
                                </div>

                                <!-- سطح دسترسی -->
                                <div class="role-access-section">

                                    <div class="role-access-header">

                                        <div class="role-block-heading">
                                            <div class="role-heading-icon">
                                                <i class="bx bx-lock-alt"></i>
                                            </div>

                                            <div>
                                                <h5>مدیریت سطح دسترسی</h5>
                                                <p>دسترسی‌های فعلی مجوز را بررسی و ویرایش کنید.</p>
                                            </div>
                                        </div>

                                        <div class="role-access-info">
                                            <i class="bx bx-list-check"></i>
                                            ویرایش دسترسی‌ها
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
                                                {$data = json_decode($getData->access_json,true)}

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

                                                            <!-- نمایش در منو -->
                                                            <td>
                                                                <label class="role-custom-checkbox">
                                                                    <input type="checkbox"
                                                                           class="checkbox"
                                                                           value="{(isset($data[$row->id]['menu']))?1:0}"
                                                                           name="parentMenu[{$row->id}][menu]"
                                                                           id="menu_{$counter}"
                                                                            {(isset($data[$row->id]['menu']))?'checked':''}>
                                                                    <span></span>
                                                                </label>
                                                            </td>

                                                            <!-- ایجاد -->
                                                            <td>
                                                                <label class="role-custom-checkbox">
                                                                    <input type="checkbox"
                                                                           class="checkbox"
                                                                           value="{(isset($data[$row->id]['create']))?1:0}"
                                                                           name="parentMenu[{$row->id}][create]"
                                                                           id="create_{$counter}"
                                                                            {(isset($data[$row->id]['create']))?'checked':''}>
                                                                    <span></span>
                                                                </label>
                                                            </td>

                                                            <!-- ویرایش -->
                                                            <td>
                                                                <label class="role-custom-checkbox">
                                                                    <input type="checkbox"
                                                                           class="checkbox"
                                                                           name="parentMenu[{$row->id}][edit]"
                                                                           value="{(isset($data[$row->id]['edit']))?1:0}"
                                                                           id="edit_{$counter}"
                                                                            {(isset($data[$row->id]['edit']))?'checked':''}>
                                                                    <span></span>
                                                                </label>
                                                            </td>

                                                            <!-- مشاهده -->
                                                            <td>
                                                                <label class="role-custom-checkbox">
                                                                    <input type="checkbox"
                                                                           class="checkbox"
                                                                           name="parentMenu[{$row->id}][view]"
                                                                           value="{(isset($data[$row->id]['view']))?1:0}"
                                                                           id="view_{$counter}"
                                                                            {(isset($data[$row->id]['view']))?'checked':''}>
                                                                    <span></span>
                                                                </label>
                                                            </td>

                                                            <!-- حذف -->
                                                            <td>
                                                                <label class="role-custom-checkbox">
                                                                    <input type="checkbox"
                                                                           class="checkbox"
                                                                           name="parentMenu[{$row->id}][delete]"
                                                                           value="{(isset($data[$row->id]['delete']))?1:0}"
                                                                           id="delete_{$counter}"
                                                                            {(isset($data[$row->id]['delete']))?'checked':''}>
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
                                            تغییرات سطح دسترسی پس از ثبت اعمال خواهند شد.
                                        </div>
                                    </div>

                                </div>

                                <!-- دکمه ویرایش -->
                                <div class="role-form-actions">

                                    <div class="role-form-note">
                                        <i class="bx bx-shield-quarter"></i>
                                        قبل از ذخیره، دسترسی‌های مجوز را بررسی کنید.
                                    </div>

                                    <button type="submit" class="btn role-save-button">
                                        <i class="bx bx-save"></i>
                                        ویرایش {$singleName}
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