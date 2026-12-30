$(function () {
    let buttonTypeOptions = {
        1: {
            title: 'سامانه جامع تجارت'
        },
        2: {
            title: 'سامانه مودیان'
        }
    }

    $(".taxApplicationButton").on('click', function () {
        let buttonType = $(this).data('type');
        let options = buttonTypeOptions[buttonType];
        let exitId = $(this).data('exit')
        swal.fire({
            title: `<h5>${options.title}</h5>`,
            html: `<input class="form-control form-control-lg" id="inputCode" placeholder=" شناسه دریافتی از ${options.title} را وارد کنید">`,
            confirmButtonText: 'ثبت',
            showDenyButton: true,
            denyButtonText: 'انصراف',
            preConfirm: () => {
                let input = $("#inputCode");
                if (!input.val()) {
                    swalValidate('شناسه را وارد کنید')
                    input.addClass('is-invalid').removeClass('is-valid')
                    return false;
                } else {
                    input.addClass('is-valid').removeClass('is-invalid')
                    $.ajax({
                        url: '/Officialinvoices/taxCodeSubmit',
                        type: 'POST',
                        data: {
                            exitId,
                            inputCode: $("#inputCode").val(),
                            statusType: buttonType
                        }, success: result => {
                            if (result.success){
                                customAlert('success',result.message)
                                $(this).remove()
                            }else {
                                customAlert('error',result.message)
                            }
                        }
                    })
                }
            },
            allowOutsideClick: false,
            allowEscapeKey: false,
        })
    })
})