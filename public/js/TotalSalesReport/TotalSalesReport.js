$(function () {
    filterMonthWithName({fromMonthId: "firstMonth", toMonthId: "secondMonth"})

    const makeDetailTable = () => {
        return `
        <div class="card contract-report-card border">
            <div class="card-content">
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table table-hover table-striped font-small-2">
                <thead class="thead-dark">
                    <tr>
                        <th class="border">#</th>
                        <th class="border">شماره پیشفاکتور</th>
                        <th class="border">تاریخ صدور</th>
                        <th class="border">تاریخ قرارداد</th>
                        <th class="border">برند</th>
                        <th class="border">مشتری</th>
                        <th class="border">شرکت</th>
                        <th class="border">مبلغ کل قرارداد (ریال)</th>
                        <th class="border">مقدار تسویه (ریال)</th>
                        <th class="border">بدهی (ریال)</th>
                    </tr>
                </thead>
                <tbody id="mainTbodyReport"></tbody>
                <tfoot class="thead-dark" id="totalSumRow">
                    <tr>
                        <th class="border" colspan="7">جمع کل</th>
                        <th class="border" id="sumAllContract"></th>
                        <th class="border" id="sumAllPaid"></th>
                        <th class="border" id="sumAllContractDebt"></th>
                    </tr>
                </tfoot>
            </table>
                    </div>
                </div>
            </div>
            <div class="card-footer border-top d-flex justify-content-start">
                <small class="text-danger font-size-small">
                <i class="bx bx-sort-alt-2"></i>
                ترتیب گزارش بر اساس تاریخ قرارداد میباشد
                </small>
                <small class="text-danger font-size-small">
                <i class="bx bx-sort-alt-2"></i>
                گزارش نمونه ها در این گزارش اعمال نشده است
                </small>
            </div>
        </div>
      `
    }
    $(".showDataContract").on('click', function () {
        let decodeData = $(this).data('row');
        swal.fire({
            html: makeDetailTable(),
            width: '80%',
            confirmButtonText: 'بستن'
        })
        let result = {
            sumAllContract: 0,
            sumAllPaid: 0,
            sumAllContractDebt: 0,
        };
        $.each(decodeData, function (key, item) {
            result.sumAllContract += parseInt(item.contractPrice);
            result.sumAllPaid += parseInt(item.paid);
            result.sumAllContractDebt += ((result.sumAllContract - result.sumAllPaid >= 0) ? result.sumAllContract - result.sumAllPaid : 0);
            $("#mainTbodyReport").append(`
                <tr>
                    <td class="border">${key + 1}</td>
                    <td class="border">
                        <a target="_blank" href="/ProformaInvoice/process/${item.invoiceId}">${item.invoiceNumber}</a>
                    </td>
                    <td class="border">
                        ${item.invoiceDate}
                    </td>
                    <td class="border">
                        ${item.contractDate}
                    </td>
                    <td class="border">
                        ${item.brand}
                    </td>
                    <td class="border">
                        ${item.customer}
                    </td>
                    <td class="border">
                        ${((item.customerCompany != null) ? item.customerCompany : ' - ')}
                    </td>
                    <td class="border">
                        ${parseInt(item.contractPrice).toLocaleString()}
                    </td>
                    <td class="border">
                        ${parseInt(item.paid).toLocaleString()}
                    </td>
                    <td class="border">
                        ${((parseInt(item.contractPrice) - parseInt(item.paid) >= 0) ? (parseInt(item.contractPrice) - parseInt(item.paid)).toLocaleString() : 0)}
                    </td>
                </tr>
            `)
        })
        $.each(result, function (key, item) {
            console.log(key)
            $(`#${key}`).text(item.toLocaleString())
        })
    })
})