{include "sections/header.tpl"}
{include "sections/top-bar.tpl"}
{include "sections/side-menu.tpl"}
<div class="app-content content">
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="card no-cardLoader">
                    <div class="card-header d-flex align-items-center justify-content-between">
                        <h4 class="card-title mb-0">لیست {$pluralName}</h4>

                        <div class="d-flex align-items-center gap-2">
                            {$buttonHelper->createAndBackButton($singleName)}

                            <a type="button" class="erp-btn-add text-white mr-1 searchByProduct">
                                جستجو با محصول
                            </a>
                        </div>
                    </div>
                    <div class="card-content">
                        <div class="card-body">
                            <table class="table table-hover table-striped text-center responsive" id="mainTable"
                                   style="background-color: #fff;border-radius: 5px;">
                                <thead class="thead-dark">
                                <tr class="text-center">
                                    <th class="border">#</th>
                                    <th class="border ">عنوان</th>
                                    <th class="border">انبار</th>
                                    <th class="border">تاریخ ورود</th>
                                    <th class="border">کاربر</th>
                                    <th class="border">عملیات</th>
                                </tr>
                                </thead>
                                <tbody>
                                {foreach $getData as $data}
                                    <tr>
                                        <td class="border">{counter}</td>
                                        <td class="border">{$data->title}</td>
                                        <td class="border">{$data->warehouseData->ware_house_name}</td>
                                        <td class="border">{jdate("Y/m/d",strtotime($data['entry_datetime']))}</td>
                                        <td class="border">{$data->userData->full_name}</td>
                                        <td class="border">
                                            <div class="dropup">
                                                        <span class="bx bx-dots-vertical-rounded font-medium-3 dropdown-toggle nav-hide-arrow cursor-pointer"
                                                              data-toggle="dropdown" aria-haspopup="true"
                                                              aria-expanded="false" role="menu">
                                                        </span>
                                                <div class="dropdown-menu" x-placement="bottom-start"
                                                     style="position: absolute; transform: translate3d(53px, 20px, 0px); top: 0px; left: 0px; will-change: transform;">
                                                    <a class="dropdown-item"
                                                       href="/EntryWarehouse/viewIndex/{$data['id']}"><i
                                                                class="bx bx-show mr-1"></i>مشاهده جزییات</a>
                                                    <a type="button" class="dropdown-item plates"
                                                       data-text='{$data["driver_plaques"]}'><i
                                                                class="bx bx-car mr-1"></i>مشاهده پلاک
                                                    </a>
                                                    <a type="button" class="dropdown-item file"
                                                       data-id="{$data['id']}"
                                                       data-text='{$data["documents"]}'><i class="bx bx-file mr-1"></i>مستندات
                                                    </a>
                                                    <a type="button" class="dropdown-item description"
                                                       data-text='{$data["description"]}'><i
                                                                class="bx bx-note mr-1"></i>توضیحات
                                                    </a>
                                                </div>
                                            </div>
                                        </td>

                                    </tr>
                                {/foreach}
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="groupDetailModal" role="dialog"
     aria-labelledby="groupDetailModalLabel" aria-hidden="true">

    <div class="modal-dialog modal-xl" role="document"
         style="max-width: 96%;">

        <div class="modal-content group-detail-modal">

            <div class="modal-header group-modal-header">
                <div>
                    <h5 class="modal-title mb-1 text-white" id="groupDetailModalLabel">
                        <i class="bx bx-search-alt mr-1"></i>
                        جستجو بر اساس محصول
                    </h5>
                    <small>مشاهده سوابق ورود محصول به انبار و جزئیات آن</small>
                </div>

                <button type="button" class="close text-white" data-dismiss="modal">
                    <span>&times;</span>
                </button>
            </div>

            <div class="modal-body group-modal-body">

                <div id="groupDetailContent">
                    <div class="text-center py-5">
                        <i class="bx bx-loader-alt bx-spin font-large-2"></i>
                        <p class="mt-1">در انتظار دریافت اطلاعات...</p>
                    </div>
                </div>

            </div>

            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-dismiss="modal">
                    <i class="bx bx-x mr-1"></i>
                    بستن
                </button>
            </div>

        </div>
    </div>
</div>

