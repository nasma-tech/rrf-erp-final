$(function () {

    const $form = $("#packagingConversionForm");

    const $warehouse = $("#warehouse_id");
    const $product = $("#product_id");

    const $sourcePackaging = $("#source_product_child_id");
    const $targetPackaging = $("#target_product_child_id");

    const $sourceAmount = $("#source_amount");
    const $targetAmount = $("#target_amount");

    const $submit = $("#submitConversion");
    const submitText = $submit.html();

    const $inventoryInformation = $("#inventoryInformation");
    const $inventoryLoading = $("#inventoryLoading");

    const $conversionInformation = $("#conversionInformation");
    const $conversionError = $("#conversionError");

    const numberFormat = new Intl.NumberFormat('fa-IR', {
        maximumFractionDigits: 12
    });

    let productsById = {};
    let packagingById = {};

    let availableAmount = 0;

    let productsLoaded = false;
    let productsLoading = false;
    let inventoryLoaded = false;
    let submitting = false;

    let inventoryRequest = null;
    let inventoryRequestId = 0;

    // ********************************
    // Reset methods
    // ********************************

    const resetConversion = () => {

        $targetAmount.val('');

        $("#convertRatio, #baseAmount, #remainingAmount").text('0');

        $conversionInformation.addClass('d-none');

        $conversionError
            .text('')
            .addClass('d-none');

        $submit.prop('disabled', true);

    };

    const resetInventory = () => {

        inventoryRequestId++;

        if (inventoryRequest) {
            inventoryRequest.abort();
            inventoryRequest = null;
        }

        availableAmount = 0;
        inventoryLoaded = false;

        $sourceAmount
            .val('')
            .removeAttr('max')
            .off('input.setInputMinMax')
            .prop('disabled', true);

        $targetPackaging.prop('disabled', true);

        $("#sourceAmountHelp").text('');

        $("#physicalInventory, #reservedInventory, #availableInventory")
            .text('0');

        $inventoryInformation.addClass('d-none');
        $inventoryLoading.addClass('d-none');

        resetConversion();

    };

    const resetPackaging = () => {

        packagingById = {};

        $sourcePackaging
            .empty()
            .append(new Option('انتخاب بسته‌بندی مبدأ', ''))
            .prop('disabled', true)
            .trigger('change.select2');

        $targetPackaging
            .empty()
            .append(new Option('انتخاب بسته‌بندی مقصد', ''))
            .prop('disabled', true)
            .trigger('change.select2');

        $("#sourceUnitName").text('واحد مبدأ');
        $("#targetUnitName").text('واحد مقصد');

        resetInventory();

    };

    // ********************************
    // Load products
    // ********************************

    const loadProducts = () => {

        if (productsLoaded) {

            $product.prop('disabled', !$warehouse.val());

            return;

        }

        if (productsLoading) {
            return;
        }

        productsLoading = true;

        $product.prop('disabled', true);

        $.ajax({

            url: "/Products/getProductData",
            method: "GET",
            dataType: "json",

            success: function (result) {

                if (!Array.isArray(result)) {

                    errorMessage('ساختار اطلاعات محصولات معتبر نیست.');

                    return;

                }

                $product
                    .empty()
                    .append(new Option('انتخاب محصول', ''));

                $.each(result, function (_, item) {

                    productsById[String(item.id)] = item;

                    $product.append(
                        new Option(
                            item.serial_number + " - " + item.title,
                            item.id
                        )
                    );

                });

                productsLoaded = true;

                $product
                    .prop('disabled', !$warehouse.val())
                    .trigger('change.select2');

            },

            error: function () {

                errorMessage('خطا در دریافت اطلاعات محصولات.');

            },

            complete: function () {

                productsLoading = false;

            }

        });

    };

    // ********************************
    // Load product packaging
    // ********************************

    const loadPackaging = productId => {

        resetPackaging();

        const product = productsById[productId];

        if (!product) {
            return;
        }

        // Base product

        packagingById['0'] = {

            label: `واحد اصلی (${product.unit_title ?? 'واحد'})`,

            unitName: product.unit_title ?? 'واحد اصلی',

            convertRatio: '1'

        };

        // Product children

        $.each(product.children ?? [], function (_, child) {

            packagingById[String(child.id)] = {

                label: child.label,

                unitName: child.label,

                convertRatio: String(child.convert_ratio)

            };

        });

        $.each(packagingById, function (id, item) {

            $sourcePackaging.append(
                new Option(item.label, id)
            );

        });

        $sourcePackaging
            .prop('disabled', false)
            .trigger('change.select2');

    };

    const loadTargetPackaging = sourceId => {

        $targetPackaging
            .empty()
            .append(new Option('انتخاب بسته‌بندی مقصد', ''));

        $.each(packagingById, function (id, item) {

            if (String(id) !== String(sourceId)) {

                $targetPackaging.append(
                    new Option(item.label, id)
                );

            }

        });

        $targetPackaging
            .val('')
            .prop('disabled', true)
            .trigger('change.select2');

        $("#targetUnitName").text('واحد مقصد');

    };

    // ********************************
    // Inventory inquiry
    // ********************************

    const inventoryInquiry = () => {

        resetInventory();

        const warehouseId = $warehouse.val();
        const productId = $product.val();
        const sourceId = $sourcePackaging.val();

        if (
            !warehouseId ||
            !productId ||
            sourceId === '' ||
            sourceId === null
        ) {
            return;
        }

        const requestId = inventoryRequestId;

        $inventoryLoading.removeClass('d-none');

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

                if (requestId !== inventoryRequestId) {
                    return;
                }

                if (result.status !== 'success') {

                    errorMessage(
                        result.message || 'استعلام موجودی ناموفق بود.'
                    );

                    return;

                }

                const data = result.data;

                availableAmount = Math.max(
                    0,
                    Number(data.available_inventory)
                );

                if (!Number.isFinite(availableAmount)) {

                    errorMessage('مقدار موجودی معتبر نیست.');

                    return;

                }

                inventoryLoaded = true;

                // Update source ratio from inventory inquiry

                packagingById[sourceId].convertRatio =
                    String(data.convert_ratio);

                // Show inventory information

                $("#physicalInventory").text(
                    numberFormat.format(data.physical_inventory)
                );

                $("#reservedInventory").text(
                    numberFormat.format(data.total_reserved)
                );

                $("#availableInventory").text(
                    numberFormat.format(availableAmount)
                );

                $inventoryInformation.removeClass('d-none');

                const maximum = Math.min(
                    Math.floor(availableAmount),
                    99999999999999
                );

                if (maximum < 1) {

                    customAlert(
                        'warning',
                        'موجودی قابل تبدیل این بسته‌بندی کافی نیست.'
                    );

                    return;

                }

                // Global input methods

                $sourceAmount
                    .prop('disabled', false)
                    .attr('step', 1);

                $sourceAmount.setInputMinMax(
                    1,
                    maximum,
                    true
                );

                // Bind calculation after input normalization

                $sourceAmount
                    .off('input.packagingConversion change.packagingConversion')
                    .on(
                        'input.packagingConversion change.packagingConversion',
                        calculateConversion
                    );

                $("#sourceAmountHelp").text(
                    `حداکثر مقدار قابل تبدیل: ${numberFormat.format(maximum)}`
                );

                $targetPackaging.prop('disabled', false);

            },

            error: function (xhr, status) {

                if (
                    status === 'abort' ||
                    requestId !== inventoryRequestId
                ) {
                    return;
                }

                errorMessage(
                    xhr.responseJSON?.message ||
                    'خطا در استعلام موجودی انبار.'
                );

            },

            complete: function () {

                if (requestId !== inventoryRequestId) {
                    return;
                }

                $inventoryLoading.addClass('d-none');

                inventoryRequest = null;

            }

        });

    };

    // ********************************
    // Exact decimal calculation
    // ********************************

    const decimalToInteger = value => {

        const text = String(value);

        if (!/^\d{1,12}(?:\.\d{1,8})?$/.test(text)) {

            throw new Error(
                'نرخ تبدیل بسته‌بندی معتبر نیست.'
            );

        }

        const [integer, decimal = ''] = text.split('.');

        const scaled =
            BigInt(integer) * 100000000n +
            BigInt(decimal.padEnd(8, '0'));

        if (scaled <= 0n) {

            throw new Error(
                'نرخ تبدیل بسته‌بندی باید بزرگ‌تر از صفر باشد.'
            );

        }

        return scaled;

    };

    // ********************************
    // Calculate conversion
    // ********************************

    const calculateConversion = () => {

        resetConversion();

        const sourceId = $sourcePackaging.val();
        const targetId = $targetPackaging.val();

        const rawAmount = $sourceAmount.removeSeparator();

        if (
            !inventoryLoaded ||
            sourceId === '' ||
            targetId === '' ||
            sourceId === null ||
            targetId === null ||
            rawAmount === ''
        ) {
            return false;
        }

        try {

            if (sourceId === targetId) {

                throw new Error(
                    'بسته‌بندی مبدأ و مقصد نمی‌توانند یکسان باشند.'
                );

            }

            const amount = Number(rawAmount);

            if (
                !/^\d+$/.test(rawAmount) ||
                !Number.isSafeInteger(amount) ||
                amount <= 0
            ) {

                throw new Error(
                    'مقدار تبدیل باید عدد صحیح مثبت باشد.'
                );

            }

            if (amount > availableAmount) {

                throw new Error(
                    'مقدار تبدیل بیشتر از موجودی قابل تبدیل انبار است.'
                );

            }

            const source = packagingById[sourceId];
            const target = packagingById[targetId];

            if (!source || !target) {
                return false;
            }

            const sourceRatio = decimalToInteger(
                source.convertRatio
            );

            const targetRatio = decimalToInteger(
                target.convertRatio
            );

            // Convert source packaging to base unit

            const baseAmount = BigInt(amount) * sourceRatio;

            // Check complete conversion

            if (baseAmount % targetRatio !== 0n) {

                throw new Error(
                    'مقدار انتخاب‌شده به صورت کامل قابل تبدیل به بسته‌بندی مقصد نیست.'
                );

            }

            // Calculate target amount

            const targetAmount = baseAmount / targetRatio;

            const maxAmount = 99999999999999n;

            if (
                BigInt(amount) > maxAmount ||
                targetAmount <= 0n ||
                targetAmount > maxAmount
            ) {

                throw new Error(
                    'مقدار نهایی تبدیل خارج از محدوده مجاز است.'
                );

            }

            // Validate final conversion ratio

            const scaledRatio =
                sourceRatio * 1000000000000n / targetRatio;

            if (
                scaledRatio <= 0n ||
                scaledRatio >= 10n ** 30n
            ) {

                throw new Error(
                    'ضریب نهایی تبدیل خارج از محدوده مجاز است.'
                );

            }

            const ratio =
                Number(scaledRatio) / 1000000000000;

            const baseUnit = productsById[
                String($product.val())
                ]?.unit_title ?? '';

            // Show results

            $targetAmount.val(
                numberFormat.format(targetAmount)
            );

            $("#convertRatio").text(
                numberFormat.format(ratio)
            );

            $("#baseAmount").text(
                `${numberFormat.format(Number(baseAmount) / 100000000)} ${baseUnit}`
            );

            $("#remainingAmount").text(
                numberFormat.format(availableAmount - amount)
            );

            $conversionInformation.removeClass('d-none');

            $submit.prop('disabled', submitting);

            return {

                sourceAmount: amount,

                targetAmount: Number(targetAmount),

                sourceLabel: source.label,

                targetLabel: target.label

            };

        } catch (error) {

            $conversionError
                .text(error.message)
                .removeClass('d-none');

            return false;

        }

    };

    // ********************************
    // Events
    // ********************************

    $warehouse.on('change', function () {

        if (!$(this).val()) {

            $product
                .val('')
                .prop('disabled', true)
                .trigger('change.select2');

            resetPackaging();

            return;

        }

        if (!productsLoaded) {

            loadProducts();

            return;

        }

        $product.prop('disabled', false);

        inventoryInquiry();

    });

    $product.on('change', function () {

        loadPackaging($(this).val());

    });

    $sourcePackaging.on('change', function () {

        const sourceId = $(this).val();

        const source = packagingById[sourceId];

        $("#sourceUnitName").text(
            source?.unitName ?? 'واحد مبدأ'
        );

        loadTargetPackaging(sourceId);

        inventoryInquiry();

    });

    $targetPackaging.on('change', function () {

        const target = packagingById[$(this).val()];

        $("#targetUnitName").text(
            target?.unitName ?? 'واحد مقصد'
        );

        calculateConversion();

    });

    // ********************************
    // Submit conversion
    // ********************************

    $form.on('submit', async function (event) {

        event.preventDefault();

        if (submitting) {
            return;
        }

        // Global form validator

        if (!$form.formValidate()) {
            return;
        }

        const conversion = calculateConversion();

        if (!conversion) {
            return;
        }

        const formData = $form.serializeArray();

        if (!formData.some(item => item.name === 'csrfToken')) {

            formData.push({

                name: 'csrfToken',

                value: csrfToken()

            });

        }

        const $enabledFields = $form
            .find('input:enabled, select:enabled, textarea:enabled')
            .not('[type="hidden"]');

        submitting = true;

        $submit.prop('disabled', true);

        $enabledFields.prop('disabled', true);

        let registered = false;
        let refreshInventory = false;

        try {

            const confirmation = await Swal.fire({

                title: 'تأیید تبدیل بسته‌بندی',

                text:
                    `${numberFormat.format(conversion.sourceAmount)} ${conversion.sourceLabel}` +
                    ` به ${numberFormat.format(conversion.targetAmount)} ${conversion.targetLabel}` +
                    ` تبدیل خواهد شد.`,

                icon: 'warning',

                showCancelButton: true,

                confirmButtonText: 'تأیید و ثبت',

                cancelButtonText: 'انصراف',

                allowOutsideClick: false,

                reverseButtons: true

            });

            if (!confirmation.isConfirmed) {
                return;
            }

            // Global button loading

            buttonLoading(
                $submit,
                'در حال ثبت تبدیل...'
            );

            const result = await $.ajax({

                url: $form.attr('action'),

                method: "POST",

                dataType: "json",

                data: $.param(formData)

            });

            if (result.status !== 'success') {

                throw new Error(
                    result.message || 'ثبت تبدیل ناموفق بود.'
                );

            }

            registered = true;

            // Global success message

            successMessage(
                result.redirect || '/PackagingConversion/main'
            );

        } catch (error) {

            refreshInventory = true;

            errorMessage(
                error.responseJSON?.message ||
                error.message ||
                'خطایی در ثبت تبدیل بسته‌بندی رخ داده است.'
            );

        } finally {

            if (!registered) {

                submitting = false;

                $enabledFields.prop('disabled', false);

                buttonLoadingOff(
                    $submit,
                    submitText
                );

                if (refreshInventory) {

                    inventoryInquiry();

                } else {

                    calculateConversion();

                }

            }

        }

    });

    // ********************************
    // Initialization
    // ********************************

    if ($warehouse.val()) {

        loadProducts();

    }

});