$(function () {

    $(".changeCode").on('change', function () {
        let typeData = $(this).data('type');
        let id = $(this).data('id');
        let value = $(this).data('last');
        let dictionary = {
            trade_comprehensive_code: 'کد جامع تجارت',
            tax_code: 'کد مالیاتی',
            hotra_code: 'کد هاترا',
        }
        let changeOrAdd = !(value);

        swal.fire({
            icon: 'question',
            title: `از ${(changeOrAdd) ? 'افزودن' : 'تغییر'} اطمینان دارید؟`,
            text: `شما در حال ${(changeOrAdd) ? 'افزودن' : 'تغییر'} ${dictionary[typeData]} هستید`,
            confirmButtonText: 'تایید',
            showDenyButton: true,
            denyButtonText: 'انصراف',
            preConfirm: () => {
                $.ajax({
                    url: '/Products/createOrChange',
                    type: 'POST',
                    data: {
                        id: id,
                        value: $(this).val(),
                        typeData: typeData
                    },
                    dataType: 'json',
                    success: result=> {
                        customAlert('success', result.message);
                    },
                    error: result=> {
                        customAlert('error', 'خطا در ثبت اطلاعات');
                    }
                });
            },
            preDeny: () => {
                $(this).val(value)
            },
            allowOutsideClick: () => {
                return false;
            },
            allowEscapeKey: () => {
               return false;
            }
        })
    })
})