$(function () {
    const sumAll = (partId) => {
        let result = {
            sum: 0,
            totalSum: 0,
        };
        $(`.outBandAmount_${partId}`).each(function () {
            let $row = $(this).closest('tr');
            let outBandValue = parseFloat(($(this).val() || '0').toString().replaceAll(',', '')) || 0;
            let unitPrice = parseFloat(($row.find('.finalUnitPrice').val() || '0').toString().replaceAll(',', '')) || 0;
            result.sum += outBandValue * unitPrice;
        });
        let finalSum = result.sum;
        $(`#sumPart_${partId}`).text(parseInt(result.sum).toLocaleString('en-US'));
        let $firstRow = $(`.outBandAmount_${partId}`).first().closest('tr');
        let percentageAmount = 0;
        $firstRow.find('.chargesDeductionInputs').each(function () {
            let coefficient = parseFloat($(this).data('coefficient')) || 1;
            let merge = Number($(this).data('merge'));
            let identifier = $(this).data('identifier');
            let makeResultId = `sumResult_${identifier}_${partId}`;
            let calculateBase = merge ? result.sum : finalSum;
            percentageAmount = calculateBase * (coefficient - 1);
            finalSum += percentageAmount;
            $(`#${makeResultId}`).text(
                parseInt(percentageAmount).toLocaleString('en-US')
            );
        });
        result.totalSum = finalSum;
        $(`#exitSumPart_${partId}`).text(
            parseInt(result.totalSum).toLocaleString('en-US')
        );
        return result;
    };
    $(".outBandAmount").on('input', function () {
        let $row = $(this).closest('tr').find('td');
        let exitValue = parseFloat($(this).val().replaceAll(',',''));
        let allocationAmount = parseFloat($row.eq(0).find('.allocationAmount').val());
        let partId = $row.eq(0).find('.finalUnitPrice').data('part');
        if (allocationAmount < exitValue){
            $(this).val(allocationAmount.toLocaleString())
            customAlert('warning','بیشتر از مقدار اولیه تخصیص نمیتوانید وارد کنید')
        }else {
            sumAll(partId)
        }
    }).priceInput()

    $(".outBandAmount").each(function () {
        let $row = $(this).closest('tr').find('td');
        let partId = $row.eq(0).find('.finalUnitPrice').data('part');
        sumAll(partId)
    })
    $(document).on('input', '.outBandAmount', function () {
        let max = parseFloat($(this).attr('max'));
        let value = parseFloat($(this).val());
        if (value > max) {
            $(this).val(max);
        }
    });

    $(".exitPartSubmit").on('click', function (e) {
        e.preventDefault();
        let partId = $(this).data('part');
        let totalSumPart = parseInt(sumAll(partId).totalSum);
        let approvedPaymentPart = parseInt($("#approvedPaymentPart").val())
        if (totalSumPart <= approvedPaymentPart) {
            $(`#formExitPart_${partId}`).submit();
        } else {
            const makeDebt = (sumPart, approvedPaymentPart) => {
                let calculate = Math.abs(approvedPaymentPart - sumPart);
                return `
        <div class="part-financial-summary">
            <div class="part-financial-summary-header">
                <i class="bx bx-calculator"></i>
                <span>خلاصه وضعیت مالی پارت</span>
            </div>
            <div class="part-financial-summary-body">
                <div class="part-financial-row">
                    <div class="part-financial-label">
                        <span class="part-financial-icon received">
                            <i class="bx bx-wallet"></i>
                        </span>
                        <span>مجموع واریزی تخصیص داده شده</span>
                    </div>
                    <div class="part-financial-value received-value">
                        ${approvedPaymentPart.toLocaleString()}
                        <small>ریال</small>
                    </div>
                </div>
                <div class="part-financial-row">
                    <div class="part-financial-label">
                        <span class="part-financial-icon total">
                            <i class="bx bx-receipt"></i>
                        </span>
                        <span>جمع کل پارت</span>
                    </div>
                    <div class="part-financial-value">
                        ${sumPart.toLocaleString()}
                        <small>ریال</small>
                    </div>
                </div>
                <div class="part-financial-row part-financial-balance">
                    <div class="part-financial-label">
                        <span class="part-financial-icon balance">
                            <i class="bx bx-money"></i>
                        </span>
                        <span>مانده بدهی پارت</span>
                    </div>

                    <div class="part-financial-value balance-value">
                        ${calculate.toLocaleString()}
                        <small>ریال</small>
                    </div>
                </div>
            </div>
        </div>
    `;
            };
            Swal.fire({
                icon: 'warning',
                title: 'توجه!',
                width: 'min(540px, calc(100vw - 24px))',
                html: makeDebt(totalSumPart, approvedPaymentPart),
                confirmButtonText: 'تأیید',
                showDenyButton: true,
                denyButtonText: 'انصراف',
                customClass: {
                    popup: 'erp-debt-popup',
                    htmlContainer: 'erp-debt-content',
                    actions: 'erp-debt-actions'
                },
                buttonsStyling: true,
                preConfirm: () => {
                    $(`#formExitPart_${partId}`).submit()
                }
            });
        }

    })

    $(".settlementPartButton").on('click', function (e) {
        let partId = $(this).data('part');
        e.preventDefault();
        swal.fire({
            icon: 'question',
            title: 'از تخصیص واریز به این پارت اطمینان دارید؟',
            confirmButtonText: 'تایید',
            showDenyButton: true,
            denyButtonText: 'انصراف',
            preConfirm: () => {
                $(`#formExitPart_${partId}`).submit()
            }
        })
    })
})