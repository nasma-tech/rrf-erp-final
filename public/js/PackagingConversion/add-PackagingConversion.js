$(function () {

    const $form = $("#packagingConversionForm");
    const $warehouse = $("#warehouse_id");
    const $product = $("#product_id");
    const $sourcePackaging = $("#source_product_child_id");
    const $targetPackaging = $("#target_product_child_id");
    const $sourceAmount = $("#source_amount");
    const $targetAmount = $("#target_amount");
    const $submit = $("#submitConversion");

    let products = {};
    let packaging = {};
    let availableAmount = 0;
    let inventoryRequest = null;

    $("#description").joditEditor()

    // Reset conversion

    const resetConversion = () => {
        $targetAmount.val('');
        $("#actual_source_amount").val('');
        $("#convertRatio, #baseAmount, #remainingAmount, #actualSourceAmount, #unconvertedAmount").text('0');
        $("#conversionInformation, #conversionError, #conversionWarning").addClass('d-none');
        $submit.prop('disabled', true);
    };

    // Reset inventory

    const resetInventory = () => {

        if (inventoryRequest) {
            inventoryRequest.abort();
            inventoryRequest = null;
        }

        availableAmount = 0;

        $sourceAmount.val('').prop('disabled', true);
        $sourceAmount.setInputMinMax(null, null);
        $targetPackaging.prop('disabled', true);

        $("#physicalInventory, #reservedInventory, #availableInventory").text('0');
        $("#inventoryInformation, #inventoryLoading").addClass('d-none');
        $("#sourceAmountHelp").text('');

        resetConversion();
    };

    // Get products

    $.ajax({
        url: "/Products/getProductData",
        method: "GET",
        dataType: "json",
        success: function (result) {

            $product.empty().append(new Option('انتخاب محصول', ''));

            $.each(result, function (_, item) {

                products[item.id] = item;

                $product.append(
                    new Option(item.serial_number + " - " + item.title, item.id)
                );
            });

            $product.prop('disabled', !$warehouse.val());
            $product.trigger('change.select2');
        },
        error: function () {
            errorMessage('خطا در دریافت محصولات');
        }
    });

    // Warehouse change

    $warehouse.on('change', function () {

        resetInventory();

        $product.prop('disabled', !$(this).val());

        if (!$(this).val()) {
            $product.val('').trigger('change');
            return;
        }

        inventoryInquiry();
    });

    // Product change

    $product.on('change', function () {

        resetInventory();

        packaging = {};

        $sourcePackaging.empty()
            .append(new Option('انتخاب بسته‌بندی مبدأ', ''))
            .prop('disabled', true);

        $targetPackaging.empty()
            .append(new Option('انتخاب بسته‌بندی مقصد', ''))
            .prop('disabled', true);

        $("#sourceUnitName").text('واحد مبدأ');
        $("#targetUnitName").text('واحد مقصد');

        const product = products[$(this).val()];

        if (!product) {
            $sourcePackaging.trigger('change.select2');
            $targetPackaging.trigger('change.select2');
            return;
        }

        // Main unit

        packaging[0] = {
            label: product.unit_title,
            convert_ratio: 1
        };

        // Product children

        $.each(product.children, function (_, child) {
            packaging[child.id] = child;
        });

        $.each(packaging, function (id, item) {
            $sourcePackaging.append(new Option(item.label, id));
        });

        $sourcePackaging.prop('disabled', false).trigger('change.select2');
        $targetPackaging.trigger('change.select2');
    });

    // Source packaging change

    $sourcePackaging.on('change', function () {

        const sourceId = $(this).val();

        $targetPackaging.empty()
            .append(new Option('انتخاب بسته‌بندی مقصد', ''));

        $("#sourceUnitName").text(packaging[sourceId]?.label ?? 'واحد مبدأ');
        $("#targetUnitName").text('واحد مقصد');

        $.each(packaging, function (id, item) {

            if (String(id) !== String(sourceId)) {
                $targetPackaging.append(new Option(item.label, id));
            }

        });

        $targetPackaging.trigger('change.select2');

        inventoryInquiry();
    });

    // Inventory inquiry

    const inventoryInquiry = () => {

        resetInventory();

        const warehouseId = $warehouse.val();
        const productId = $product.val();
        const sourceId = $sourcePackaging.val();

        if (!warehouseId || !productId || !packaging[sourceId]) {
            return;
        }

        $("#inventoryLoading").removeClass('d-none');

        inventoryRequest = $.ajax({
            url: "/PackagingConversion/inventoryInquiryForm",
            method: "POST",
            dataType: "json",
            data: {
                csrfToken: csrfToken(),
                warehouse_id: warehouseId,
                product_id: productId,
                product_child_id: sourceId
            },
            success: function (result) {

                if (result.status !== 'success') {
                    errorMessage(result.message);
                    return;
                }

                const data = result.data;

                availableAmount = Math.max(0, Number(data.available_inventory));

                packaging[sourceId].convert_ratio = data.convert_ratio;

                $("#physicalInventory").text(Number(data.physical_inventory).toLocaleString());
                $("#reservedInventory").text(Number(data.total_reserved).toLocaleString());
                $("#availableInventory").text(availableAmount.toLocaleString());

                $("#inventoryInformation").removeClass('d-none');

                if (availableAmount < 1) {
                    customAlert('warning', 'موجودی قابل تبدیل کافی نیست');
                    return;
                }

                $sourceAmount.prop('disabled', false);
                $sourceAmount.setInputMinMax(1, Math.floor(availableAmount), true);

                $sourceAmount.off('input.conversion')
                    .on('input.conversion', calculateConversion);

                $("#sourceAmountHelp").text(
                    `حداکثر موجودی آزاد: ${availableAmount.toLocaleString()}`
                );

                $targetPackaging.prop('disabled', false);
            },
            error: function (xhr, status) {

                if (status !== 'abort') {
                    errorMessage(xhr.responseJSON?.message || 'خطا در استعلام موجودی');
                }
            },
            complete: function () {
                $("#inventoryLoading").addClass('d-none');
                inventoryRequest = null;
            }
        });
    };

    // Calculate conversion

    const calculateConversion = () => {

        resetConversion();

        const source = packaging[$sourcePackaging.val()];
        const target = packaging[$targetPackaging.val()];
        const amount = Number($sourceAmount.removeSeparator());

        if (!source || !target || amount <= 0) {
            return false;
        }

        if (!Number.isSafeInteger(amount) || amount > availableAmount) {
            return false;
        }

        const sourceRatio = Number(source.convert_ratio);
        const targetRatio = Number(target.convert_ratio);

        if (!Number.isFinite(sourceRatio) || !Number.isFinite(targetRatio) ||
            sourceRatio <= 0 || targetRatio <= 0) {
            return false;
        }

        // Find complete conversion

        let actualSourceAmount = amount;
        let targetAmount = 0;

        while (actualSourceAmount > 0) {

            const convertedAmount = actualSourceAmount * sourceRatio / targetRatio;

            if (convertedAmount < 1) {
                break;
            }

            if (Math.abs(convertedAmount - Math.round(convertedAmount)) < 0.000000001) {
                targetAmount = Math.round(convertedAmount);
                break;
            }

            actualSourceAmount--;
        }

        if (targetAmount < 1) {

            $("#conversionError")
                .text('مقدار وارد شده برای تبدیل به یک بسته‌بندی کامل مقصد کافی نیست.')
                .removeClass('d-none');

            return false;
        }

        const baseAmount = actualSourceAmount * sourceRatio;
        const unconvertedAmount = amount - actualSourceAmount;
        const remainingAmount = availableAmount - actualSourceAmount;

        // Set actual amount for submit

        $("#actual_source_amount").val(actualSourceAmount);

        // Show conversion result

        $targetAmount.val(targetAmount.toLocaleString());

        $("#convertRatio").text(`${sourceRatio}:${targetRatio}`);
        $("#baseAmount").text(baseAmount.toLocaleString());
        $("#actualSourceAmount").text(`${actualSourceAmount.toLocaleString()} ${source.label}`);
        $("#unconvertedAmount").text(`${unconvertedAmount.toLocaleString()} ${source.label}`);
        $("#remainingAmount").text(`${remainingAmount.toLocaleString()} ${source.label}`);

        if (unconvertedAmount > 0) {

            $("#conversionWarning")
                .text(`از مقدار درخواستی، ${actualSourceAmount.toLocaleString()} ${source.label} تبدیل شده و ${unconvertedAmount.toLocaleString()} ${source.label} در انبار باقی می‌ماند.`)
                .removeClass('d-none');
        }

        $("#conversionInformation").removeClass('d-none');

        $submit.prop('disabled', false);

        return true;
    };

    // Target packaging change

    $targetPackaging.on('change', function () {

        const target = packaging[$(this).val()];

        $("#targetUnitName").text(target?.label ?? 'واحد مقصد');

        calculateConversion();
    });

    // Submit form

    $form.on('submit', function (event) {

        if (!calculateConversion()) {
            event.preventDefault();
        }

    });

    // Initialization

    $warehouse.trigger('change');

});