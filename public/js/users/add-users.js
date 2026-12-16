
$(function () {

    $("#birth_date").datePicker();

    const numberInputs = {
        national_id: 10,
        passport_number: 10,
    };

    const persianInputs = [
        'first_name',
        'last_name',
        'father_name',
        'birth_place',
    ];

    $.each(numberInputs, function (key, value) {
        $(`#${key}`).numberInput(value);
    });

    $.each(persianInputs, function (index, value) {
        $(`#${value}`).persianInput();
    });

    $(".changeAvatar").on("click", function () {
        $("#avatarInput").click();
    });

    $("#avatarInput").on("change", function () {
        readImage(this, "avatarImage");
    });

    $("#national_id").on('input', async function () {

        let value = $(this).val();
        let $element = $('#issuing_place_id');

        let options = `<option selected disabled value="">لطفا یک مورد را انتخاب کنید</option>`;

        $element.html(options).prop('disabled', true).destroySelect2();

        if (value.length !== 10) return;

        try {

            let result = await $.ajax({
                url: "/IssuingPlace/filter",
                dataType: "json",
                data: {
                    code: value.slice(0, 3)
                }
            });

            if (value !== $("#national_id").val()) return;

            if (result.length > 0) {

                $.each(result, function (key, obj) {
                    options += `<option value="${obj.id}">${obj.title}</option>`;
                });

                $element.prop('disabled', false).html(options).select2({
                    width: "100%"
                });

            } else {

                customAlert('warning', 'محل صدور کد ملی یافت نشد');

            }

        } catch (error) {
            customAlert('error', 'خطا در دریافت محل صدور کد ملی');
        }

    });

    // Address

    let addressCounter = 0;

    $("#addressTable tbody tr[id^='addressRow_']").each(function () {
        let id = parseInt(this.id.replace('addressRow_', ''));
        if (id >= addressCounter) addressCounter = id + 1;
    });

    const getFullAddress = (data) => {
        return `شهر ${data.cityTitle}، ${data.main_street}, ${data.side_street}, کوچه ${data.alley_name}, پلاک ${data.plaque}, واحد ${data.unit}`;
    };

    const updateDefaultAddress = (selectedId) => {

        $("#addressTable tbody tr[id^='addressRow_']").each(function () {

            let id = this.id.replace('addressRow_', '');
            let isDefault = id == selectedId ? 1 : 0;

            $(`#userAddress_${id}_is_default`).prop('checked', isDefault === 1);
            $(`#userAddress_${id}_is_default_value`).val(isDefault);

        });

    };

    const addressRow = (id, data) => {

        const fullAddress = getFullAddress(data);
        const isFirstAddress = $("#addressTable tbody tr[id^='addressRow_']").length === 0;

        return `
        <tr id="addressRow_${id}">

            <td class="border">
                <div class="radio">
                    <input
                        class="form-control addressDefaultRadio"
                        type="radio"
                        id="userAddress_${id}_is_default"
                        value="${id}"
                        ${isFirstAddress ? 'checked' : ''}
                    >
                    <label for="userAddress_${id}_is_default"></label>
                </div>

                <input
                    type="hidden"
                    id="userAddress_${id}_is_default_value"
                    name="userAddress[${id}][is_default]"
                    value="${isFirstAddress ? 1 : 0}"
                >
            </td>

            <td class="border">

                <input type="hidden" id="userAddress_${id}_city_id" name="userAddress[${id}][city_id]" value="${data.city_id}">
                <input type="hidden" id="userAddress_${id}_main_street" name="userAddress[${id}][main_street]" value="${data.main_street}">
                <input type="hidden" id="userAddress_${id}_side_street" name="userAddress[${id}][side_street]" value="${data.side_street}">
                <input type="hidden" id="userAddress_${id}_alley_name" name="userAddress[${id}][alley_name]" value="${data.alley_name}">
                <input type="hidden" id="userAddress_${id}_plaque" name="userAddress[${id}][plaque]" value="${data.plaque}">
                <input type="hidden" id="userAddress_${id}_unit" name="userAddress[${id}][unit]" value="${data.unit}">
                <input type="hidden" id="userAddress_${id}_postal_code" name="userAddress[${id}][postal_code]" value="${data.postal_code}">
                <input type="hidden" id="userAddress_${id}_area_code" name="userAddress[${id}][area_code]" value="${data.area_code}">
                <input type="hidden" id="userAddress_${id}_landline_number" name="userAddress[${id}][landline_number]" value="${data.landline_number}">

                <input
                    type="text"
                    id="userAddress_${id}_complete_address"
                    class="form-control"
                    name="userAddress[${id}][complete_address]"
                    value="${fullAddress}"
                    readonly
                >

            </td>

            <td class="border">

                <button type="button" class="btn btn-icon rounded-circle btn-light-warning editAddressData" data-id="${id}">
                    <i class="bx bx-edit"></i>
                </button>

                <button type="button" class="btn btn-icon rounded-circle btn-light-danger deleteAddressData" data-id="${id}">
                    <i class="bx bx-trash"></i>
                </button>

            </td>

        </tr>
        `;

    };

    $("#addressTable").on('change', '.addressDefaultRadio', function () {
        updateDefaultAddress($(this).val());
    });

    const addressForm = async (mode = "add", id = null) => {

        let data = {};

        let citiesOption = `<option selected disabled value="">لطفا یک مورد را انتخاب کنید</option>`;

        if (mode === 'edit') {

            data = {
                alley_name: $(`#userAddress_${id}_alley_name`).val(),
                area_code: $(`#userAddress_${id}_area_code`).val(),
                city_id: $(`#userAddress_${id}_city_id`).val(),
                landline_number: $(`#userAddress_${id}_landline_number`).val(),
                main_street: $(`#userAddress_${id}_main_street`).val(),
                side_street: $(`#userAddress_${id}_side_street`).val(),
                plaque: $(`#userAddress_${id}_plaque`).val(),
                postal_code: $(`#userAddress_${id}_postal_code`).val(),
                unit: $(`#userAddress_${id}_unit`).val(),
            };

        }

        let result = await $.ajax({
            url: "/cities/getFilterCities",
            dataType: 'json',
        });

        $.each(result, function (key, obj) {

            citiesOption += `
                <option
                    value="${obj.id}"
                    ${(mode === 'edit' && parseInt(data.city_id) === parseInt(obj.id)) ? 'selected' : ''}
                >
                    ${obj.title}
                </option>
            `;

        });

        return `
        <div class="card">
            <div class="card-body">

                <form id="addressForm">

                    <div class="row">

                        <div class="col-md-3">
                            <label for="city_id">شهر</label>
                            <select class="form-control" name="city_id" id="city_id" required>
                                ${citiesOption}
                            </select>
                        </div>

                        <div class="col-md-5">
                            <label for="main_street">خیابان اصلی</label>
                            <input class="form-control" type="text" name="main_street" id="main_street" value="${data.main_street || ''}" required>
                        </div>

                        <div class="col-md-4">
                            <label for="side_street">خیابان فرعی</label>
                            <input class="form-control" type="text" name="side_street" id="side_street" value="${data.side_street || ''}" required>
                        </div>

                        <div class="col-md-2">
                            <label for="alley_name">کوچه</label>
                            <input class="form-control" type="text" name="alley_name" id="alley_name" value="${data.alley_name || ''}" required>
                        </div>

                        <div class="col-md-2">
                            <label for="plaque">پلاک</label>
                            <input class="form-control" type="text" name="plaque" id="plaque" value="${data.plaque || ''}" required>
                        </div>

                        <div class="col-md-2">
                            <label for="unit">واحد</label>
                            <input class="form-control" type="text" name="unit" id="unit" value="${data.unit || ''}" required>
                        </div>

                        <div class="col-md-3">
                            <label for="postal_code">کد پستی</label>
                            <input class="form-control" type="text" name="postal_code" id="postal_code" value="${data.postal_code || ''}" required>
                        </div>

                        <div class="col-md-3">
                            <label for="landline_number">شماره ثابت</label>

                            <div class="input-group">

                                <input
                                    class="form-control"
                                    type="text"
                                    name="landline_number"
                                    id="landline_number"
                                    value="${data.landline_number || ''}"
                                    required
                                >

                                <div class="input-group-append">

                                    <input
                                        class="form-control"
                                        type="text"
                                        name="area_code"
                                        id="area_code"
                                        value="${data.area_code || ''}"
                                        required
                                        placeholder="کد"
                                        style="max-width: 50px"
                                    >

                                </div>

                            </div>
                        </div>

                    </div>

                </form>

            </div>
        </div>
        `;

    };

    function addressModalEvents() {

        $("#city_id").select2({
            width: "100%",
        });

        const numberInputs = {
            postal_code: 10,
            landline_number: 8,
            area_code: 3,
        };

        $.each(numberInputs, function (key, value) {
            $(`#${key}`).numberInput(value, false);
        });

    }

    $("#newAddressBtn").on('click', async function () {

        let addressTable = $("#addressTable");

        swal.fire({
            title: "افزودن آدرس",
            width: "55vw",
            html: await addressForm(),
            showDenyButton: true,
            denyButtonText: "انصراف",
            confirmButtonText: "تایید",

            didOpen: () => {
                addressModalEvents();
            },

            preConfirm: () => {

                if ($("#addressForm").formValidate(false)) {

                    let data = getInputsNested("#addressForm");

                    data.cityTitle = $("#city_id").find("option:selected").text();

                    addressTable.find('tbody').append(
                        addressRow(addressCounter++, data)
                    );

                } else {

                    swalValidate('موارد مشخص شده را پر کنید');
                    return false;

                }

            }

        });

    });

    $("#addressTable").on('click', '.editAddressData', async function () {

        let id = $(this).data('id');

        swal.fire({
            title: "ویرایش آدرس",
            width: "55vw",
            html: await addressForm("edit", id),
            showDenyButton: true,
            denyButtonText: "انصراف",
            confirmButtonText: "تایید",

            didOpen: () => {
                addressModalEvents();
            },

            preConfirm: () => {

                if ($("#addressForm").formValidate(false)) {

                    let data = getInputsNested("#addressForm");

                    data.cityTitle = $("#city_id").find("option:selected").text();

                    $.each(data, function (key, value) {
                        $(`#userAddress_${id}_${key}`).val(value);
                    });

                    $(`#userAddress_${id}_complete_address`).val(getFullAddress(data));

                } else {

                    swalValidate('موارد مشخص شده را پر کنید');
                    return false;

                }

            }

        });

    });

    $("#addressTable").on('click', '.deleteAddressData', function () {

        let id = $(this).data('id');

        swal.fire({
            title: "حذف آدرس",
            icon: 'error',
            text: 'از حذف آدرس اطمینان دارید؟',
            showDenyButton: true,
            denyButtonText: 'انصراف',
            confirmButtonText: 'تایید',

            preConfirm: () => {

                let isDefault = $(`#userAddress_${id}_is_default`).is(':checked');

                $(`#addressRow_${id}`).remove();

                if (isDefault) {
                    let firstAddress = $("#addressTable tbody tr[id^='addressRow_']").first();

                    if (firstAddress.length) {
                        let newDefaultId = firstAddress.attr('id').replace('addressRow_', '');
                        updateDefaultAddress(newDefaultId);
                    }
                }

            }

        });

    });

    // User Contact

    let phoneCount = 0;

    $(".phoneNumbers tbody input[name^='user_contact']").each(function () {
        let match = this.name.match(/user_contact\[(\d+)\]/);

        if (match && parseInt(match[1]) >= phoneCount) {
            phoneCount = parseInt(match[1]) + 1;
        }
    });

    const validateContactNumber = function () {

        let value = $(this).val();

        if (value.length !== 11) {
            $(this).addClass('is-invalid').removeClass('is-valid');
        } else {
            $(this).removeClass('is-invalid').addClass('is-valid');
        }

    };

    $('.phoneNumbers').on('input', '.userContactTypeValue', validateContactNumber);

    const phoneContent = (id) => {

        return `
        <tr>

            <td class="border">${id}</td>

            <td class="border">

                <select class="form-control select2" name="user_contact[${id}][type]">

                    <option value="" selected disabled>لطفا یک مورد را انتخاب کنید</option>

                    ${userContactTypes.map(item => `
                        <option value="${item.id}">${item.title}</option>
                    `).join('')}

                </select>

            </td>

            <td class="border">

                <input
                    type="text"
                    class="form-control userContactTypeValue"
                    name="user_contact[${id}][value]"
                    placeholder="شماره"
                >

            </td>

            <td class="border">

                <button type="button" class="btn btn-sm btn-danger removePhoneBtn">
                    <i class="bx bx-minus"></i>
                </button>

            </td>

        </tr>
        `;

    };

    $('#newPhoneBtn').on('click', function () {

        const newRow = $(phoneContent(phoneCount++));

        $(this).closest('tr').before(newRow);

        newRow.find('select.select2').select2({
            width: '100%'
        });

        newRow.find('.userContactTypeValue').numberInput(11);

    });

    $('.phoneNumbers').on('click', '.removePhoneBtn', function () {
        $(this).closest('tr').remove();
    });

});
