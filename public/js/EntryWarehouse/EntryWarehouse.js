$(function () {
    dataTable('#mainTable')
    const $modal = $('#groupDetailModal');
    const $content = $('#groupDetailContent');

    const escapeHtml = value => {
        return String(value ?? '-').replace(/[&<>"']/g, char => ({
            '&': '&amp;',
            '<': '&lt;',
            '>': '&gt;',
            '"': '&quot;',
            "'": '&#039;'
        })[char]);
    };

    const parseData = value => {
        if (!value) return [];

        try {
            return typeof value === 'string' ? JSON.parse(value) : value;
        } catch {
            return [];
        }
    };

    const showEmpty = title => {
        Swal.fire({
            icon: 'warning',
            title: title,
            confirmButtonText: 'بستن',
            customClass: {
                confirmButton: 'btn btn-primary'
            },
            buttonsStyling: false
        });
    };

    const showPlates = data => {

        data = parseData(data);

        if (!data.length) {
            showEmpty('پلاکی ثبت نشده');
            return;
        }

        data = Array.isArray(data) ? data[0] : data;

        Swal.fire({
            title: '<i class="bx bx-car"></i> اطلاعات پلاک خودرو',
            html: `
                <div class="iran-plate-container" dir="ltr">
                    <div class="iran-plate">

                        <div class="plate-country">
                            <div class="iran-flag"></div>
                            <strong>I.R.</strong>
                            <strong>IRAN</strong>
                        </div>

                        <div class="plate-numbers">
                            <div class="plate-section">${escapeHtml(data.first)}</div>
                            <div class="plate-section plate-letter">${escapeHtml(data.two)}</div>
                            <div class="plate-section">${escapeHtml(data.three)}</div>
                        </div>

                        <div class="plate-code">
                            <strong>${escapeHtml(data.four)}</strong>
                            <span>ایران</span>
                            <div class="iran-emblem">☀</div>
                        </div>

                    </div>

                    <div class="plate-details" dir="rtl">
                        <div class="plate-detail">
                            <span>نوع خودرو</span>
                            <strong>${escapeHtml(data.car_type)}</strong>
                        </div>
                    </div>
                </div>
            `,
            confirmButtonText: 'تایید',
            customClass: {
                popup: 'iran-plate-swal',
                confirmButton: 'iran-plate-confirm'
            },
            buttonsStyling: false
        });
    };

    const showFiles = (data, id) => {

        data = parseData(data);

        if (!data.length) {
            showEmpty('مستندی ثبت نشده');
            return;
        }

        let content = data.map(item => {

            let src = `/Storage/EntryWarehouse/${id}/${encodeURIComponent(item.file)}`;
            let ext = item.file?.split('.').pop().toLowerCase();

            let filePreview = '';

            if (item.file) {
                if (['jpg', 'jpeg', 'png', 'gif', 'webp'].includes(ext)) {
                    filePreview = `
                        <img src="${src}" class="img-fluid rounded"
                             style="max-height:400px; object-fit:contain;">
                    `;
                } else {
                    filePreview = `
                        <embed src="${src}" type="application/pdf"
                               width="100%" height="400px">
                    `;
                }
            }

            return `
                <div class="border rounded p-3 mb-3 text-center">
                    <h6 class="mb-3">${escapeHtml(item.name)}</h6>
                    ${filePreview}
                    <p class="mt-3 mb-0">${escapeHtml(item.description)}</p>
                </div>
            `;

        }).join('');

        Swal.fire({
            title: '<i class="bx bx-file"></i> مستندات ورود به انبار',
            html: content,
            showCloseButton: true,
            showConfirmButton: false,
            width: '80%'
        });
    };

    const showDescription = data => {

        if (!data || !String(data).trim()) {
            showEmpty('توضیحی ثبت نشده');
            return;
        }

        Swal.fire({
            title: '<i class="bx bx-note"></i> توضیحات',
            html: `<div class="text-right p-2" dir="rtl">${data}</div>`,
            confirmButtonText: 'تایید',
            width: '600px'
        });
    };

    // رویدادهای عملیاتی به صورت Delegation
    $(document).on('click', '.plates', function () {
        showPlates($(this).attr('data-text'));
    });

    $(document).on('click', '.file', function () {
        showFiles(
            $(this).attr('data-text'),
            $(this).attr('data-id')
        );
    });

    $(document).on('click', '.description', function () {
        showDescription($(this).attr('data-text'));
    });


    // دریافت سوابق محصول
    $content.on('change', '#productSelector', function () {

        const productId = $(this).val();
        const $container = $('#packageSelectorContainer');

        $container.html(`
            <div class="text-center py-5">
                <i class="bx bx-loader-alt bx-spin font-large-2"></i>
                <p class="mt-2">در حال دریافت سوابق ورود...</p>
            </div>
        `);

        $.ajax({
            url: '/EntryWarehouse/getPackageByProduct/' + productId,
            method: 'GET',
            dataType: 'JSON',

            success: result => {

                if (!result || !result.length) {
                    $container.html(`
                        <div class="alert alert-warning">
                            <i class="bx bx-info-circle mr-1"></i>
                            سابقه ورودی برای این محصول یافت نشد.
                        </div>
                    `);
                    return;
                }

                let rows = '';

                result.forEach((item, index) => {

                    let entryDate = '-';

                    if (item.entry_datetime) {
                        const date = item.entry_datetime;

                        // پشتیبانی از تاریخ شمسی ذخیره‌شده به صورت رشته
                        if (Number(date.substring(0, 4)) < 1700) {
                            entryDate = date.substring(0, 10).replace(/-/g, '/');
                        } else {
                            entryDate = new Date(date).toLocaleDateString('fa-IR');
                        }
                    }

                    rows += `
                        <tr>
                            <td class="text-center">${index + 1}</td>

                            <td>${escapeHtml(item.title)}</td>

                            <td>${escapeHtml(item.warehouse_data?.ware_house_name)}</td>

                            <td>${escapeHtml(entryDate)}</td>

                            <td>${escapeHtml(item.user_data?.full_name)}</td>

                            <td class="text-center">
                                <div class="dropup">

                                    <span class="bx bx-dots-vertical-rounded  group-action-button"
                                          data-toggle="dropdown"
                                          aria-haspopup="true"
                                          aria-expanded="false">
                                    </span>

                                    <div class="dropdown-menu dropdown-menu-right">

                                        <a class="dropdown-item"
                                           href="/EntryWarehouse/viewIndex/${item.id}">
                                            <i class="bx bx-show mr-1"></i>
                                            مشاهده جزئیات
                                        </a>

                                        <a class="dropdown-item plates"
                                           href="javascript:void(0)"
                                           data-text="${escapeHtml(item.driver_plaques ?? '[]')}">
                                            <i class="bx bx-car mr-1"></i>
                                            مشاهده پلاک
                                        </a>

                                        <a class="dropdown-item file"
                                           href="javascript:void(0)"
                                           data-id="${item.id}"
                                           data-text="${escapeHtml(item.documents ?? '[]')}">
                                            <i class="bx bx-file mr-1"></i>
                                            مستندات
                                        </a>

                                        <a class="dropdown-item description"
                                           href="javascript:void(0)"
                                           data-text="${escapeHtml(item.description ?? '')}">
                                            <i class="bx bx-note mr-1"></i>
                                            توضیحات
                                        </a>

                                    </div>
                                </div>
                            </td>
                        </tr>
                    `;
                });

                $container.html(`
                    <div class="group-table-box">

                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h5 class="group-result-title mb-0">
                                <i class="bx bx-list-ul mr-1"></i>
                                سوابق ورود محصول
                            </h5>

                            <span class="badge badge-primary">
                                ${result.length} سابقه
                            </span>
                        </div>

                        <div class="table-responsive">
                            <table class="table table-bordered table-striped" id="packageTable">
                                <thead class="thead-dark">
                                    <tr>
                                        <th class="text-center border">#</th>
                                        <th class="border">عنوان</th>
                                        <th class="border">انبار</th>
                                        <th class="border">تاریخ ورود</th>
                                        <th class="border">کاربر</th>
                                        <th class="text-center border">عملیات</th>
                                    </tr>
                                </thead>

                                <tbody>
                                    ${rows}
                                </tbody>
                            </table>
                        </div>

                    </div>
                `);
                dataTable('#packageTable')
                if ($.fn.DataTable.isDataTable('#groupDetailTable')) {
                    $('#groupDetailTable').DataTable().destroy();
                }
            },

            error: () => {
                $container.html(`
                    <div class="alert alert-danger">
                        خطا در دریافت سوابق ورود محصول
                    </div>
                `);
            }
        });
    });

    $('.searchByProduct').on('click', function () {

        $modal.modal('show');

        $content.html(`
            <div class="text-center py-5">
                <i class="bx bx-loader-alt bx-spin font-large-2"></i>
                <p class="mt-2">در حال دریافت محصولات...</p>
            </div>
        `);

        $.ajax({
            url: '/EntryWarehouse/FindAllProduct',
            method: 'POST',
            dataType: 'JSON',

            success: result => {

                if (!result || !result.length) {
                    $content.html(`
                        <div class="alert alert-warning">
                            محصولی یافت نشد
                        </div>
                    `);
                    return;
                }

                let options = `<option selected disabled value="">یک محصول انتخاب کنید</option>`;

                result.forEach((item,key) => {
                    options += `
                        <option value="${escapeHtml(item.product_id)}">
                            ${escapeHtml(key)} -                         
                            ${escapeHtml(item.product_data?.label)} |
                            ${escapeHtml(item.product_data?.serial_number)}
                        </option>
                    `;
                });

                $content.html(`
                    <div class="group-search-box">
                        <div class="row align-items-end">

                            <div class="col-md-5">
                                <label class="group-product-label">
                                    <i class="bx bx-package mr-1"></i>
                                    انتخاب محصول
                                </label>

                                <select id="productSelector" class="form-control">
                                    ${options}
                                </select>
                            </div>

                        </div>
                    </div>

                    <div id="packageSelectorContainer">
                        <div class="text-center text-muted py-5">
                            <i class="bx bx-search font-large-2"></i>
                            <p class="mt-2">برای مشاهده سوابق، محصول موردنظر را انتخاب کنید.</p>
                        </div>
                    </div>
                `);

                $('#productSelector').select2({
                    width: '100%',
                    placeholder: 'یک محصول انتخاب کنید',
                    dropdownParent: $modal
                });
            },

            error: () => {
                $content.html(`
                    <div class="alert alert-danger">
                        خطا در دریافت محصولات
                    </div>
                `);
            }
        });
    });


});
