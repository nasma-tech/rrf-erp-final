$(function () {
    "use strict";

    function escapeHtml(value) {
        return $('<div>').text(value ?? '-').html();
    }

    $(".viewDetail").on('click', function () {
        let id = $(this).data('id');
        let label = $(this).data('label');

        $('#groupDetailModalLabel').text(`اعضای گروه ${label}`);
        $('#groupDetailContent').html(`
            <div class="text-center p-3">
                <i class="bx bx-loader-alt bx-spin"></i>
                در حال دریافت اطلاعات...
            </div>
        `);

        $('#groupDetailModal').modal('show');

        $.ajax({
            url: `/salesTeam/getGroupData/${id}`,
            method: "GET",
            dataType: "json",

            success: function (result) {
                console.log(result);

                let data = Array.isArray(result)
                    ? result
                    : Array.isArray(result.data)
                        ? result.data
                        : [];


                let rows = data.map((item, index) => `
                    <tr class="text-center">
                        <td>${index + 1}</td>
                        <td>${escapeHtml(item.sales_team?.team_title)}</td>
                        <td>${escapeHtml(item.user?.full_name)}</td>
                        <td>${escapeHtml(item.created_at)}</td>
                        <td>${escapeHtml(item.updated_at)}</td>
                        <td>
                            <a class="btn btn-sm btn-secondary discountPolicy" data-team="${item.salesTeam_id}">
                                <i class="bx bxs-discount text-white"></i>
                            </a>
                            <a class="btn btn-sm btn-warning"
                                href="/salesTeam/editIndex/${item.salesTeam_id}">
                                <i class="bx bx-edit-alt text-white"></i>
                            </a>
                            <a class="btn btn-sm btn-primary"
                                href="/salesTeam/permissions/${item.salesTeam_id}">
                                <i class="bx bx-key text-white"></i>
                            </a>
                            <a href="teamSetting/${item.salesTeam_id}" class="btn btn-sm btn-light">
                            <i class="bx bxs-cog"></i></a>
                            <button class="btn btn-sm btn-danger deleteGroupTeam"
                                data-team-name="${item.sales_team?.team_title}"
                                data-groupname="${escapeHtml(label)}"
                                data-group-id="${item.SalesTeamGroup_id}"
                                data-team-id="${item.salesTeam_id}">
                                <i class="bx bx-trash-alt"></i>
                            </button>
                            
                        </td>
                    </tr>
                `).join('');
                $('#groupDetailContent').html(`
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <a href="/salesTeam/addTeamIndex/${id}" class="btn btn-sm btn-primary addTeamToGroup"
                            data-group-id="${id}">
                            <i class="bx bx-plus"></i>
                            افزودن تیم
                        </a>
                    </div>

                    <div class="table-responsive">
                        <table class="table table-bordered table-striped">
                            <thead class="thead-dark">
                                <tr class="text-center">
                                    <th>#</th>
                                    <th>نام تیم فروش</th>
                                    <th>ثبت‌کننده</th>
                                    <th>تاریخ ایجاد</th>
                                    <th>آخرین ویرایش</th>
                                    <th>عملیات</th>
                                </tr>
                            </thead>
                            <tbody>
                                ${rows}
                            </tbody>
                        </table>
                    </div>
                `);
            },

            error: function (xhr) {
                console.log(xhr.responseText);

                $('#groupDetailContent').html(`
                    <div class="alert alert-danger text-center">
                        خطا در دریافت اطلاعات گروه
                    </div>
                `);
            }
        });
    });
    $(document).on('click', '.deleteGroupTeam', function () {
        let group_id = $(this).data("group-id")
        let team_id = $(this).data("team-id")
        let team_name = $(this).data("team-name")
        let group_name = $(this).data("groupname")

        swal.fire({
            icon: 'question',
            title: `آیا از حذف تیم ${team_name} در گروه ${group_name} مطمعن هستید؟`,
            confirmButtonText: "حذف شود",
            showDenyButton: true,
            denyButtonText: 'بستن',
            preConfirm: () => {
                $.ajax({
                    url: "deleteSalesTeam",
                    method: "POST",
                    data: {
                        team_id: team_id,
                        group_id: group_id
                    },
                    success: result => {
                        if (result == "deleteSucess") {
                            swal.fire({
                                icon: "success",
                                title: 'با موفقیت حذف شد',
                                confirmButtonText: 'بستن',
                            }).then(() => {
                                location.reload();
                            })
                        } else {
                            swal.fire({
                                icon: "warning",
                                title: 'حذف انجام نشد',
                                confirmButtonText: 'بستن',
                            }).then(() => {
                                location.reload();
                            })
                        }
                    }
                })
            }
        })
    });


    $(document).on("click", ".deleteGroup", function () {
        let id = $(this).data('id');

        $.ajax({
            url: `/salesTeam/checkGroupTeam/${id}`,
            method: "GET",
            dataType: "json",

            success: result => {
                if (result.message === 'withData') {

                    let teamList = result.data.map((item, index) => `
                    <tr>
                        <td>${$('<div>').text(item.sales_team?.team_title ?? '-').html()}</td>
                    </tr>
                `).join('');

                    Swal.fire({
                        icon: "warning",
                        title: "تیم‌های متصل به گروه",
                        html: `
                        <div class="table-responsive">
                            <table class="table table-bordered table-striped">
                                <thead>
                                    <tr>
                                        <th>نام تیم</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    ${teamList}
                                </tbody>
                            </table>
                        </div>
                    `,
                        showCancelButton: true,
                        confirmButtonText: "حذف گروه",
                        cancelButtonText: "بستن",
                        confirmButtonColor: "#ea5455"
                    }).then(result => {
                        if (result.isConfirmed) {
                            $.ajax({
                                url: `deleteGroup/${id}`,
                                method: "GET",
                                success: result => {
                                    if (result == "deleteSucess") {
                                        swal.fire({
                                            icon: "success",
                                            title: "با موفقیت حذف شد",
                                            confirmButtonText: "بستن"
                                        }).then(() => {
                                            location.reload();
                                        })
                                    } else {
                                        swal.fire({
                                            icon: "warning",
                                            title: "حذف انجام نشد",
                                            confirmButtonText: "بستن"
                                        }).then(() => {
                                            location.reload();
                                        })
                                    }
                                }
                            })
                        }
                    });

                } else {
                    swal.fire({
                        icon: "question",
                        title: 'از حذف گروه مطمعا هستید؟',
                        confirmButtonText: "بله",
                        showDenyButton: true,
                        denyButtonText: 'انصراف',
                    })
                }
            }
        });
    });

    $(document).on('click', '.discountPolicy', function () {
        let saleTeamId = $(this).data('team');
        $(".modal").modal('hide');
        const mainForm = () => {
            return `
            <form id="mainDiscountForm">
                <div class="card shadow">
                <div class="card-content">
                    <div class="card-body" style="height: 400px;overflow-y: auto">
                        <div class="table-responsive">
                            <table class="table table-striped table-hover">
                                <thead class="thead-dark">
                                    <tr>
                                        <th class="border" colspan="5">سایتگذاری</th>
                                        <th class="border">عملیات</th>
                                    </tr>
                                </thead>
                                <tbody id="mainDiscountPolicy"></tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
            </form>
          `
        }
        const policyBody = (counter) => {
            $.ajax({
                url: '/users/getUsersForm',
                dataType: 'json',
                success: result => {
                    $.each(result, function (key, item) {
                        $(`#userSelect_${counter}`).append(`<option value="${item.id}">${item.fullname}</option>`).select2({
                            width: '100%'
                        })
                    })
                }
            })
            return `
                <tr class="countRow_${counter}">
                    <td class="border">از</td>
                    <td class="border">
                        <div class="input-group">
                            <input class="form-control" maxlength="3" name="discountData[${counter}][from]">
                            <div class="input-group-append">
                                <span class="input-group-text">%</span>
                            </div>
                        </div>
                    </td>
                    <td class="border">تا</td>
                    <td class="border">
                        <div class="input-group">
                            <input class="form-control" maxlength="3" name="discountData[${counter}][to]">
                            <div class="input-group-append">
                                <span class="input-group-text">%</span>
                            </div>
                        </div>
                    </td>
                    <td class="border">
                        <select class="form-control" id="userSelect_${counter}" name="discountData[${counter}][user]"></select>
                    </td>
                    <td class="border">
                        <button class="btn btn-sm btn-danger w-100 removeRowButton">
                            <i class="bx bx-trash"></i>
                        </button>
                    </td>
                </tr>
            `
        }
        swal.fire({
            title: '<h5>سیاست گذاری تخفیف</h5><br>',
            html: mainForm(),
            width: '80%',
            showDenyButton: true,
            denyButtonText: 'افزودن ردیف',
            denyButtonColor: '#198754',
            focusConfirm: false,
            returnFocus: false,
            confirmButtonText:'ثبت',
            preDeny: () => {
                let count = $("#mainDiscountPolicy tr").length;
                $("#mainDiscountPolicy").append(policyBody(count));
                const newRow = $(`.countRow_${count}`);
                newRow.find('input:first').trigger('focus');
                return false;
            },
            preConfirm: () => {
                let form = $("#mainDiscountForm");
                let formData = new FormData(form[0]);
                formData.append('saleTeamId', saleTeamId);
                $.ajax({
                    url: '/salesTeam/discountPolicy',
                    type: 'POST',
                    data: formData,
                    cache: false,
                    processData: false,
                    contentType: false,
                    success: result => {
                        if (result.success){
                            customAlert('success',result.message)
                        }else {
                            customAlert('error',result.message)
                        }
                    }
                })
            }
        })
    })


});
