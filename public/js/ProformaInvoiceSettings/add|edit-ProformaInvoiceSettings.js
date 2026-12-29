$(function () {

    const sortable = new Sortable(
        document.getElementById('sortableRows'),
        {
            animation: 200,
            handle: '.drag-handle',
            ghostClass: 'sortable-ghost',
            chosenClass: 'sortable-chosen',
            onEnd: function () {
                let priorities = [];
                let counter = 1;
                $('#sortableRows tr').each(function (index) {
                    priorities.push({
                        id: $(this).data('id'),
                        priority: index + 1
                    });
                    $(this).find('td').eq(0).text(counter)
                    counter++;
                });
                console.log(priorities)
            }
        }
    );


    $("#top_invoice_text").joditEditor()
    $("#bottom_invoice_text").joditEditor()
    $("#payment_terms").joditEditor()
    $(".creditCardNumber").numberInput()
    let creditCounter = $("#creditCardCounter").val()
//     $("#addCreditRow").on('click', function () {
//         $.ajax({
//             url: "/BankAccount/getAllBankAccountList",
//             method: "GET",
//             dataType: "json",
//             success: result => {
//                 let companiesOption = [
//                     `<option value="" disabled selected>یکی از موارد رو انتخاب کنید</option>`
//                 ];
//                 result.forEach(item => {
//                     companiesOption.push(
//                         `<option value="${item.id}">${item.branchName}</option>`
//                     );
//                 });
//                 let html = `
//     <tr>
//         <td class="border">
//             <select name="creditCard[${creditCounter}][bank_id]" class="form-control select2" required>
//                 ${companiesOption.join('')}
//             </select>
//         </td>
//         <td class="border">
//                 <div class="custom-control custom-switch custom-switch-success">
//                         <input type="checkbox"
//                                class="custom-control-input chargesDeductionCheckBox"
//                                checked>
//
//                         <label class="custom-control-label">
//                 <span class="switch-icon-left">
//                     <i class="bx bx-check"></i>
//                 </span>
//                             <span class="switch-icon-right">
//                     <i class="bx bx-x"></i>
//                 </span>
//                         </label>
//                     </div>
//
//             </div>
//         </td>
//     </tr>
// `;
//
//                 $("#creditCardNumber").append(html);
//                 creditCounter++;
//                 $(".creditCardNumber").numberInput()
//             },
//             error: () => {
//                 swal.fire({
//                     icon: "error",
//                     title: "شرکتی یافت نشد"
//                 });
//             }
//         });
//     });
    $("#creditCardNumber").on('click', '.deleteCreditRow', function () {
        let counter = $("#creditCardNumber tr").length;
        if (counter <= 1) {
            swal.fire({
                icon: "warning",
                title: "ثبت شماره کارت الزامی است",
                confirmButtonText: "بستن",
            });
            return false;
        }
        $(this).closest('tr').remove();
    });
    if (creditCounter == "0") {
        $("#addCreditRow").click()
    }
})
$(function () {
    $("#custom_brand_logo_file").on('click', function () {
        let id = $(this).data('id');
        let file = $(this).data('text');
        let src = "/Storage/proformaInvoiceSettings/" + id + "/" + file;

        Swal.fire({
            html: `<embed src="${src}" style="width: 100%;height: 80vh">`,
            width: '80%',
            confirmButtonText: "بستن"
        });
    });
})