$(function () {
    $(".approveInvoiceButton").on('click', function () {
        let confirm = $(this).data('confirm');
        let invoiceId = $(this).data('invoice');
        let statusTitle = {
            '1': 'از تایید پیشفاکتور اطمینان دارید؟',
            '2': 'از عدم تایید پیشفاکتور اطمینان دارید؟'
        }
        swal.fire({
            icon: 'warning',
            title: `<h5>${statusTitle[confirm]}</h5>`,
            confirmButtonText: 'تایید',
            showDenyButton: true,
            denyButtonText: 'انصراف',
            preConfirm: () => {
                $.ajax({
                    url: '/ProformaInvoice/approveInvoice',
                    type: 'POST',
                    data: {
                        invoiceId,
                        confirm,
                    }, success: result => {
                        if (result.success){
                            customAlert('success',result.message)
                            setTimeout(function (){
                                window.location.reload()
                            },1000)
                            $(this).closest('.erp-notification-actions').remove()
                        }else {
                            customAlert('error',result.message)
                        }
                    }
                })
            }
        })
    })


    $("[data-min], [data-max]").each(function () {
        const $input = $(this);

        $input.setInputMinMax(
            $input.data("min") ?? null,
            $input.data("max") ?? null,
        );
    });

})