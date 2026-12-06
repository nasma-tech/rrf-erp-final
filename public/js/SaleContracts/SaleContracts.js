$(function () {
    let contractId = $("#contractId").val()
    $(".closeContractButton").on('click',function () {
        let type = $(this).data('type');
        let message = {
            cancelContract:'لغو قرارداد',
            endContract:'بستن قرارداد',
        }
        swal.fire({
            icon: 'warning',
            title: `<h6>از ${message[type]} اطمینان دارید؟</h6>`,
            confirmButtonText: 'تایید',
            showDenyButton: true,
            denyButtonText: 'انصراف',
            preConfirm: () => {
                $.ajax({
                    url: '/SaleContracts/closeContract',
                    type: 'POST',
                    dataType:'json',
                    data: {
                        contractId,
                        type
                    },
                    success: result => {
                        customAlert('success',result.message)
                        window.location.reload()
                    },
                    error: result =>{
                        let res = JSON.parse(result.responseText);
                        customAlert('error',res.message)
                    }
                })
            }
        })

    })
})