$(function () {
    let getLocation = window.location.href;
    $("#reloadButton").attr('href', getLocation);
    $("#backBtn").on('click', function (event) {
        event.preventDefault();
        history.back(1);
    });

    // return false
    $('.select2').select2({
        width: '100%',
        dir: 'rtl'
    });

    $(document).validateFormBeforeSend({
        checkRequiredAttribute: true
    })

    //read data table
    if ($('.tableDataShow').length > 0) {
        dataTable('.tableDataShow')
    }

    //ajax for delete
    $(".deleteButtonMain").on('click', function () {
        let urlButton = $(this).attr('rel');
        Swal.fire({
            icon: 'question',
            title: 'حذف شود؟',
            text: 'آیا از حذف این مورد اطمینان دارید؟',
            confirmButtonText: 'حذف',
            confirmButtonColor: '#FF2829',
            showCancelButton: true,
            cancelButtonText: 'انصراف',
            preConfirm: () => {
                $.ajax({
                    url: urlButton,
                    type: 'POST',
                    success: result => {
                        if (result.status === "Successful") {
                            Swal.fire({
                                icon: 'success',
                                title: 'با موفقیت حذف شد',
                                timer: 3000,
                                allowOutsideClick: () => {
                                    location.reload();
                                },
                                didClose: () => {
                                    location.reload();
                                },
                                confirmButtonText: 'بستن',
                                preConfirm: () => {
                                    location.reload();
                                }
                            });
                        } else {
                            Swal.fire({
                                icon: 'error',
                                title: 'حذف با خطا مواجه شد',
                                text: 'جهت رفع مشکل با پشتیبانی تماس بگیرید',
                                confirmButtonText: 'بستن'
                            });
                        }
                    }
                });
            }
        });
    });

    $(".showImage").on('click', function () {
        let imageAddress = $(this).data('image')
        let modalTitle = $(this).data('modal-title')
        let description = $(this).data('modal-description')
        let extension = imageAddress.split('.')
        Swal.fire({
            title: ((checkIsSet(modalTitle)) ? modalTitle : 'تایید مشتری'),
            width: '80rem',
            html: `${(end(extension) === "pdf" ? `<embed src="${imageAddress}" style="width: 100%;height: 80vh">` : `<img src="${imageAddress}" alt="" style="width: 100%">`)}${((checkIsSet(description)) ? `<br><spab>توضیحات: ${description}</spab>` : ``)}`,
            confirmButtonText: 'بستن',
        })
    })

    //card Loader for each ajax
    let ajaxCardLoader = null;

    $(document).ajaxStart(function () {
        ajaxCardLoader = oilCardLoader(".card:not(.no-cardLoader)");
    });

    $(document).ajaxStop(function () {
        if (ajaxCardLoader) {
            ajaxCardLoader.hide();
            ajaxCardLoader = null;
        }
    });

    //flash card
    $('.erp-flash--success').each(function () {
        const $message = $(this);
        setTimeout(function () {
            if (!$message.length) return;
            if ($message.hasClass('erp-flash--hiding')) return;
            $message.addClass('erp-flash--hiding');
            $message.stop(true, true).animate({
                opacity: 0,
                top: '-10px'
            }, {
                duration: 450,
                easing: 'swing',
                complete: function () {
                    $message.slideUp(500, function () {
                        $message.remove();
                    });
                }
            });
        }, 4000);
    });


});