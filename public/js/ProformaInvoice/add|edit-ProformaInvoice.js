$(function () {

    const $steps = $(".stepsCard");
    const $nextButton = $(".nextStepButton");
    const $previousButton = $(".previousStepButton");
    const $submitButton = $(".submitButton");

    const summaryDataRead = () => {

        let data = {
            teamSummary: $("#sale_team_id option:selected").text(),
            customerSummary: $("#contact_name").val(),
            customerCompanySummary: $("#customer_company_title").val(),
            validitySummary: $("#day_validity").val() + ' روز',
            brandSummary: $("#brand_id option:selected").text(),
            productsSummary: [],
            marketerSummary: $("#marketer_id option:selected").text(),
            countrySummary: $("#country_id option:selected").text(),
            stateSummary: $("#state_id option:selected").text(),
            citySummary: $("#city_id option:selected").text(),
            deliverySummary: $("#delivery_date").val() + ' روز',
            paymentTermsSummary: $("#payment_terms").val(),
            bottomInvoiceTextSummary: $("#bottom_invoice_text").val(),
        };

        $("#mainProduct tr").each(function () {

            let $row = $(this).find('td');

            let $productSelect = $row.eq(1).find('.product_id');
            let $packagingSelect = $row.eq(2).find('.product_child_id');

            data.productsSummary.push({
                product: $productSelect.find(':selected').text(),

                packaging: $packagingSelect.find(':selected').text(),

                amount: $row.eq(3).find('.product_amount').val(),

                unitPrice: $row.eq(4).find('.product_unit_price').val(),

                discountAmount: $row.eq(5).find('.discountAmount').val(),

                productSumRowWithOutDiscount: $row.eq(5)
                    .find('.productSumRowWithOutDiscount').val(),

                sumRowUnitPrice: $row.eq(5)
                    .find('.productSumRow').val(),
            });

        });

        $.each(data, function (key, item) {
            if (
                key !== 'productsSummary' &&
                key !== 'paymentTermsSummary' &&
                key !== 'bottomInvoiceTextSummary'
            ) {
                $(`#${key}`).text(item);
            }
        });

        $("#productsSummary").empty();

        $("#productsFooter").empty();

        $.each(data.productsSummary, function (productKey, productData) {

            $("#productsSummary").append(`
                <tr>
                    <td class="border">${productKey + 1}</td>

                    <td class="border">${productData.product}</td>

                    <td class="border">${productData.amount}</td>
                    
                    <td class="border">${productData.packaging}</td>

                    <td class="border">${productData.unitPrice}</td>

                    <td class="border">
                        ${parseFloat(
                String(productData.productSumRowWithOutDiscount || '0')
                    .replaceAll(',', '')
            ).toLocaleString()}
                    </td>

                    <td class="border">${productData.discountAmount}</td>

                    <td class="border">${productData.sumRowUnitPrice}</td>
                </tr>
            `);

        });

        const appendProductFooterRow = (title, amount, className = '') => {

            let $row = $('<tr>').addClass(className);

            $('<td>', {
                class: 'border text-right font-weight-bold',
                colspan: 6
            }).text(title).appendTo($row);

            $('<td>', {
                class: 'border text-center font-weight-bold',
                colspan: 2
            }).text(`${amount || '0'} ریال`).appendTo($row);

            $("#productsFooter").append($row);

        };

        appendProductFooterRow(
            'مجموع قیمت محصولات',
            $("#sumAllProductRow").text()
        );

        appendProductFooterRow(
            'مجموع تخفیفات',
            $("#sumAllDiscountRow").text(),
            'productsFooterDiscount'
        );

        appendProductFooterRow(
            'مبلغ خالص محصولات پس از تخفیف',
            $("#netSumAllProductRow").text()
        );

        $("#mainChargesDeductions .chargesDeductionCheckBox:checked").each(function () {

            let identifier = $(this).data('identifier');

            let title = $(this).closest('tr').find('td').first().text().trim();

            appendProductFooterRow(
                title,
                $(`#${identifier}_tr`).text()
            );

        });

        appendProductFooterRow(
            'مبلغ نهایی پیش فاکتور',
            $("#finalSum").text(),
            'productsFooterFinal'
        );

        $('#paymentTermsSummary').joditEditor({
            value: data.paymentTermsSummary
        });

        $('#bottomInvoiceTextSummary').joditEditor({
            value: data.bottomInvoiceTextSummary
        });

    };

    // دریافت شماره مراحل
    const steps = $steps.map(function () {
        return Number($(this).data("step"));
    }).get().sort((a, b) => a - b);

    // شماره مرحله فعال
    const getActiveStep = () => {
        return Number($steps.filter(".active").data("step")) || steps[0];
    };

    const loadTeamBrands = (teamId, selectedBrandId = null, isInitial = false) => {

        const $brand = $("#brand_id");

        if (!teamId) {
            return;
        }

        teamBrandsRequest = $.ajax({
            url: `/salesTeam/getSalesTeamPermissionBradsByteam/${teamId}`,
            method: 'GET',
            dataType: 'json',

            success: result => {

                // استخراج برندهای تیم انتخاب‌شده
                const brands = Array.isArray(result)
                    ? result
                    : (
                        Array.isArray(result?.[String(teamId)])
                            ? result[String(teamId)]
                            : (
                                Array.isArray(result?.data?.[String(teamId)])
                                    ? result.data[String(teamId)]
                                    : []
                            )
                    );

                // حذف برندهای تکراری
                const uniqueBrands = [
                    ...new Map(
                        brands
                            .filter(item => item?.id)
                            .map(item => [String(item.id), item])
                    ).values()
                ];

                const seenBrands = new Set(
                    uniqueBrands.map(item => String(item.id))
                );

                $brand.empty();

                $brand.append(
                    $('<option>', {
                        value: '',
                        text: 'یکی از برندها را انتخاب کنید',
                        disabled: true,
                        selected: true
                    })
                );

                uniqueBrands.forEach(item => {
                    $brand.append(
                        $('<option>', {
                            value: item.id,
                            text: item.label
                        })
                    );
                });

                $brand.prop('disabled', false);

                // در حالت ویرایش برند قبلی حفظ می‌شود.
                if (
                    selectedBrandId &&
                    seenBrands.has(String(selectedBrandId))
                ) {
                    $brand
                        .val(String(selectedBrandId))
                        .trigger('change', [{
                            preserveProducts: isInitial,
                            preserveSelection: isInitial
                        }]);
                } else {
                    $brand
                        .val('')
                        .trigger('change.select2');
                }
            }
        });
    };
    // نمایش مرحله موردنظر
    const showStep = step => {

        $steps.removeClass("active").hide();

        const $currentStep = $steps.filter(function () {
            return Number($(this).data("step")) === step;
        });

        $currentStep.addClass("active").show();

        // وضعیت دکمه‌ها
        $previousButton.toggle(step !== steps[0]);
        $nextButton.toggle(step !== steps[steps.length - 1]);
        $submitButton.toggle(step === steps[steps.length - 1]);

    };

    // پاک کردن خطای فیلد هنگام تغییر مقدار
    $steps.on("input change", ":input", function () {

        if ($(this).prop("required") && $(this).val() !== "") {
            $(this).removeClass("is-invalid").addClass("is-valid");
        }

    });

    // مقداردهی اولیه
    $steps.hide();

    if (steps.length) {
        showStep(steps[0]);
    }

    const customerNationalCodeOrCompanyCheck = () => {
        return $("#customerNationalCode").val() || $("#customer_company_title").val();
    }
    // مرحله بعد
    $nextButton.on("click", function () {
        if (!$("#need_factor").prop('checked') && !customerNationalCodeOrCompanyCheck()){
            customAlert('warning','ابتدا شماره ملی یا شناسه ملی را وارد کنید')
            return false;
        }
        const currentStep = getActiveStep();
        let $step = $(`#step_${currentStep}`);
        if (!$step.formValidate()) {
            return;
        }
        const nextStep = steps[steps.indexOf(currentStep) + 1];
        if (nextStep !== undefined) {
            showStep(nextStep);
            summaryDataRead();
        }
    });

    // مرحله قبل
    $previousButton.on("click", function () {

        const currentStep = getActiveStep();

        const previousStep = steps[steps.indexOf(currentStep) - 1];

        if (previousStep !== undefined) {
            showStep(previousStep);
        }

    });

    // ثبت نهایی
    $submitButton.on("click", function (e) {

        const currentStep = getActiveStep();

        let $step = $(`#step_${currentStep}`);

        if (!$step.formValidate()) {
            return;
        }

    });

    $("#sale_team_id").on('change',function () {
        let id = $(this).val()
        loadTeamBrands(id)
    })
});