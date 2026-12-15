$(function () {
    $(".viewDescription").on('click', function () {
        let text = $(this).data('text')
        swal.fire({
            icon: 'info',
            text: `${text}`,
            confirmButtonText: 'بستن'
        })
    })

    $(".exitPartsExceptionButton").on('click', function () {
        let exitPartId = $(this).data('exitpart')
        swal.fire({
            icon: 'warning',
            title: 'از خروج با بدهی اطمینان دارید؟',
            confirmButtonText: 'تایید',
            showDenyButton: true,
            denyButtonText:'انصراف',
            preConfirm:()=>{
                $.ajax({
                    url:'/ProductExitParts/exitPartsException',
                    type:'POST',
                    dataType:'json',
                    data:{
                        exitPartId
                    },
                    success:result=>{
                        if (result.success){
                            customAlert('success',result.message)
                            setTimeout(function () {
                                window.location.reload()
                            },1200)
                            $(this).remove()
                        }else {
                            customAlert('error',result.message)
                        }
                    }
                })
            }
        })
    })
})