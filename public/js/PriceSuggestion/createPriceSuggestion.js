$(function () {
    $("#priceSuggestionConditions").joditEditor()
    $("#description").joditEditor()
    $("#country_id").change(function () {
        let countryId = $(this).val();

        $("#city_id").empty().attr('disabled', true);

        $(this).getOptionsValue({
            urlAddress: '/states/getStatesFilterByCountry',
            dataSend: {
                countryId
            },
            callback: result => {
                $("#state_id").html(`<option selected disabled>یک استان انتخاب کنید</option>`);

                $.each(result, function (key, item) {
                    $("#state_id").append(`<option value="${item.id}">${item.title}</option>`);
                });
            }
        });
    });

    $("#state_id").change(function () {
        let value = $(this).val();

        $(this).getOptionsValue({
            urlAddress: '/cities/getFilterCities',
            dataSend: {
                value
            },
            callback: result => {
                $("#city_id")
                    .attr('disabled', false)
                    .html(`<option selected disabled>یک شهر انتخاب کنید</option>`);

                $.each(result, function (key, item) {
                    $("#city_id").append(`<option value="${item.id}">${item.title}</option>`);
                });
            }
        });
    });

    /*
    |--------------------------------------------------------------------------
    | Products cache
    |--------------------------------------------------------------------------
    */

    let productsById = {};
    let productsLoaded = false;
    let productsLoading = false;
    let productsLoadingBrandId = null;
    let productsLoadCallbacks = [];

    const resetProductsCache = () => {
        productsById = {};
        productsLoaded = false;
        productsLoading = false;
        productsLoadingBrandId = null;
        productsLoadCallbacks = [];
    };

    const ensureProductsLoaded = (callback = null) => {
        let brandId = $("#brand_id").val() ?? 0;
        let teamId = $("#sale_team_id").val() ?? 0;

        if (!brandId) {
            if (callback) {
                callback([]);
            }

            return;
        }

        if (productsLoaded && String(productsLoadingBrandId) === String(brandId)) {
            if (callback) {
                callback(Object.values(productsById));
            }

            return;
        }

        if (productsLoading && String(productsLoadingBrandId) === String(brandId)) {
            if (callback) {
                productsLoadCallbacks.push(callback);
            }

            return;
        }

        resetProductsCache();

        productsLoading = true;
        productsLoadingBrandId = brandId;

        if (callback) {
            productsLoadCallbacks.push(callback);
        }

        $("#Products").getOptionsValue({
            urlAddress: "/Products/getProductDataFilterByBrand",
            dataSend: {
                brandId,
                teamId
            },
            callback: result => {
                productsById = {};

                $.each(result || [], function (key, item) {
                    productsById[String(item.id)] = item;
                });

                productsLoaded = true;
                productsLoading = false;

                let callbacks = [...productsLoadCallbacks];

                productsLoadCallbacks = [];

                $.each(callbacks, function (key, callback) {
                    callback(result || []);
                });
            }
        });
    };

    const getProductById = productId => {
        return productsById[String(productId)] || null;
    };

    const getSelectedProduct = $row => {
        let productId = $row.find('.product_id').val();

        return getProductById(productId);
    };

    const normalizePrice = value => {
        if (value === null || value === undefined || value === '') {
            return 0;
        }

        return Number(String(value).replaceAll(',', '')) || 0;
    };

    const formatPrice = value => {
        return Number(value || 0).toLocaleString();
    };

    const selectedChargesDeductions = $(".chargesDeductionCheckBox:checked")
        .map(function () {
            return String($(this).val());
        }).get();

    /*
    |--------------------------------------------------------------------------
    | Product packaging
    |--------------------------------------------------------------------------
    */

    const fillProductChildren = ($row, product, selectedChildId = null) => {
        let $childSelect = $row.find('.product_child_id');

        $childSelect.empty();

        $childSelect.append(`
            <option value="">
                واحد اصلی - ${product.unitName || ''}
            </option>
        `);

        $.each(product.children || [], function (key, child) {
            $childSelect.append(`
                <option
                    value="${child.id}"
                    data-price="${child.unitPrice}"
                    data-unit="${child.unitName || ''}">
                    ${child.label} - ${child.unitName || ''}
                </option>
            `);
        });

        $childSelect.prop('disabled', false);

        $childSelect.val(
            selectedChildId !== null && selectedChildId !== undefined && selectedChildId !== ''
                ? String(selectedChildId)
                : ''
        );

        $row.find('.product_unit_id').val(product.unitId || '');
    };

    const getSelectedPackagingPrice = ($row, product) => {
        let childId = $row.find('.product_child_id').val();

        if (!childId) {
            return normalizePrice(product.unitPrice);
        }

        let $selectedChild = $row.find('.product_child_id option:selected');

        return normalizePrice($selectedChild.data('price'));
    };

    const resetRowDiscount = $row => {
        $row.find('.discountType').val('');
        $row.find('.discountUnitAmount').val('');
        $row.find('.discountAmount').val('');

        $row.find('.removeDiscountButton').hide();
        $row.find('.discountButton').show();
    };

    const updateRowPrice = ($row, price) => {
        let formattedPrice = formatPrice(price);

        $row.find('.product_unit_price')
            .prop('readonly', false)
            .val(formattedPrice)
            .priceInput();

        $row.find('.unitPriceAfterDiscount')
            .val(formattedPrice);

        $row.find('.discountAmount').val('');
        $row.find('.discountUnitAmount').val('');
        $row.find('.discountType').val('');

        let amount = normalizePrice($row.find('.product_amount').val());

        $row.find('.productSumRow').val(
            formatPrice(amount * price)
        );

        $row.find('.productSumRowWithOutDiscount').val(
            formatPrice(amount * price)
        );

        sumAllRow();
    };

    const calculateProductRow = ($row, calculateSummary = true) => {
        const productAmount = normalizePrice(
            $row.find('.product_amount').val()
        );

        const productUnitPrice = normalizePrice(
            $row.find('.product_unit_price').val()
        );

        const discountType = $row.find('.discountType').val();

        const discountAmount = normalizePrice(
            $row.find('.discountUnitAmount').val()
        );

        let discountPerUnit = 0;

        if (discountType === 'percentage') {

            discountPerUnit = productUnitPrice * discountAmount / 100;

        } else if (discountType === 'cash') {

            discountPerUnit = discountAmount;

        }

        discountPerUnit = Math.max(
            0,
            Math.min(productUnitPrice, discountPerUnit)
        );

        const unitPriceAfterDiscount = productUnitPrice - discountPerUnit;

        const totalDiscount = discountPerUnit * productAmount;

        const totalPrice = productUnitPrice * productAmount;

        const totalPriceAfterDiscount = unitPriceAfterDiscount * productAmount;

        $row.find('.unitPriceAfterDiscount').val(
            formatPrice(unitPriceAfterDiscount)
        );

        $row.find('.discountAmount').val(
            ['percentage', 'cash'].includes(discountType)
                ? formatPrice(totalDiscount)
                : ''
        );

        $row.find('.productSumRow').val(
            formatPrice(totalPriceAfterDiscount)
        );

        $row.find('.productSumRowWithOutDiscount').val(
            formatPrice(totalPrice)
        );

        if (calculateSummary) {
            sumAllRow();
        }

    };

    /*
    |--------------------------------------------------------------------------
    | Existing rows initialization
    |--------------------------------------------------------------------------
    */

    const initializeExistingRows = () => {
        ensureProductsLoaded(() => {
            $("#mainProduct tr").each(function () {
                const $row = $(this);
                const product = getSelectedProduct($row);
                const $productSelect = $row.find('.product_id');
                const $childSelect = $row.find('.product_child_id');
                if (product) {
                    const selectedChildId =
                        $productSelect.attr('data-selected-child') ||
                        $childSelect.val() ||
                        '';

                    fillProductChildren(
                        $row,
                        product,
                        selectedChildId
                    );

                    $row.find('.product_unit_id').val(
                        product.unitId || ''
                    );
                    if ($productSelect.hasClass('select2-hidden-accessible')) {
                        $productSelect.trigger('change.select2');
                    }
                    if ($childSelect.hasClass('select2-hidden-accessible')) {
                        $childSelect.trigger('change.select2');
                    }
                }
                // Calculate row without changing saved price or discount
            });

            // Calculate summary after initializing all rows
            sumAllRow();

        });

    };

    /*
    |--------------------------------------------------------------------------
    | Row numbering
    |--------------------------------------------------------------------------
    */

    const countProductRow = () => {
        let count = 1;

        $("#mainProduct tr").each(function () {
            $(this).find('td').eq(0).text(count);
            count++;
        });
    };

    /*
    |--------------------------------------------------------------------------
    | Calculate all rows
    |--------------------------------------------------------------------------
    */


    const isTrue = value => {
        return ['1', 'true', 'yes', 'on'].includes(
            String(value).toLowerCase()
        );
    };

    const sumAllRow = () => {
        let result = {
            sumRow: 0,
            sumDiscount: 0,
            netSumAllProduct: 0,
            finalSum: 0
        };

        // جمع محصولات و تخفیف‌ها
        $("#mainProduct tr").each(function () {
            const $row = $(this);

            const amount = normalizePrice(
                $row.find('.product_amount').val()
            );

            const unitPrice = normalizePrice(
                $row.find('.product_unit_price').val()
            );

            const discount = normalizePrice(
                $row.find('.discountAmount').val()
            );

            result.sumRow += amount * unitPrice;
            result.sumDiscount += discount;
        });

        result.netSumAllProduct =
            result.sumRow - result.sumDiscount;

        let finalSum = result.netSumAllProduct;

        // اعمال تک‌تک محاسبات انتخاب‌شده
        $("#ChargesDeductionsList .chargesDeductionCheckBox").each(function () {
            const $checkbox = $(this);

            const coefficient = Number(
                $checkbox.attr('data-coefficient')
            ) || 1;

            const merge = isTrue(
                $checkbox.attr('data-merge')
            );

            let calculationAmount = 0;

            if (this.checked) {
                const baseAmount = merge
                    ? result.netSumAllProduct
                    : finalSum;

                calculationAmount =
                    baseAmount * (coefficient - 1);

                finalSum += calculationAmount;
            }

            // شناسه مستقل برای نمایش نتیجه هر محاسبه
            const summaryId = $checkbox.attr('data-summary-id');

            if (summaryId) {
                const summaryElement = document.getElementById(summaryId);

                if (summaryElement) {
                    $(summaryElement).text(
                        Math.round(calculationAmount).toLocaleString()
                    );
                }
            }
        });

        result.finalSum = finalSum;

        $("#sumAllProductRow").text(
            Math.round(result.sumRow).toLocaleString()
        );

        $("#sumAllDiscountRow").text(
            Math.round(result.sumDiscount).toLocaleString()
        );

        $("#netSumAllProductRow").text(
            Math.round(result.netSumAllProduct).toLocaleString()
        );

        $("#finalSum").text(
            Math.round(result.finalSum).toLocaleString()
        );

        return result;
    };

// ثبت فقط یک رویداد برای تمام چک‌باکس‌ها
    $("#ChargesDeductionsList")
        .off('change.priceSuggestionCalculation', '.chargesDeductionCheckBox')
        .on('change.priceSuggestionCalculation', '.chargesDeductionCheckBox', function () {
            sumAllRow();
        });


    $("#mainChargesDeductions").on('change', '.chargesDeductionCheckBox', function () {
        let sumSummary = sumAllRow();
        let finalSum = sumSummary.netSumAllProduct;

        $(".chargesDeductionCheckBox").each(function () {
            let coefficient = Number($(this).data('coefficient'));
            let coefficientPercent = coefficient - 1;
            let merge = $(this).data('merge');
            let identifier = $(this).data('identifier');

            if (this.checked) {
                let baseAmount = merge ? sumSummary.netSumAllProduct : finalSum;
                let percentageAmount = baseAmount * coefficientPercent;

                $(`#${identifier}_tr`).text(
                    Math.round(percentageAmount).toLocaleString()
                );

                finalSum += percentageAmount;
            } else {
                $(`#${identifier}_tr`).text(0);
            }
        });

        $("#finalSum").text(Math.round(finalSum).toLocaleString());
    });

    /*
    |--------------------------------------------------------------------------
    | Product row template
    |--------------------------------------------------------------------------
    */

    const makeProductRow = rowCounter => {
        return `
            <tr>
                <td class="border"></td>

                <td class="border">
                    <select
                        class="form-control product_id"
                        id="product_id_${rowCounter}"
                        name="productList[${rowCounter}][product_id]"
                    >
                        <option value="" selected disabled>انتخاب کنید</option>
                    </select>
                </td>

                <td class="border">
                    <select
                        class="form-control product_child_id"
                        name="productList[${rowCounter}][product_child_id]"
                        disabled
                    >
                        <option value="">واحد اصلی</option>
                    </select>

                    <input
                        type="hidden"
                        class="product_unit_id"
                        name="productList[${rowCounter}][unit_id]"
                        value=""
                    >
                </td>

                <td class="border">
                    <input
                        class="form-control product_amount"
                        readonly
                        required
                        name="productList[${rowCounter}][product_amount]"
                    />
                </td>

                <td class="border">
                    <input
                        class="form-control product_unit_price"
                        readonly
                        required
                        name="productList[${rowCounter}][product_unit_price]"
                    />
                </td>

                <td class="border">
                    <div class="input-group">
                        <input
                            class="form-control text-center productSumRowWithOutDiscount"
                            type="hidden"
                            value="0"
                            readonly
                        >

                        <input
                            class="form-control text-center productSumRow"
                            value="0"
                            readonly
                        >

                        <div class="input-group-append">
                            <span class="input-group-text font-small-2">ریال</span>
                        </div>
                    </div>

                    <input
                        class="form-control discountType"
                        type="hidden"
                        readonly
                        name="productList[${rowCounter}][discount_type]"
                    >

                    <div class="input-group" style="margin-top: 3px">
                        <div class="input-group-append">
                            <span class="input-group-text font-small-2">واحد تخفیف</span>
                        </div>

                        <input
                            class="form-control discountUnitAmount text-center"
                            readonly
                            placeholder="واحد تخفیف"
                            name="productList[${rowCounter}][discount_unit_amount]"
                        >
                    </div>

                    <div class="input-group" style="margin-top: 3px">
                        <div class="input-group-append">
                            <span class="input-group-text font-small-2">مجموع تخفیف</span>
                        </div>

                        <input
                            class="form-control discountAmount text-center"
                            readonly
                            placeholder="مجموع تخفیف"
                            name="productList[${rowCounter}][discount_amount]"
                        >

                        <div class="input-group-append">
                            <span class="input-group-text font-small-2">ریال</span>
                        </div>
                    </div>

                    <div class="input-group" style="margin-top: 3px">
                        <div class="input-group-append">
                            <span class="input-group-text font-small-2">
                                قیمت واحد پس از تخفیف
                            </span>
                        </div>

                        <input
                            class="form-control text-center unitPriceAfterDiscount"
                            readonly
                            placeholder="قیمت واحد پس از تخفیف"
                            name="productList[${rowCounter}][unit_price_after_discount]"
                        >

                        <div class="input-group-append">
                            <span class="input-group-text font-small-2">ریال</span>
                        </div>
                    </div>
                </td>

                <td class="border">
                    <div class="dropup">
                        <span
                            class="bx bx-dots-vertical-rounded font-medium-3 dropdown-toggle nav-hide-arrow cursor-pointer"
                            data-toggle="dropdown"
                            aria-haspopup="true"
                            aria-expanded="false"
                            role="menu"
                        ></span>

                        <div class="dropdown-menu" x-placement="bottom-start">
                            <a
                                class="dropdown-item text-danger removeProductRowButton"
                                style="cursor: pointer"
                            >
                                <i class="bx bx-trash-alt text-danger mr-1"></i>
                                حذف ردیف
                            </a>

                            <a
                                class="dropdown-item text-primary discountButton"
                                data-type="percentage"
                                style="cursor: pointer;"
                            >
                                <i class="bx bxs-discount text-primary mr-1"></i>
                                تخفیف درصدی
                            </a>

                            <a
                                class="dropdown-item text-secondary discountButton"
                                data-type="cash"
                                style="cursor: pointer;"
                            >
                                <i class="bx bx-money text-secondary mr-1"></i>
                                تخفیف ریالی
                            </a>

                            <a
                                class="dropdown-item text-danger removeDiscountButton"
                                style="cursor: pointer;display: none"
                            >
                                <i class="bx bx-x text-danger mr-1"></i>
                                حذف تخفیف
                            </a>
                        </div>
                    </div>
                </td>
            </tr>
        `;
    };

    let mainProductCount = $("#mainProduct tr").length + 1;

    /*
    |--------------------------------------------------------------------------
    | Charges and deductions switch
    |--------------------------------------------------------------------------
    */

    const makeSwitchBox = ({id, netSumMerge = false, coefficient, identifier     }) => {
        return `
            <div class="custom-control custom-switch custom-switch-success">
                <input
                    type="checkbox"
                    name="chargesDeductionCheckBox[${identifier}]"
                    value="${identifier}"
                    class="custom-control-input chargesDeductionCheckBox"
                    data-merge="${netSumMerge}"
                    data-coefficient="${coefficient}"
                    data-identifier="${identifier}"
                    checked
                    id="chargesDeduction_${id}"
                >

                <label class="custom-control-label" for="chargesDeduction_${id}">
                    <span class="switch-icon-left">
                        <i class="bx bx-check"></i>
                    </span>

                    <span class="switch-icon-right">
                        <i class="bx bx-x"></i>
                    </span>
                </label>
            </div>
        `;
    };

    /*
    |--------------------------------------------------------------------------
    | Brand change
    |--------------------------------------------------------------------------
    */

    $("#brand_id")
        .off('change.proformaSettings')
        .on('change.proformaSettings', function (event, settings = {}) {

            const brandId = $(this).val();

            if (!brandId) {
                return;
            }

            if (!settings.preserveProducts) {
                $("#mainProduct").empty();

                mainProductCount = 1;

                resetProductsCache();
                countProductRow();
            }

            $("#mainChargesDeductions").empty();
            $("#mainChargesDeductionsSumTr").empty();

            $.ajax({
                url: '/ProformaInvoiceSettings/getProformaInvoiceSettings',
                method: 'GET',
                data: { brandId },
                dataType: 'json',

                success: result => {
                    $.each(result.chargesDeduction || [], function (key, item) {
                        $("#mainChargesDeductions").append(`
                        <tr>
                            <td class="border">${item.title}</td>
                            <td class="border">
                                ${makeSwitchBox({
                            id: item.id,
                            coefficient: item.coefficient,
                            netSumMerge: item.netSumMerge,
                            identifier: item.identifier
                        })}
                            </td>
                        </tr>
                    `);

                        $("#mainChargesDeductionsSumTr").append(`
                        <tr>
                            <td>${item.title}</td>
                            <td class="text-right">
                                <span id="${item.identifier}_tr" dir="rtl">0</span>
                                <span> ریال</span>
                            </td>
                        </tr>
                    `);
                    });

                    $('#payment_terms').joditEditor({
                        value: result.settings?.payment_terms || ''
                    });

                    $('#description').joditEditor({
                        value: result.settings?.payment_terms || ''
                    });

                    $('#priceSuggestionConditions').joditEditor({
                        value: result.settings?.bottom_invoice_text || ''
                    });

                    sumAllRow();
                }
            });
        });


    /*
    |--------------------------------------------------------------------------
    | Add product
    |--------------------------------------------------------------------------
    */

    $("#addProductButton").on('click', function () {
        let brand = $("#brand_id").val();

        if (!brand) {
            customAlert('warning', 'برند را انتخاب کنید');
            return;
        }

        let rowCounter = mainProductCount;

        ensureProductsLoaded(result => {
            let $row = $(makeProductRow(rowCounter));

            $("#mainProduct").append($row);

            let $productSelect = $row.find('.product_id');

            $.each(result, function (key, item) {
                $productSelect.append(`
                    <option value="${item.id}">
                        ${item.serialNumber} - ${item.title}
                    </option>
                `);
            });

            $productSelect.select2({
                width: '100%'
            });

            countProductRow();

            mainProductCount++;
        });
    });

    /*
    |--------------------------------------------------------------------------
    | Remove product row
    |--------------------------------------------------------------------------
    */

    $("#mainProduct").on('click', '.removeProductRowButton', function () {
        let $button = $(this);
        let $row = $button.closest('tr');

        if ($button.data('id') !== undefined) {
            swal.fire({
                icon: 'warning',
                title: '<h5>توجه !</h5>',
                text: 'بعد از حذف امکان بازگشت وجود ندارد',
                confirmButtonText: 'تایید',
                showDenyButton: true,
                denyButtonText: 'انصراف',
                preConfirm: () => {
                    $.ajax({
                        url: '/ProformaInvoice/removeProductRow',
                        type: 'POST',
                        data: {
                            id: $button.data('id')
                        },
                        success: result => {
                            if (result === 'deleteSuccess') {
                                $row.remove();

                                sumAllRow();
                                countProductRow();

                                customAlert('success', 'حذف با موفقیت انجام شد');
                            } else {
                                customAlert('error', 'خطا در حذف');
                            }
                        }
                    });
                }
            });
        } else {
            $row.remove();

            sumAllRow();
            countProductRow();
        }
    });

    /*
    |--------------------------------------------------------------------------
    | Product selection
    |--------------------------------------------------------------------------
    */

    $("#mainProduct").on('change', '.product_id', function () {
        let $row = $(this).closest('tr');
        let product = getProductById($(this).val());

        if (!product) {
            return;
        }

        fillProductChildren($row, product);
        $(".product_child_id").select2({
            width: '100%'
        })

        $row.find('.product_amount')
            .prop('readonly', false)
            .priceInput();

        resetRowDiscount($row);

        updateRowPrice($row, normalizePrice(product.unitPrice));
    });

    /*
    |--------------------------------------------------------------------------
    | Packaging selection
    |--------------------------------------------------------------------------
    */

    $("#mainProduct").on('change', '.product_child_id', function () {
        let $row = $(this).closest('tr');
        let product = getSelectedProduct($row);

        if (!product) {
            return;
        }

        let selectedPrice = getSelectedPackagingPrice($row, product);

        // unit_id همیشه واحد اصلی محصول است.
        $row.find('.product_unit_id').val(product.unitId || '');

        // با تغییر بسته‌بندی، تخفیف قبلی معتبر نیست.
        resetRowDiscount($row);

        updateRowPrice($row, selectedPrice);
    });

    /*
    |--------------------------------------------------------------------------
    | Amount and price calculation
    |--------------------------------------------------------------------------
    */

    $("#mainProduct").on(
        'input',
        '.product_amount, .product_unit_price',
        function () {

            calculateProductRow(
                $(this).closest('tr')
            );

        }
    );

    /*
    |--------------------------------------------------------------------------
    | Discount
    |--------------------------------------------------------------------------
    */

    $("#mainProduct").on('click', '.discountButton', function () {
        let $button = $(this);
        let $row = $button.closest('tr');
        let $dropdownMenu = $button.closest('.dropdown-menu');

        let discountType = $button.data('type');
        let textDiscountType = $button.text().trim();

        let unitPrice = normalizePrice(
            $row.find('.product_unit_price').val()
        );

        let productAmount = normalizePrice(
            $row.find('.product_amount').val()
        );

        if (!unitPrice) {
            swal.fire({
                icon: 'warning',
                title: '<h6>توجه !</h6>',
                text: 'لطفا ابتدا یک محصول و قیمت واحد را وارد کنید',
                confirmButtonText: 'متوجه شدم'
            });

            return;
        }

        swal.fire({
            title: `<h6>${textDiscountType}</h6><hr>`,
            html: `
                <div class="input-group">
                    <input class="form-control" id="discountAmount">

                    <div class="input-group-append">
                        <span class="input-group-text">
                            ${discountType == 'percentage' ? '%' : 'ریال'}
                        </span>
                    </div>
                </div>
            `,
            confirmButtonText: 'ثبت',

            preConfirm: () => {
                let discountAmount = normalizePrice($("#discountAmount").val());

                if (isNaN(discountAmount) || $("#discountAmount").val() === '') {
                    swalValidate('لطفا مقدار تخفیف را وارد کنید');
                    return false;
                }

                if (discountType == 'percentage') {
                    if (discountAmount < 0 || discountAmount > 100) {
                        swalValidate('درصد تخفیف باید بین صفر تا صد باشد');
                        return false;
                    }

                    $row.find('.discountType').val(discountType);

                    $row.find('.discountAmount').val(
                        formatPrice(
                            productAmount * (unitPrice * discountAmount) / 100
                        )
                    );

                    $row.find('.unitPriceAfterDiscount').val(
                        formatPrice(
                            unitPrice - (unitPrice * discountAmount) / 100
                        )
                    );
                }

                if (discountType == 'cash') {
                    if (discountAmount < 0 || discountAmount > unitPrice) {
                        swalValidate('مقدار تخفیف نمی‌تواند از قیمت واحد بیشتر باشد');
                        return false;
                    }

                    $row.find('.discountType').val(discountType);

                    $row.find('.discountAmount').val(
                        formatPrice(productAmount * discountAmount)
                    );

                    $row.find('.unitPriceAfterDiscount').val(
                        formatPrice(unitPrice - discountAmount)
                    );
                }

                $dropdownMenu.find('.discountButton').hide();
                $dropdownMenu.find('.removeDiscountButton').show();

                $row.find('.discountUnitAmount').val(
                    formatPrice(discountAmount)
                );

                let unitPriceAfterDiscount = normalizePrice(
                    $row.find('.unitPriceAfterDiscount').val()
                );

                $row.find('.productSumRow').val(
                    formatPrice(unitPriceAfterDiscount * productAmount)
                );

                sumAllRow();
            }
        });

        if (discountType == 'percentage') {
            $("#discountAmount").numberInputAndDecimal();
        }

        if (discountType == 'cash') {
            $("#discountAmount").priceInput();
        }
    });

    /*
    |--------------------------------------------------------------------------
    | Remove discount
    |--------------------------------------------------------------------------
    */

    $("#mainProduct").on('click', '.removeDiscountButton', function () {
        let $button = $(this);
        let $row = $button.closest('tr');

        let productAmount = normalizePrice(
            $row.find('.product_amount').val()
        );

        let unitPrice = normalizePrice(
            $row.find('.product_unit_price').val()
        );

        $row.find('.discountType').val('');
        $row.find('.discountAmount').val('');
        $row.find('.discountUnitAmount').val('');

        $row.find('.unitPriceAfterDiscount').val(
            formatPrice(unitPrice)
        );

        $row.find('.productSumRow').val(
            formatPrice(unitPrice * productAmount)
        );

        sumAllRow();

        $button.closest('.dropdown-menu').find('.discountButton').show();
        $button.closest('.dropdown-menu').find('.removeDiscountButton').hide();
    });

    /*
    |--------------------------------------------------------------------------
    | Marketer
    |--------------------------------------------------------------------------
    */

    $("#marketer_id").on('change', function () {
        let percent = $(this).find(':selected').data('percent');

        $("#marketer_percent").text(percent);
    });

    /*
    |--------------------------------------------------------------------------
    | Initial setup
    |--------------------------------------------------------------------------
    */

    countProductRow();

    if ($("#mainProduct tr").length && $("#brand_id").val()) {
        initializeExistingRows();
    } else {
        sumAllRow();
    }

    /*
    |--------------------------------------------------------------------------
    | Charges and deductions
    |--------------------------------------------------------------------------
    */

    let chargesDeductionsRequest = null;


    const loadChargesDeductions = (brandId, preserveSelection = false) => {

        if (chargesDeductionsRequest) {
            chargesDeductionsRequest.abort();
        }

        $("#ChargesDeductionsList").empty();
        $("#mainChargesDeductionsSumTr").empty();

        if (!brandId) {
            sumAllRow();
            return;
        }

        chargesDeductionsRequest = $.ajax({
            url: `/PriceSuggestion/GetChargesDeductionsList/${brandId}`,
            method: 'GET',
            dataType: 'json',

            success: result => {

                if (result === "searchFailed" || result?.success === false) {
                    sumAllRow();

                    swal.fire({
                        icon: 'warning',
                        title: 'تنظیمات پیشنهاد قیمت پیدا نشد',
                        confirmButtonText: 'بستن'
                    });

                    return;
                }

                // خروجی فعلی API آرایه مستقیم است.
                if (!Array.isArray(result)) {
                    console.error('Invalid charges deductions response:', result);
                    customAlert('error', 'ساختار اطلاعات محاسبات نامعتبر است');
                    return;
                }

                let html = '';
                let summaryHtml = '';

                result.forEach(item => {

                    const identifier = String(item.identifier || '');

                    if (!identifier || !item.coefficient) {
                        return;
                    }

                    const summaryId = `chargesDeductionSum_${identifier}`;

                    const coefficient = Number(item.coefficient);

                    const isChecked = preserveSelection
                        ? selectedChargesDeductions.includes(identifier)
                        : true;

                    html += `
                    <tr>
                        <td class="border align-middle">
                            ${item.title || ''}
                        </td>

                        <td class="border align-middle">
                            <div class="custom-control custom-switch custom-switch-success">

                                <input
                                    type="checkbox"
                                    name="chargesDeductionCheckBox[${identifier}]"
                                    value="${identifier}"
                                    class="custom-control-input chargesDeductionCheckBox"
                                    data-coefficient="${coefficient}"
                                    data-identifier="${identifier}"
                                    data-summary-id="${summaryId}"
                                    data-merge="false"
                                    ${isChecked ? 'checked' : ''}
                                    id="chargesDeduction_${identifier}"
                                >

                                <label
                                    class="custom-control-label"
                                    for="chargesDeduction_${identifier}"
                                >
                                    <span class="switch-icon-left">
                                        <i class="bx bx-check"></i>
                                    </span>

                                    <span class="switch-icon-right">
                                        <i class="bx bx-x"></i>
                                    </span>
                                </label>

                            </div>
                        </td>
                    </tr>
                `;

                    summaryHtml += `
                    <tr>
                        <td>${item.title}</td>

                        <td class="text-right">
                            <span id="${summaryId}" dir="rtl">0</span>
                            <span> ریال</span>
                        </td>
                    </tr>
                `;
                });

                $("#ChargesDeductionsList").html(html);
                $("#mainChargesDeductionsSumTr").html(summaryHtml);

                sumAllRow();
            },

            error: (xhr, status) => {
                if (status !== 'abort') {
                    customAlert('error', 'خطا در دریافت محاسبات');
                }
            }
        });
    };

    /*
    |--------------------------------------------------------------------------
    | Brand change
    |--------------------------------------------------------------------------
    */
    $("#brand_id").off('change.priceSuggestionBrand');

    $("#brand_id")
        .off('change.priceSuggestionBrand')
        .on('change.priceSuggestionBrand', function (event, settings = {}) {

            const brandId = $(this).val();

            if (!brandId) {
                return;
            }

            const preserveProducts = settings.preserveProducts === true;
            const preserveSelection = settings.preserveSelection === true;

            if (!preserveProducts) {
                $("#mainProduct").empty();
                mainProductCount = 1;

                resetProductsCache();
                countProductRow();
            } else {
                resetProductsCache();

                if ($("#mainProduct tr").length) {
                    initializeExistingRows();
                }
            }

            loadChargesDeductions(brandId, preserveSelection);

            sumAllRow();
        });

    /*
    |--------------------------------------------------------------------------
    | Team brands
    |--------------------------------------------------------------------------
    */

    let teamBrandsRequest = null;

    const resetBrandSelect = (
        message = 'ابتدا تیم فروش را انتخاب کنید'
    ) => {
        const $brand = $("#brand_id");

        $brand
            .empty()
            .append(
                $('<option>', {
                    value: '',
                    text: message,
                    disabled: true,
                    selected: true
                })
            )
            .val('')
            .prop('disabled', true)
            .trigger('change.select2');
    };

    const loadTeamBrands = (
        teamId,
        selectedBrandId = null,
        isInitial = false
    ) => {
        if (teamBrandsRequest) {
            teamBrandsRequest.abort();
            teamBrandsRequest = null;
        }

        const $brand = $("#brand_id");

        const hasExistingProducts = $("#mainProduct tr").length > 0;

        const preserveProducts = (
            isInitial &&
            Boolean(selectedBrandId) &&
            hasExistingProducts
        );

        const preserveSelection = (
            isInitial &&
            Boolean(selectedBrandId)
        );

        resetBrandSelect('در حال دریافت برندهای تیم...');

        if (!teamId) {
            return;
        }

        let request;

        request = $.ajax({
            url: `/salesTeam/getSalesTeamPermissionBradsByteam/${teamId}`,
            method: 'GET',
            dataType: 'json',

            success: result => {
                let brands = [];

                if (Array.isArray(result)) {
                    brands = result;
                } else if (Array.isArray(result?.[String(teamId)])) {
                    brands = result[String(teamId)];
                } else if (Array.isArray(result?.brands)) {
                    brands = result.brands;
                } else if (Array.isArray(result?.data?.[String(teamId)])) {
                    brands = result.data[String(teamId)];
                } else if (Array.isArray(result?.data)) {
                    brands = result.data;
                }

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

                if (!uniqueBrands.length) {
                    resetBrandSelect('این تیم برند دارای محصولی ندارد');
                    return;
                }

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

                if (
                    selectedBrandId &&
                    seenBrands.has(String(selectedBrandId))
                ) {
                    $brand
                        .val(String(selectedBrandId))
                        .trigger('change', [{
                            preserveProducts,
                            preserveSelection
                        }]);
                } else {
                    $brand
                        .val('')
                        .trigger('change.select2');

                    if (selectedBrandId) {
                        console.warn(
                            'برند ذخیره‌شده در لیست برندهای تیم وجود ندارد:',
                            selectedBrandId
                        );
                    }
                }
            },

            error: (xhr, status) => {
                if (status !== 'abort') {
                    resetBrandSelect('خطا در دریافت برندها');
                    customAlert('error', 'دریافت برندهای تیم با خطا مواجه شد');
                }
            },

            complete: () => {
                if (teamBrandsRequest === request) {
                    teamBrandsRequest = null;
                }
            }
        });

        teamBrandsRequest = request;
    };

    /*
    |--------------------------------------------------------------------------
    | Team change
    |--------------------------------------------------------------------------
    */

    $("#sale_team_id")
        .off('change.teamBrands')
        .on('change.teamBrands', function () {

            const teamId = $(this).val();

            $("#mainProduct").empty();

            $("#mainChargesDeductions").empty();
            $("#ChargesDeductionsList").empty();
            $("#mainChargesDeductionsSumTr").empty();

            mainProductCount = 1;

            resetProductsCache();

            if (chargesDeductionsRequest) {
                chargesDeductionsRequest.abort();
                chargesDeductionsRequest = null;
            }

            countProductRow();
            sumAllRow();

            resetBrandSelect();

            if (!teamId) {
                return;
            }

            loadTeamBrands(teamId);
        });

    /*
    |--------------------------------------------------------------------------
    | Page initialization
    |--------------------------------------------------------------------------
    */

// در صفحه ویرایش، تیم و برند قبلی حفظ می‌شوند.
    const initialTeamId = $("#sale_team_id").val();

    const initialBrandId =
        $("#brand_id").attr('data-selected-brand') || null;

    if (initialTeamId) {
        loadTeamBrands(
            initialTeamId,
            initialBrandId,
            true
        );
    } else {
        resetBrandSelect();
    }

    countProductRow();
    sumAllRow();

});