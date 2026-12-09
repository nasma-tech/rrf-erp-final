$(function () {
    $(".country_id").on('change', function () {
        let $section = $(this).closest('.card');
        let countryId = $(this).val()
        $(this).getOptionsValue({
            urlAddress: `/states/getStatesFilterByCountry`,
            dataSend: {
                countryId
            }, callback: result => {
                let $state = $section.find('.card-body').find('.state_id');
                let $city = $section.find('.card-body').find('.city_id');
                $state.html(`<option selected disabled>یک استان انتخاب کنید</option>`)
                $city.empty().attr('disabled',true)
                $.each(result, function (key, item) {
                    $state.append(`<option value="${item.id}">${item.title}</option>`);
                });
            }
        })
    })

    $(".state_id").on('change', function () {
        let $section = $(this).closest('.card');
        let value = $(this).val()
        $(this).getOptionsValue({
            urlAddress: `/cities/getFilterCities`,
            dataSend: {
                value
            }, callback: result => {
                let $city = $section.find('.card-body').find('.city_id');
                $city.html(`<option selected disabled>یک شهر انتخاب کنید</option>`)
                $.each(result, function (key, item) {
                    $city.append(`<option value="${item.id}">${item.title}</option>`);
                });
                $city.attr('disabled',false)
            }
        })
    })

    $(".erp-exit-address-delete").on('click',function (e) {
        e.preventDefault();
        swal.fire({
            icon:'warning',
            title:'توجه !',
            text:'از حذف اعلام آدرس اطمینان دارید؟',
            confirmButtonText:'انصراف',
            showDenyButton:true,
            denyButtonText:'حذف',
            preDeny:()=>{
                $(this).closest('form').submit()
            }
        })
    })
    
    $(".erp-exit-address-file-registered").on('click',function () {
        const imageUrl = $(this).data('image');
        if (!imageUrl) {
            return;
        }
        Swal.fire({
            imageAlt: 'فایل آدرس بارگذاری شده',
            showCloseButton: true,
            showConfirmButton: false,
            width: '850px',
            height:'800px',
            html:`<embed src="${imageUrl}" style="width: 100%" height="500px">`,
            background: '#fff',
            customClass: {
                popup: 'erp-address-file-preview'
            }
        });
    })

});