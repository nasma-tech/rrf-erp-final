$(function () {
    $("#cheque_amount").priceInput()
    $("#depositDate,#status_date,#destination_deposit_date").datePicker()
    $("[name=cheque_status]").change(function () {
        let value = $(this).val()
        if (value == 'returned') {
            $("#returnReasonWrapper").slideDown().find("[name=return_reason]").attr({
                required: true,
                disabled: false
            })
        } else {
            $("#returnReasonWrapper").slideUp().find("[name=return_reason]").attr({
                required: false,
                disabled: true
            }).val('')
        }
    })

    $("#bank_account_id").change(function () {
        let accountNumber = $(this).find(':selected').data('accountnumber')
        $("#destination_account").val(accountNumber)
    })
})