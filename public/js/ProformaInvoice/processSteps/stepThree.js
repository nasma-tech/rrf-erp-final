$(function () {

    const $form = $("#allocationForm");
    const $warehouse = $("#allocationWarehouseId");
    const $inquiryElement = $("#allocationInquiryElement");
    const $submit = $("#submitProductPart");

    let inventoryData = {};
    let inventoryRequest = null;

    const numberFormat = (number) => {
        return Number(number).toLocaleString('en-US', {
            maximumFractionDigits: 8
        });
    };

    const escapeHtml = (value) => String(value ?? '').replace(
        /[&<>"']/g,
        char => ({
            '&': '&amp;',
            '<': '&lt;',
            '>': '&gt;',
            '"': '&quot;',
            "'": '&#039;'
        })[char]
    );

    const getInventoryKey = ($input) => {

        const productId = $input.data('product_id');
        const productChildId = $input.data('product_child_id') || 0;

        return `${productId}_${productChildId}`;
    };

    // Reset allocation

    const resetAllocation = () => {

        inventoryData = {};

        $inquiryElement.hide().empty();

        $(".allocationEnteredAmountInput")
            .val('')
            .prop('disabled', true)
            .removeClass('is-invalid');

        $(".allocationSelectInvoiceProduct").prop({
            disabled: true,
            checked: false
        });

        $submit.prop('disabled', true);

        $(".allocationEnteredAmountInput").each(function () {

            const id = $(this).data('id');
            const maxAmount = Number($(this).data('max'));

            $(`#allocationAvailableAmountInput_${id}`).val('0');

            if (maxAmount <= 0) {

                $(`#allocationStatus_${id}`).html(`
                    <span class="badge badge-light-success">
                        تخصیص کامل
                    </span>
                `);

            } else {

                $(`#allocationStatus_${id}`).html(`
                    <span class="badge badge-light-secondary">
                        در انتظار استعلام
                    </span>
                `);

            }

        });

    };

    // Warehouse inventory table

    const warehouseInquiryElement = (data) => {

        let tbody = ``;
        let counter = 0;

        $.each(data.data, function (_, value) {

            const product = value.productData;

            const packagingInventory = [
                value.selected_inventory,
                ...value.other_packaging_inventory
            ];

            $.each(packagingInventory, function (_, item) {

                const productChildId = item.product_child_id || 0;
                const inventoryKey = `${product.id}_${productChildId}`;

                const physicalInventory =
                    Number(item.total_entry) - Number(item.total_exit);

                const reservedAmount = Number(item.total_reserved);
                const availableAmount = Number(item.total_remaining);
                const allocatableAmount = Math.max(0, availableAmount);

                inventoryData[inventoryKey] = {
                    productId: product.id,
                    productChildId: productChildId,
                    label: item.label,
                    convertRatio: productChildId
                        ? product.product_children.find(child => Number(child.id) === Number(productChildId))?.convert_ratio ?? item.convert_ratio
                        : 1,
                    physical: physicalInventory,
                    reserved: reservedAmount,
                    available: allocatableAmount
                };

                const badgeClass = productChildId
                    ? 'badge-light-success'
                    : 'badge-light-primary';

                tbody += `
                    <tr>

                        <td class="border">
                            ${++counter}
                        </td>

                        <td class="border">
                            ${escapeHtml(product.serial_number)} -
                            ${escapeHtml(product.label)}
                        </td>

                        <td class="border">
                            <span class="badge ${badgeClass}">
                                ${escapeHtml(item.label)}
                            </span>
                        </td>

                        <td class="border">
                            ${numberFormat(item.convert_ratio)}
                        </td>

                        <td class="border font-weight-bold">
                            ${numberFormat(physicalInventory)}
                        </td>

                        <td class="border text-warning">
                            ${numberFormat(reservedAmount)}
                        </td>

                        <td class="border ${availableAmount < 0 ? 'text-danger' : 'text-success'}">
                            ${numberFormat(availableAmount)}
                        </td>

                        <td class="border">
                            <span id="warehouseInquiryAllocated_${inventoryKey}">
                                0
                            </span>
                        </td>

                        <td class="border font-weight-bold">
                            <span id="warehouseInquiryRemaining_${inventoryKey}">
                                ${numberFormat(allocatableAmount)}
                            </span>
                        </td>

                    </tr>
                `;

            });

        });

        return `
            <div class="divider">
                <div class="divider-text">
                    موجودی انبار به تفکیک بسته‌بندی
                </div>
            </div>

            <div class="d-flex justify-content-end mb-1">

                <button type="button"
                        class="btn btn-sm btn-light-primary"
                        id="refreshAllocationInventory">

                    <i class="bx bx-refresh"></i>
                    به‌روزرسانی موجودی

                </button>

            </div>

            <div class="table-responsive">

                <table class="table table-hover table-striped text-center">

                    <thead class="thead-dark">
                    <tr>
                        <th class="border">#</th>
                        <th class="border">نام محصول</th>
                        <th class="border">بسته‌بندی</th>
                        <th class="border">ضریب</th>
                        <th class="border">موجودی فیزیکی</th>
                        <th class="border">رزرو شده</th>
                        <th class="border">موجودی آزاد</th>
                        <th class="border">تخصیص جاری</th>
                        <th class="border">مانده پس از تخصیص</th>
                    </tr>
                    </thead>

                    <tbody>
                        ${tbody || `
                            <tr>
                                <td class="border" colspan="9">
                                    اطلاعات موجودی یافت نشد.
                                </td>
                            </tr>
                        `}
                    </tbody>

                </table>

            </div>
        `;
    };

    // Get warehouse inventory

    const inventoryInquiry = () => {

        if (inventoryRequest) {
            inventoryRequest.abort();
            inventoryRequest = null;
        }

        resetAllocation();

        const warehouseId = $warehouse.val();

        if (!warehouseId) {
            return;
        }

        $inquiryElement.show().html(`
            <div class="alert alert-info">
                <div class="spinner-border spinner-border-sm"
                     role="status"></div>
                در حال استعلام موجودی انبار...
            </div>
        `);

        inventoryRequest = $.ajax({
            url: "/ProformaInvoice/inventoryInquiryByInvoiceForm",
            method: "POST",
            dataType: "json",
            data: {
                csrfToken: csrfToken(),
                warehouse_id: warehouseId,
                invoice_id: $("#invoiceId").val()
            },
            success: function (result) {

                if (!result || !result.data ||
                    result.status === false || result.status === 'error') {

                    $inquiryElement.hide().empty();

                    customAlert(
                        'error',
                        result?.message || 'خطا در دریافت موجودی انبار'
                    );

                    return;
                }

                $inquiryElement.html(warehouseInquiryElement(result));

                $(".allocationEnteredAmountInput").each(function () {

                    const $input = $(this);
                    const id = $input.data('id');
                    const inventoryKey = getInventoryKey($input);

                    const inventory = inventoryData[inventoryKey];
                    const maxAmount = Number($input.data('max'));
                    const availableAmount = inventory?.available ?? 0;

                    $(`#allocationAvailableAmountInput_${id}`)
                        .val(numberFormat(Math.min(maxAmount, availableAmount)));

                    $(`#allocationSelectInvoiceProduct_${id}`)
                        .prop('disabled', maxAmount <= 0 || availableAmount <= 0);

                    const maxAllowedAmount = Math.min(maxAmount, availableAmount);

                    $input.setInputMinMax(
                        0,
                        Math.max(0, maxAllowedAmount),
                        true
                    );

                });

                updateAllocation();

            },
            error: function (xhr, status) {

                if (status !== 'abort') {

                    $inquiryElement.hide().empty();

                    customAlert(
                        'error',
                        xhr.responseJSON?.message || 'خطا در دریافت موجودی انبار'
                    );

                }

            },
            complete: function () {
                inventoryRequest = null;
            }
        });

    };

    // Calculate allocation

    const getRatioInteger = (ratio) => {

        const value = String(ratio);

        if (!/^\d+(?:\.\d{1,8})?$/.test(value)) {
            return 0n;
        }

        const [integer, decimal = ''] = value.split('.');

        return BigInt(integer + decimal.padEnd(8, '0'));
    };

    const getGCD = (a, b) => {

        while (b !== 0n) {
            [a, b] = [b, a % b];
        }

        return a;
    };

// Get possible packaging conversions

    const getConversionOptions = ($input) => {

        const inventoryKey = getInventoryKey($input);
        const target = inventoryData[inventoryKey];

        let output = [];

        if (!target) {
            return output;
        }

        $.each(inventoryData, function (key, source) {

            if (key === inventoryKey ||
                source.productId !== target.productId ||
                source.available < 1) {

                return;
            }

            const sourceRatio = getRatioInteger(source.convertRatio);
            const targetRatio = getRatioInteger(target.convertRatio);

            if (sourceRatio <= 0n || targetRatio <= 0n) {
                return;
            }

            const gcd = getGCD(sourceRatio, targetRatio);

            const sourceStep = Number(targetRatio / gcd);
            const targetStep = Number(sourceRatio / gcd);

            const maxAmount = 99999999999999;

            const maxConversions = Math.min(
                Math.floor(source.available / sourceStep),
                Math.floor(maxAmount / sourceStep),
                Math.floor(maxAmount / targetStep)
            );

            if (maxConversions < 1) {
                return;
            }

            output.push({
                productChildId: source.productChildId,
                label: source.label,
                targetLabel: target.label,
                sourceRatio: source.convertRatio,
                targetRatio: target.convertRatio,
                available: source.available,
                sourceStep: sourceStep,
                targetStep: targetStep,
                maxConversions: maxConversions,
                maxSourceAmount: maxConversions * sourceStep,
                maxTargetAmount: maxConversions * targetStep
            });

        });

        return output;
    };

    function updateAllocation($changedInput = null) {

        let allocationData = {};
        let hasError = false;
        let alertMessage = null;

        // Control changed input

        if ($changedInput && !$changedInput.prop('disabled')) {

            const inventoryKey = getInventoryKey($changedInput);
            const inventory = inventoryData[inventoryKey];

            const availableAmount = inventory?.available ?? 0;
            const maxAmount = Number($changedInput.data('max'));

            let enteredAmount = Number($changedInput.removeSeparator());
            let otherAllocations = 0;

            $(".allocationEnteredAmountInput:enabled").each(function () {

                const $input = $(this);

                if (!$input.is($changedInput) &&
                    getInventoryKey($input) === inventoryKey) {

                    otherAllocations += Number($input.removeSeparator()) || 0;

                }

            });

            const maxAllowedAmount = Math.max(
                0,
                Math.min(
                    maxAmount,
                    availableAmount - otherAllocations
                )
            );

            if (enteredAmount > maxAllowedAmount) {

                $changedInput.val(numberFormat(maxAllowedAmount));

                alertMessage = 'مقدار تخصیص بیشتر از سقف مجاز یا موجودی بسته‌بندی انبار است';

            }

        }

        // Calculate total allocation by product and packaging

        $(".allocationEnteredAmountInput:enabled").each(function () {

            const $input = $(this);
            const inventoryKey = getInventoryKey($input);

            const amount = Number($input.removeSeparator());
            const maxAmount = Number($input.data('max'));

            if (!allocationData[inventoryKey]) {
                allocationData[inventoryKey] = 0;
            }

            if (!Number.isFinite(amount) ||
                amount <= 0 ||
                amount > maxAmount) {

                $input.addClass('is-invalid');

                hasError = true;

                return;
            }

            $input.removeClass('is-invalid');

            allocationData[inventoryKey] += amount;

        });

        // Update warehouse inventory table

        $.each(inventoryData, function (inventoryKey, item) {

            const allocatedAmount = allocationData[inventoryKey] || 0;
            const remainingAmount = item.available - allocatedAmount;

            if (remainingAmount < -0.00000001) {
                hasError = true;
            }

            $(`#warehouseInquiryAllocated_${inventoryKey}`)
                .text(numberFormat(allocatedAmount));

            $(`#warehouseInquiryRemaining_${inventoryKey}`)
                .text(numberFormat(Math.max(0, remainingAmount)));

        });

        // Update invoice allocation rows

        $(".allocationEnteredAmountInput").each(function () {

            const $input = $(this);

            const id = $input.data('id');
            const inventoryKey = getInventoryKey($input);

            const inventory = inventoryData[inventoryKey];

            const maxAmount = Number($input.data('max'));
            const availableAmount = inventory?.available ?? 0;

            const currentAmount = $input.prop('disabled')
                ? 0
                : Number($input.removeSeparator()) || 0;

            const otherAllocations = Math.max(
                0,
                (allocationData[inventoryKey] || 0) - currentAmount
            );

            const maxAllowedAmount = Math.max(
                0,
                Math.min(
                    maxAmount,
                    availableAmount - otherAllocations
                )
            );

            $(`#allocationAvailableAmountInput_${id}`)
                .val(numberFormat(maxAllowedAmount));

            let status = '';

            if (maxAmount <= 0) {

                status = `
                    <span class="badge badge-light-success">
                        تخصیص کامل
                    </span>
                `;

            } else if (availableAmount <= 0) {

                status = `
                    <span class="badge badge-light-danger">
                        فاقد موجودی
                    </span>
                `;

            } else if (currentAmount > 0 &&
                currentAmount <= maxAllowedAmount) {

                status = `
                    <span class="badge badge-light-primary">
                        آماده ثبت
                    </span>
                `;

            } else if (maxAllowedAmount <= 0) {

                status = `
                    <span class="badge badge-light-danger">
                        موجودی مصرف شده
                    </span>
                `;

            } else if (maxAllowedAmount < maxAmount) {

                status = `
                    <span class="badge badge-light-warning">
                        کسری موجودی
                    </span>
                `;

            } else {

                status = `
                    <span class="badge badge-light-success">
                        قابل تخصیص
                    </span>
                `;

            }

            const shortage = Math.max(0, maxAmount - maxAllowedAmount);

            if (shortage > 0) {

                const conversionOptions = getConversionOptions($input);

                if (conversionOptions.length > 0) {

                    status += `
            <div class="mt-1">

                <button type="button"
                        class="btn btn-sm btn-light-primary quickPackagingConversion"
                        data-id="${id}"
                        data-shortage="${shortage}">

                    <i class="bx bx-transfer"></i>
                    تبدیل سریع

                </button>

            </div>
        `;

                }

            }

            $(`#allocationStatus_${id}`).html(status);

            $(`#allocationSelectInvoiceProduct_${id}`)
                .prop(
                    'disabled',
                    maxAmount <= 0 ||
                    (maxAllowedAmount <= 0 && $input.prop('disabled'))
                );

            if (!$input.prop('disabled') &&
                currentAmount > maxAllowedAmount + 0.00000001) {

                $input.addClass('is-invalid');

                hasError = true;

            }

        });

        if (alertMessage) {
            customAlert('warning', alertMessage);
        }

        const hasSelectedProduct =
            $(".allocationSelectInvoiceProduct:checked").length > 0;

        $submit.prop(
            'disabled',
            hasError || !hasSelectedProduct || !$warehouse.val()
        );

        return !hasError && hasSelectedProduct;
    }

    // Warehouse change

    $warehouse.on('change', function () {
        inventoryInquiry();
    });

    // Refresh inventory

    $(document).on('click', '#refreshAllocationInventory', function () {
        inventoryInquiry();
    });

    //quick conversion

    $(document).on('click', '.quickPackagingConversion', function () {

        const id = $(this).data('id');
        const shortage = Number($(this).data('shortage'));

        const $input = $(`#allocationEnteredAmountInput_${id}`);

        const conversionOptions = getConversionOptions($input);

        if (!conversionOptions.length) {

            customAlert('warning', 'بسته‌بندی قابل تبدیل یافت نشد');

            return;
        }

        const warehouseId = $warehouse.val();
        const invoiceId = $("#invoiceId").val();

        let options = '';

        $.each(conversionOptions, function (index, item) {

            options += `
            <option value="${index}">
                ${escapeHtml(item.label)}
                - موجودی: ${numberFormat(item.available)}
            </option>
        `;

        });

        Swal.fire({
            title: 'تبدیل سریع بسته‌بندی',
            width: 750,
            html: `
            <div class="text-right">

                <div class="alert alert-warning text-center">
                    کسری موجودی:
                    <strong>${numberFormat(shortage)}</strong>
                    ${escapeHtml(conversionOptions[0].targetLabel)}
                </div>

                <div class="form-group">
                    <label>بسته‌بندی مبدأ</label>

                    <select class="form-control"
                            id="quickConversionSource">

                        ${options}

                    </select>
                </div>

                <div class="form-group">
                    <label>بسته‌بندی مقصد</label>

                    <input type="text"
                           class="form-control"
                           readonly
                           value="${escapeHtml(conversionOptions[0].targetLabel)}">
                </div>

                <div class="row">

                    <div class="col-md-6">

                        <div class="form-group">

                            <label>مقدار درخواستی تبدیل</label>

                            <input type="text"
                                   class="form-control"
                                   id="quickConversionAmount">

                            <small class="text-muted"
                                   id="quickConversionHelp">
                            </small>

                        </div>

                    </div>

                    <div class="col-md-6">

                        <div class="form-group">

                            <label>مقدار تولید بسته‌بندی مقصد</label>

                            <input type="text"
                                   class="form-control"
                                   id="quickConversionTargetAmount"
                                   readonly>

                        </div>

                    </div>

                </div>

                <div class="border rounded p-2 mb-1">

                    <div class="row text-center">

                        <div class="col-md-4">
                            <small>نسبت تبدیل</small>
                            <h5 id="quickConversionRatio">0</h5>
                        </div>

                        <div class="col-md-4">
                            <small>مصرف واقعی مبدأ</small>
                            <h5 id="quickConversionActualAmount">0</h5>
                        </div>

                        <div class="col-md-4">
                            <small>مانده موجودی مبدأ</small>
                            <h5 id="quickConversionRemaining">0</h5>
                        </div>

                        <div class="col-md-6 mt-1">
                            <small>مقدار تبدیل نشده</small>
                            <h5 class="text-warning"
                                id="quickConversionUnconverted">0</h5>
                        </div>

                        <div class="col-md-6 mt-1">
                            <small>کسری پس از تبدیل</small>
                            <h5 class="text-danger"
                                id="quickConversionShortage">0</h5>
                        </div>

                    </div>

                </div>

                <div class="alert alert-warning d-none"
                     id="quickConversionWarning">
                </div>

                <small class="text-muted">
                    پس از ثبت تبدیل، موجودی انبار مجدداً استعلام می‌شود
                    و مقادیر تخصیص ثبت‌نشده پاک خواهند شد.
                </small>

            </div>
        `,
            showCancelButton: true,
            confirmButtonText: 'ثبت تبدیل',
            cancelButtonText: 'انصراف',
            showLoaderOnConfirm: true,
            allowOutsideClick: () => !Swal.isLoading(),

            didOpen: () => {

                const $source = $("#quickConversionSource");
                const $amount = $("#quickConversionAmount");

                const calculate = () => {

                    const item = conversionOptions[$source.val()];

                    const amount = Number($amount.removeSeparator());

                    if (!Number.isSafeInteger(amount) ||
                        amount < 0 ||
                        amount > item.maxSourceAmount) {

                        $("#quickConversionTargetAmount").val('');
                        $("#quickConversionActualAmount").text('0');
                        $("#quickConversionUnconverted").text('0');
                        $("#quickConversionRemaining").text(numberFormat(item.available));
                        $("#quickConversionShortage").text(numberFormat(shortage));

                        $("#quickConversionWarning")
                            .text('مقدار وارد شده معتبر نیست.')
                            .removeClass('d-none');

                        Swal.disableConfirmButton();

                        return;
                    }

                    const conversions = Math.floor(amount / item.sourceStep);

                    const sourceAmount = conversions * item.sourceStep;
                    const targetAmount = conversions * item.targetStep;

                    const unconvertedAmount = amount - sourceAmount;
                    const remainingAmount = item.available - sourceAmount;
                    const remainingShortage = Math.max(0, shortage - targetAmount);

                    $("#quickConversionTargetAmount").val(numberFormat(targetAmount));

                    $("#quickConversionRatio")
                        .text(`${item.sourceRatio}:${item.targetRatio}`);

                    $("#quickConversionActualAmount").text(numberFormat(sourceAmount));
                    $("#quickConversionRemaining").text(numberFormat(remainingAmount));
                    $("#quickConversionUnconverted").text(numberFormat(unconvertedAmount));
                    $("#quickConversionShortage").text(numberFormat(remainingShortage));

                    $("#quickConversionWarning").addClass('d-none');

                    if (targetAmount < 1) {

                        $("#quickConversionWarning")
                            .text('مقدار وارد شده برای تولید بسته‌بندی کامل کافی نیست.')
                            .removeClass('d-none');

                        Swal.disableConfirmButton();

                        return;
                    }

                    if (unconvertedAmount > 0) {

                        $("#quickConversionWarning")
                            .text(`${numberFormat(unconvertedAmount)} ${item.label} تبدیل نشده و در انبار باقی می‌ماند.`)
                            .removeClass('d-none');

                    }

                    Swal.enableConfirmButton();

                };

                $source.on('change', function () {

                    const item = conversionOptions[$(this).val()];

                    const requiredConversions = Math.ceil(
                        shortage / item.targetStep
                    );

                    const suggestedAmount = Math.min(
                        requiredConversions,
                        item.maxConversions
                    ) * item.sourceStep;

                    $amount.setInputMinMax(
                        0,
                        item.maxSourceAmount,
                        true
                    );

                    $("#quickConversionHelp").text(
                        `حداکثر مقدار قابل تبدیل: ${numberFormat(item.maxSourceAmount)} ${item.label}`
                    );

                    $amount.val(suggestedAmount).trigger('input');

                });

                $amount.on('input', calculate);

                $source.trigger('change');

            },

            preConfirm: () => {

                const item = conversionOptions[$("#quickConversionSource").val()];

                const amount = Number(
                    $("#quickConversionAmount").removeSeparator()
                );

                if (!Number.isSafeInteger(amount) ||
                    amount <= 0 ||
                    amount > item.maxSourceAmount) {

                    Swal.showValidationMessage('مقدار تبدیل معتبر نیست.');

                    return false;
                }

                const sourceAmount =
                    Math.floor(amount / item.sourceStep) * item.sourceStep;

                if (sourceAmount < 1) {

                    Swal.showValidationMessage(
                        'مقدار وارد شده قابل تبدیل نیست.'
                    );

                    return false;
                }

                return $.ajax({
                    url: "/ProformaInvoice/quickPackagingConversionForm",
                    method: "POST",
                    dataType: "json",
                    data: {
                        csrfToken: csrfToken(),
                        invoice_id: invoiceId,
                        invoice_product_id: id,
                        warehouse_id: warehouseId,
                        source_product_child_id: item.productChildId || 0,
                        source_amount: sourceAmount
                    }
                }).then(result => {

                    if (result.status !== 'success') {

                        Swal.showValidationMessage(
                            result.message || 'خطا در تبدیل بسته‌بندی'
                        );

                        return false;
                    }

                    return result;

                }, xhr => {

                    Swal.showValidationMessage(
                        xhr.responseJSON?.message || 'خطا در ثبت تبدیل بسته‌بندی'
                    );

                    return false;

                });

            }

        }).then(result => {

            if (result.isConfirmed && result.value) {

                customAlert('success', 'تبدیل بسته‌بندی با موفقیت انجام شد');

                inventoryInquiry();

            }

        });

    });

    // Allocation checkbox

    $(".allocationSelectInvoiceProduct").on('change', function () {

        const id = $(this).data('id');
        const $input = $(`#allocationEnteredAmountInput_${id}`);

        $input
            .prop('disabled', !$(this).prop('checked'))
            .val('')
            .removeClass('is-invalid');

        updateAllocation();

    });

    // Allocation amount

    $(".allocationEnteredAmountInput").on('input', function () {
        updateAllocation($(this));
    });

    // Submit product part

    $form.on('submit', function (event) {

        if (!$warehouse.val()) {

            event.preventDefault();

            customAlert('warning', 'ابتدا انبار را مشخص کنید');

            return;
        }

        if ($(".allocationSelectInvoiceProduct:checked").length === 0) {

            event.preventDefault();

            customAlert('warning', 'حداقل یک ردیف برای تخصیص انتخاب کنید');

            return;
        }

        if (!updateAllocation()) {

            event.preventDefault();

            customAlert(
                'warning',
                'مقدار تخصیص از سقف مجاز یا موجودی انبار بیشتر است و یا معتبر نیست'
            );

        }

    });

    // Delete product part

    $(".deleteAllocationPart").on('click', function () {

        const id = $(this).data('id');

        Swal.fire({
            title: 'حذف پارت',
            icon: "warning",
            text: "از حذف پارت اطمینان دارید؟",
            showDenyButton: true,
            confirmButtonText: 'تایید',
            denyButtonText: 'انصراف',
            preConfirm: () => {

                return $.ajax({
                    url: `/ProductPart/removeProductPartForm/${id}`,
                    method: 'POST',
                    data: {
                        csrfToken: csrfToken()
                    },
                    success: result => {
                        handeOfAjaxJsonResponse(result);
                    }
                });

            }
        });

    });

    // Initialization

    resetAllocation();

});