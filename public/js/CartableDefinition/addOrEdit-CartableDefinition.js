$(function () {
    $('#form_persian_title').persianInput();
    $('#form_english_title').englishInput();
    const $body = $('#mainMakeCartable');
    let counter = 0;
    let permissions = [];
    const countRows = () => $body.find('tr').each(function (i) {
        $(this).find('td').first().text(i + 1);
    });
    const addRow = (step = {}) => {
        const i = ++counter;
        const $row = $(`<tr>
            <td class="border"></td>
            <td class="border"><input class="form-control" required name="cartable_schema[${i}][step_title]"></td>
            <td class="border"><select class="form-control role" required name="cartable_schema[${i}][permission_id]"></select></td>
            <td class="border"><select class="form-control user" required name="cartable_schema[${i}][user_permission_id]"></select></td>
            <td class="border"><div class="badge badge-danger remove-row" style="cursor:pointer">حذف</div></td>
        </tr>`).appendTo($body);
        $row.find('input').val(step.step_title || '');
        const $role = $row.find('.role');
        const $user = $row.find('.user');
        $role.append(new Option('لطفا یک مورد را انتخاب کنید', ''));
        permissions.forEach(role => $role.append(new Option(role.titlePersian, role.id)));
        const fillUsers = (selected = '') => {
            const role = permissions.find(item => String(item.id) === String($role.val()));
            $user.empty().append(new Option('لطفا یک مورد را انتخاب کنید', ''));
            if (role) {
                $user.append(new Option('متغیر (تشخیص هنگام تخصیص کارتابل)', 'variable'));
                role.users.forEach(user => $user.append(new Option(user.userFullName, user.userId)));
            }
            $user.val(String(selected)).trigger('change.select2');
        };
        $role.val(String(step.permission_id || '')).select2({width: '100%'});
        $user.select2({width: '100%'});
        fillUsers(step.user_permission_id || '');
        $role.on('change', () => fillUsers());
        $row.find('.remove-row').on('click', () => {
            $row.remove();
            countRows();
        });
        countRows();
    };
    $('#mainForm :submit, #addCartableBtn button').prop('disabled', true);
    cardLoader('.cardMain');
    $.ajax({
        url: '/CartableDefinition/getPermissionList',
        type: 'POST',
        dataType: 'json',
        data: $('#mainForm input[type=hidden]').serialize()
    })
        .done(function (data) {
            try {
                permissions = data;
                JSON.parse($body.attr('data-schema') || '[]').forEach(addRow);
                $('#addCartableBtn').on('click', () => addRow());
                $('#mainForm :submit, #addCartableBtn button').prop('disabled', false);
            } catch (e) {
                alert('خطا در بازیابی مراحل کارتابل');
            }
        }).fail(() => alert('خطا در دریافت دسترسی‌ها')).always(() => unblockCardLoader('.cardMain'));
    $('#cartable_model').on('change', function () {
        $('#service_address').val($(this).val().split('\\').pop().replace(/Model$/, '') + 'Service');
    });
});
