$(function () {
    const rowData = (counter) => {
        return `
            
<div class="col-12 scope-row-item">
    <div class="scope-row-card">
        <div class="scope-row-header">
            <div class="scope-row-heading">
                <span class="scope-row-number"></span>
                <span>تنظیم دسترسی</span>
            </div>
            <button type="button" class="scope-remove-btn removeRow"
                    title="حذف این ردیف">
                <i class="bx bx-trash"></i>
                <span>حذف ردیف</span>
            </button>
        </div>

        <div class="scope-row-content">
            <div class="row">

                <div class="col-lg-3 col-md-6 mb-2">
                    <label for="role_id_${counter}">
                        <i class="bx bx-user"></i>
                        نقش
                    </label>
                    <select class="form-control"
                            id="role_id_${counter}"
                            name="data[${counter}][role_id]">
                    </select>
                </div>

                <div class="col-lg-4 col-md-6 mb-2">
                    <label for="module_key_${counter}">
                        <i class="bx bx-data"></i>
                        مدل (عنوان جدول دیتابیس)
                    </label>
                    <select class="form-control"
                            id="module_key_${counter}"
                            name="data[${counter}][module_key]">
                    </select>
                </div>

                <div class="col-lg-5 col-md-12 mb-2">
                    <label for="scope_${counter}">
                        <i class="bx bx-lock-alt"></i>
                        سطح دسترسی به اطلاعات
                    </label>
                    <select class="form-control"
                            id="scope_${counter}"
                            name="data[${counter}][scope]">
                    </select>
                </div>

            </div>
        </div>

    </div>
</div>

        `
    }

    let count = 1;
    $("#addedRow").on('click', function () {
        $("#mainForm").append(rowData(count))

        $.each(role, function (key, item) {
            $(`#role_id_${count}`).append(`<option value="${item.id}">${item.title}</option>`)
        })
        $(`#role_id_${count}`).select2()

        $.each(tablesName, function (key, item) {
            $(`#module_key_${count}`).append(`<option value="${item}">${item}</option>`)
        })
        $(`#module_key_${count}`).select2()

        $.each(surface, function (key, item) {
            $(`#scope_${count}`).append(`<option value="${key}">${item}</option>`)
        })
        $(`#scope_${count}`).select2()
        count++;
    })
    $("#mainForm").on('click', '.removeRow', function () {
        if ($(".scope-row-item").length > 1){
            $(this).closest('.scope-row-item').remove()
        }else {
            customAlert('warning','همه موارد را نمیتوان حذف کرد')
        }
    })
    $("#addedRow").click()
})