$(function () {

    const driverInfoForm = (driverInfoCounter) => {
        return `
            <div class="card erp-driver-card">

    <div class="erp-driver-header">
        <div class="erp-driver-header-title">
            <span class="erp-driver-icon">
                <i class="bx bx-user"></i>
            </span>
            <div>
                <h6>اطلاعات راننده</h6>
                <small>مشخصات راننده و اطلاعات خودروی حمل</small>
            </div>
        </div>

        <button type="button" class="erp-driver-remove removeRowButton" title="حذف اطلاعات راننده">
            <i class="bx bx-trash"></i>
            <span>حذف راننده</span>
        </button>
    </div>

    <div class="card-body">

        <div class="erp-driver-section-title">
            <i class="bx bx-id-card"></i>
            مشخصات راننده
        </div>

        <div class="row">

            <div class="col-md-3 col-sm-6 mt-2">
                <label class="erp-field-label">نام و نام خانوادگی راننده</label>
                <input type="text"
                       class="form-control erp-driver-input"
                       name="driverInfo[${driverInfoCounter}][driver_full_name]"
                       placeholder="نام راننده را وارد کنید">
            </div>

            <div class="col-md-3 col-sm-6 mt-2">
                <label class="erp-field-label">شماره تماس راننده</label>
                <input type="text"
                       class="form-control erp-driver-input"
                       id="driver_phone_${driverInfoCounter}"
                       name="driverInfo[${driverInfoCounter}][driver_phone]"
                       placeholder="09xxxxxxxxx">
            </div>

            <div class="col-md-3 col-sm-6 mt-2">
                <label class="erp-field-label">کد ملی راننده</label>
                <input type="text"
                       class="form-control erp-driver-input driver_national_id"
                       id="driver_national_id_${driverInfoCounter}"
                       name="driverInfo[${driverInfoCounter}][driver_national_id]"
                       placeholder="کد ملی ۱۰ رقمی">
            </div>

            <div class="col-md-3 col-sm-6 mt-2">
                <label class="erp-field-label">بارنامه</label>
                <input type="file"
                       class="form-control erp-driver-input erp-file-input"
                       name="driverInfo[${driverInfoCounter}][cargo_file]">
            </div>

        </div>

        <div class="erp-driver-vehicle-section">

            <div class="erp-driver-section-title">
                <i class="bx bx-car"></i>
                مشخصات پلاک خودرو
            </div>

            <div class="erp-plate-container">

                <div class="ir-plate-wrapper">
                    <div class="ir-plate">
                        <div class="ir-plate-country">
                            <div class="ir-plate-flag">
                                <span class="ir-flag-green"></span>
                                <span class="ir-flag-white">
                                    <i></i>
                                </span>
                                <span class="ir-flag-red"></span>
                            </div>
                            <div class="ir-plate-country-text">
                                I.R.<br>
                                IRAN
                            </div>
                        </div>

                        <div class="ir-plate-main">
                            <div class="ir-plate-number">
                                <input
                                    type="text"
                                    class="ir-plate-input ir-plate-first"
                                    maxlength="2"
                                    inputmode="numeric"
                                    placeholder="--"
                                    autocomplete="off"
                                    name="driverInfo[${driverInfoCounter}][plate][two_left_digit_plate]"
                                    aria-label="دو رقم اول پلاک"
                                >

                                <select class="ir-plate-select" aria-label="حرف پلاک" name="driverInfo[${driverInfoCounter}][plate][license_plate_letter]">
                                    <option value="" selected disabled>-</option>
                                    <option value="ا">ا</option>
                                    <option value="آ">آ</option>
                                    <option value="ب">ب</option>
                                    <option value="پ">پ</option>
                                    <option value="ت">ت</option>
                                    <option value="ث">ث</option>
                                    <option value="ج">ج</option>
                                    <option value="چ">چ</option>
                                    <option value="ح">ح</option>
                                    <option value="خ">خ</option>
                                    <option value="د">د</option>
                                    <option value="ذ">ذ</option>
                                    <option value="ر">ر</option>
                                    <option value="ز">ز</option>
                                    <option value="ژ">ژ</option>
                                    <option value="س">س</option>
                                    <option value="ش">ش</option>
                                    <option value="ص">ص</option>
                                    <option value="ض">ض</option>
                                    <option value="ط">ط</option>
                                    <option value="ظ">ظ</option>
                                    <option value="ع">ع</option>
                                    <option value="غ">غ</option>
                                    <option value="ف">ف</option>
                                    <option value="ق">ق</option>
                                    <option value="ک">ک</option>
                                    <option value="گ">گ</option>
                                    <option value="ل">ل</option>
                                    <option value="م">م</option>
                                    <option value="ن">ن</option>
                                    <option value="و">و</option>
                                    <option value="ه">ه</option>
                                    <option value="ی">ی</option>
                                </select>

                                <input
                                    type="text"
                                    class="ir-plate-input ir-plate-last"
                                    maxlength="3"
                                    inputmode="numeric"
                                    placeholder="---"
                                    autocomplete="off"
                                    name="driverInfo[${driverInfoCounter}][plate][three_digit_plate]"
                                    aria-label="سه رقم آخر پلاک"
                                >
                            </div>

                            <span class="ir-plate-screw ir-screw-main-left"></span>
                            <span class="ir-plate-screw ir-screw-main-right"></span>
                        </div>

                        <div class="ir-plate-city">
                            <div class="ir-plate-city-title">
                                ایران
                            </div>
                            <input
                                type="text"
                                class="ir-plate-city-code"
                                maxlength="2"
                                inputmode="numeric"
                                placeholder="--"
                                autocomplete="off"
                                name="driverInfo[${driverInfoCounter}][plate][two_right_digit_plate]"
                                aria-label="کد شهر"
                            >
                            <span class="ir-plate-screw ir-screw-city"></span>
                        </div>
                    </div>
                </div>

                <div class="erp-plate-caption">
                    <i class="bx bx-info-circle"></i>
                    شماره پلاک خودرو را مطابق کارت خودرو وارد کنید.
                </div>

            </div>
        </div>

    </div>
</div>
        `
    }

    let driverInfoCounter = $(".exit_main_info").length + 1;
    $(".exitPartInfoAppendButton").on('click', function () {
        $("#exit_main_info").append(driverInfoForm(driverInfoCounter))
        $(document).on('input', '.ir-plate-input, .ir-plate-city-code', function () {
            let value = $(this).val();
            value = value.replace(/[0-9]/g, function (digit) {
                return '۰۱۲۳۴۵۶۷۸۹'[digit];
            });
            value = value.replace(/[٠-٩]/g, function (digit) {
                return '۰۱۲۳۴۵۶۷۸۹'[digit.charCodeAt(0) - 1632];
            });
            value = value.replace(/[^۰-۹]/g, '');
            let maxLength = parseInt($(this).attr('maxlength'));
            value = value.substring(0, maxLength);
            $(this).val(value);
        });
        $(`#driver_national_id_${driverInfoCounter}`).checkNationalCode({
            onValid: function () {
                $(this).removeClass('is-invalid').addClass('is-valid');
                $('button[type=submit]').show();
            },
            onInvalid: function () {
                $(this).removeClass('is-valid').addClass('is-invalid');
                $('button[type=submit]').hide();
            }
        })
        $(`#driver_phone_${driverInfoCounter}`).numberInput(11)
        driverInfoCounter++;
    })

    $(".exit_main_info").on('click', '.removeRowButton', function () {
        if ($(this).data('cargoexitcarinfo') !== undefined) {
            let cargoExitCarInfoId = $(this).data('cargoexitcarinfo')
            swal.fire({
                icon: 'warning',
                title: '<h6>توجه !</h6>',
                text: 'با تایید حذف این اطلاعات حذف میشود و قابل بازگشت نیست',
                confirmButtonText: 'تایید',
                showDenyButton: true,
                denyButtonText: 'انصراف',
                preConfirm: () => {
                    $.ajax({
                        url: '/CargoExit/removeCargoExitInfo',
                        type: 'POST',
                        data: {
                            cargoExitCarInfoId
                        }, success: result => {
                            if (result == 'deleteSuccess') {
                                customAlert('success', 'حذف با موفقیت انجام شد')
                                $(this).closest('.card').slideUp()
                                setTimeout(function () {
                                    window.location.reload()
                                }, 1000)
                            } else {
                                customAlert('error', 'حذف با خطا مواجه شد', 1500)
                            }
                        }
                    })
                }
            })
        } else {
            $(this).closest('.card').remove()
        }
    })

    $(".exit_main_info").on('click', '.showCargoExitCarInfo', function () {
        let fileData = $(this).attr('src')
        swal.fire({
            width: '80vw',
            html: `<embed src="${fileData}" style="width: 100%;max-height: 90vh"">`,
            confirmButtonText: 'بستن',
        })
    })

    $(document).on('click', '.outboundConfirmFile', function () {

        let addressdata = $(this).data('addressdata')
        let cargo_exit_id = $(this).attr('data-cargo_exit_id');
        let cargo_exit_car_info_id = $(this).attr('data-cargo_exit_car_info_id');
        let type = $(this).attr('data-file_user_type');

        // باز کردن تب قبل از درخواست Ajax برای جلوگیری از Popup Blocker
        let pdfWindow = window.open('', '_blank');

        if (!pdfWindow) {
            Swal.fire(
                'توجه',
                'لطفاً اجازه باز شدن پنجره جدید را در مرورگر فعال کنید.',
                'warning'
            );
            return;
        }

        pdfWindow.document.write('در حال آماده‌سازی فایل PDF...');

        $.ajax({
            url: "/ProformaInvoice/outboundConfirmFile",
            type: "POST",

            data: {
                cargo_exit_id: cargo_exit_id,
                cargo_exit_car_info_id: cargo_exit_car_info_id,
                type: type,
                addressData: addressdata
            },

            // دریافت پاسخ به صورت فایل باینری
            xhrFields: {
                responseType: 'blob'
            },

            success: function (response, status, xhr) {

                let contentType = xhr.getResponseHeader('Content-Type') || '';

                if (!contentType.includes('application/pdf')) {
                    pdfWindow.close();

                    response.text().then(function (message) {
                        Swal.fire('خطا', message || 'خطا در تولید فایل PDF', 'error');
                    });

                    return;
                }

                let pdfBlob = new Blob([response], {
                    type: 'application/pdf'
                });

                let pdfUrl = URL.createObjectURL(pdfBlob);

                // نمایش PDF در تب جدید
                pdfWindow.location.href = pdfUrl;

                // آزادسازی حافظه
                setTimeout(function () {
                    URL.revokeObjectURL(pdfUrl);
                }, 60000);
            },

            error: function (xhr) {

                pdfWindow.close();

                let errorMessage = 'خطا در دریافت فایل PDF';

                if (xhr.response instanceof Blob) {
                    xhr.response.text().then(function (message) {
                        Swal.fire('خطا', message || errorMessage, 'error');
                    });
                } else {
                    Swal.fire('خطا', errorMessage, 'error');
                }
            }
        });
    });
})