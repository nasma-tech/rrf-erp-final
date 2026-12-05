$(function () {
    $('.showDescription').on('click', function () {
        Swal.fire({
            title: 'توضیحات',
            html: `<textarea class="form-control" readonly style="resize: none" rows="6">${($(this).data('value') ? $(this).data('value') : 'بدون توضیحات')}</textarea>`,
            confirmButtonText: 'بستن'
        })
    })
})