<style>
    .iran-plate-swal {
        width: 850px !important;
        max-width: 95% !important;
        border-radius: 20px !important;
        padding: 30px !important;
        font-family: inherit;
    }

    .iran-plate-swal .swal2-title {
        font-size: 22px;
        color: #172554;
        margin-bottom: 35px;
    }

    .iran-plate-container {
        width: 100%;
    }

    .iran-plate {
        width: 100%;
        height: 155px;
        display: flex;
        align-items: stretch;
        background: #fff;
        border: 5px solid #222;
        border-radius: 16px;
        overflow: hidden;
        box-shadow: 0 4px 10px rgba(0, 0, 0, .2);
        box-sizing: border-box;
    }

    .plate-country {
        width: 105px;
        min-width: 105px;
        background: #0755bd;
        color: white;
        display: flex;
        flex-direction: column;
        justify-content: center;
        align-items: center;
        gap: 5px;
        border-right: 2px solid #222;
        font-family: Arial, sans-serif;
        font-size: 17px;
    }

    .iran-flag {
        width: 65px;
        height: 40px;
        border-radius: 3px;
        background: linear-gradient(
                to bottom,
                #239f40 0%,
                #239f40 33.33%,
                white 33.33%,
                white 66.66%,
                #da0000 66.66%,
                #da0000 100%
        );
        margin-bottom: 5px;
    }

    .plate-numbers {
        flex: 1;
        min-width: 0;
        display: flex;
        justify-content: center;
        align-items: center;
        direction: ltr;
        background: #fff;
        padding: 0 10px;
    }

    .plate-section {
        flex: 1;
        height: 100%;
        display: flex;
        justify-content: center;
        align-items: center;
        font-family: Arial, sans-serif;
        font-size: 48px;
        font-weight: 800;
        color: #111;
        white-space: nowrap;
    }

    .plate-letter {
        flex: 0.8;
        font-family: inherit;
        border-left: 1px solid #bbb;
        border-right: 1px solid #bbb;
    }

    .plate-code {
        width: 100px;
        min-width: 100px;
        border-left: 2px solid #aaa;
        display: flex;
        flex-direction: column;
        justify-content: center;
        align-items: center;
        gap: 3px;
        color: #111;
    }

    .plate-code strong {
        font-family: Arial, sans-serif;
        font-size: 35px;
    }

    .plate-code span {
        font-size: 19px;
        font-weight: bold;
    }

    .iran-emblem {
        font-size: 25px;
        line-height: 1;
    }

    .plate-details {
        display: flex;
        flex-wrap: wrap;
        justify-content: space-around;
        gap: 10px;
        background: #f1f5ff;
        padding: 20px 10px;
        border-radius: 15px;
        margin-top: 25px;
    }

    .plate-detail {
        flex: 1;
        min-width: 75px;
        display: flex;
        flex-direction: column;
        align-items: center;
        gap: 10px;
        border-left: 1px solid #d5dced;
    }

    .plate-detail:last-child {
        border-left: none;
    }

    .plate-detail span {
        font-size: 13px;
        color: #64748b;
    }

    .plate-detail strong {
        font-size: 19px;
        color: #172554;
    }

    .iran-plate-confirm {
        background: #155eef !important;
        color: #fff !important;
        border: none !important;
        border-radius: 10px !important;
        padding: 13px 50px !important;
        font-size: 16px !important;
        font-weight: bold !important;
        cursor: pointer;
        margin-top: 15px !important;
    }

    @media (max-width: 550px) {
        .iran-plate-swal {
            padding: 15px !important;
        }

        .iran-plate {
            height: 105px;
            border-width: 3px;
        }

        .plate-country {
            width: 60px;
            min-width: 60px;
            font-size: 11px;
        }

        .iran-flag {
            width: 38px;
            height: 24px;
        }

        .plate-code {
            width: 58px;
            min-width: 58px;
        }

        .plate-code strong {
            font-size: 23px;
        }

        .plate-code span {
            font-size: 13px;
        }

        .iran-emblem {
            font-size: 17px;
        }

        .plate-section {
            font-size: 25px;
        }

        .plate-numbers {
            padding: 0 3px;
        }

        .plate-details {
            gap: 15px 5px;
        }

        .plate-detail {
            min-width: 65px;
        }
    }

    .group-detail-modal {
        border: 0;
        border-radius: 12px;
        overflow: hidden;
        min-height: 85vh;
    }

    .group-modal-header {
        background: linear-gradient(135deg, #344767, #1e293b);
        color: #fff;
        padding: 18px 24px;
    }

    .group-modal-header small {
        color: rgba(255,255,255,.7);
    }

    .group-modal-body {
        background: #f7f8fa;
        overflow-y: auto;
        min-height: 65vh;
    }

    .group-search-box {
        background: #fff;
        padding: 20px;
        border-radius: 10px;
        border: 1px solid #e8eaf0;
        margin-bottom: 20px;
    }

    .group-table-box {
        background: #fff;
        border: 1px solid #e8eaf0;
        border-radius: 10px;
        padding: 18px;
    }

    .group-table-box .table {
        margin-bottom: 0;
        white-space: nowrap;
    }

    .group-table-box .table thead th {

        font-weight: 600;
        padding: 14px 10px;
        border-bottom: 2px solid #e2e5ec;
    }

    .group-table-box .table tbody td {
        padding: 13px 10px;
        vertical-align: middle;
    }

    .group-table-box .table tbody tr {
        transition: background .2s ease;
    }

    .group-table-box .table tbody tr:hover {
        background: #f5f8ff;
    }

    .group-action-button {
        cursor: pointer;
        font-size: 23px;
        color: #344767;
    }

    .group-action-button:hover {
        color: #5a8dee;
    }

    .group-product-label {
        color: #344767;
        font-weight: 600;
    }

    .group-modal-body .select2-container {
        width: 100% !important;
    }

    .group-result-title {
        color: #344767;
        font-weight: 600;
        margin-bottom: 15px;
    }

    /* نمایش Swal روی مودال Bootstrap */
    .swal2-container {
        z-index: 20000 !important;
    }
    .card-header {
        display: flex !important;
        align-items: center;
        justify-content: space-between;
    }

    .card-header .heading-elements {
        position: static !important;
        display: flex;
        align-items: center;
        gap: 8px;
    }
</style>
{include "sections/footer.tpl"}