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

        let decodeData = $(this).data('row') || [];

        // تبدیل مقادیر به عدد
        const toNumber = (value) => {
            let number = Number(String(value ?? 0).replace(/,/g, ''));
            return Number.isFinite(number) ? number : 0;
        };

        // فرمت اعداد
        const formatNumber = (value) => {
            return value.toLocaleString('en-US');
        };

        let result = {
            sumAllContract: 0,
            sumAllPaid: 0,
            sumAllContractDebt: 0,
        };

        let tableRows = [];

        $.each(decodeData, function (key, item) {

            let contractPrice = toNumber(item.contractPrice);
            let paid = toNumber(item.paid);

            let contractDebt = Math.max(contractPrice - paid, 0);

            result.sumAllContract += contractPrice;
            result.sumAllPaid += paid;
            result.sumAllContractDebt += contractDebt;

            let tr = $('<tr>');

            tr.append(
                $('<td>').addClass('border').text(key + 1)
            );

            let invoiceLink = $('<a>', {
                href: `/ProformaInvoice/process/${encodeURIComponent(item.invoiceId)}`,
                target: '_blank',
                rel: 'noopener noreferrer'
            }).text(item.invoiceNumber ?? '-');

            tr.append(
                $('<td>').addClass('border').append(invoiceLink)
            );

            tr.append(
                $('<td>').addClass('border').text(item.invoiceDate ?? '-')
            );

            tr.append(
                $('<td>').addClass('border').text(item.contractDate ?? '-')
            );

            tr.append(
                $('<td>').addClass('border').text(item.brand ?? '-')
            );

            tr.append(
                $('<td>').addClass('border').text(item.customer ?? '-')
            );

            tr.append(
                $('<td>').addClass('border').text(item.customerCompany ?? '-')
            );

            tr.append(
                $('<td>').addClass('border').text(formatNumber(contractPrice))
            );

            tr.append(
                $('<td>').addClass('border').text(formatNumber(paid))
            );

            tr.append(
                $('<td>').addClass('border').text(formatNumber(contractDebt))
            );

            tableRows.push(tr);
        });

        Swal.fire({
            html: makeDetailTable(),
            width: '80%',
            confirmButtonText: 'بستن',

            didOpen: function () {

                // پاک کردن اطلاعات قبلی
                $("#mainTbodyReport").empty();

                // اضافه کردن ردیف‌ها
                $("#mainTbodyReport").append(tableRows);

                // نمایش مجموع‌ها
                $.each(result, function (key, value) {
                    $(`#${key}`).text(formatNumber(value));
                });
            }
        });

    });
})