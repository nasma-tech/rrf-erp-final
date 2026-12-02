<style>

    /* ==========================================================
       ERP HEADER - PREMIUM EDITION
       Navy / White / Red | RTL | Bootstrap 4
    ========================================================== */

    :root {
        --erp-h-navy: #142b49;
        --erp-h-navy-dark: #10233c;
        --erp-h-navy-light: #1d4167;
        --erp-h-red: #ed5365;
        --erp-h-white: #ffffff;
        --erp-h-muted: #a9bad0;
        --erp-h-border: rgba(255,255,255,.09);
    }

    /* ================= HEADER ================= */

    .main-header-navbar {
        height: 74px !important;
        min-height: 74px !important;
        background:
                radial-gradient(ellipse at 85% 0%, rgba(59,112,166,.20), transparent 38%),
                linear-gradient(110deg, #10243d 0%, #142b49 52%, #193959 100%) !important;
        border: none !important;
        border-bottom: 1px solid rgba(255,255,255,.08) !important;
        box-shadow: 0 5px 25px rgba(13,31,53,.20) !important;
        overflow: visible !important;
        z-index: 1030;
    }

    .main-header-navbar:after {
        content: "";
        position: absolute;
        bottom: 0;
        right: 0;
        width: 130px;
        height: 2px;
        background: linear-gradient(90deg, transparent, var(--erp-h-red));
        pointer-events: none;
    }

    .main-header-navbar .navbar-wrapper,
    .main-header-navbar .navbar-container,
    .main-header-navbar .navbar-collapse {
        height: 74px !important;
        min-height: 74px !important;
    }

    .main-header-navbar .navbar-container {
        padding: 0 25px !important;
    }

    .main-header-navbar .navbar-nav {
        height: 74px;
        align-items: center;
    }

    /* ================= NOTIFICATION ICONS ================= */

    .main-header-navbar .dropdown-notification {
        margin: 0 5px !important;
    }

    .main-header-navbar .dropdown-notification > .nav-link-label {
        position: relative !important;
        width: 46px !important;
        height: 46px !important;
        min-width: 46px;
        padding: 0 !important;
        display: flex !important;
        align-items: center;
        justify-content: center;
        border-radius: 14px;
        background: rgba(255,255,255,.065);
        border: 1px solid rgba(255,255,255,.09);
        transition: all .25s ease;
        overflow: visible !important;
    }

    /* Icon - مستقل از Badge */
    .main-header-navbar .dropdown-notification > .nav-link-label > i {
        position: relative;
        display: block;
        font-size: 22px !important;
        line-height: 1;
        color: #e8f0fa !important;
        transition: all .25s ease;
        z-index: 1;
    }

    .main-header-navbar .dropdown-notification > .nav-link-label:hover {
        background: rgba(255,255,255,.14);
        border-color: rgba(255,255,255,.20);
        transform: translateY(-2px);
        box-shadow: 0 7px 17px rgba(0,0,0,.15);
    }

    .main-header-navbar .dropdown-notification > .nav-link-label:hover > i {
        color: #fff !important;
        transform: scale(1.08);
    }

    /* ================= BADGE FIX ================= */

    /* Reset template positioning */
    .main-header-navbar .dropdown-notification > .nav-link-label > .badge {
        position: absolute !important;
        top: -5px !important;
        right: -5px !important;
        left: auto !important;
        bottom: auto !important;

        width: auto !important;
        min-width: 21px !important;
        height: 21px !important;

        padding: 0 5px !important;
        margin: 0 !important;

        display: flex !important;
        align-items: center;
        justify-content: center;

        border-radius: 20px !important;
        border: 2px solid #142b49 !important;

        font-size: 10px !important;
        font-weight: 800 !important;
        line-height: 1 !important;

        z-index: 5 !important;
        box-shadow: 0 2px 7px rgba(0,0,0,.22);
        white-space: nowrap;
        transform: none !important;
    }

    .main-header-navbar .dropdown-notification .badge-danger {
        background: linear-gradient(135deg,#ff6d7d,#d83b51) !important;
        color: #fff !important;
    }

    .main-header-navbar .dropdown-notification .badge-primary {
        background: linear-gradient(135deg,#50a2f5,#2873c5) !important;
        color: #fff !important;
    }

    /* ================= USER PROFILE ================= */

    .main-header-navbar .dropdown-user {
        margin-right: 17px;
        padding-right: 17px;
        border-right: 1px solid rgba(255,255,255,.12);
    }

    .main-header-navbar .dropdown-user-link {
        display: flex !important;
        align-items: center;
        gap: 12px;
        padding: 7px 11px !important;
        border-radius: 14px;
        background: rgba(255,255,255,.045);
        border: 1px solid transparent;
        transition: all .25s ease;
    }

    .main-header-navbar .dropdown-user-link:hover {
        background: rgba(255,255,255,.105);
        border-color: rgba(255,255,255,.09);
    }

    .main-header-navbar .user-nav {
        text-align: right;
        line-height: 1.8;
    }

    .main-header-navbar .user-name {
        display: block;
        color: #fff !important;
        font-size: 13px;
        font-weight: 700;
    }

    .main-header-navbar .user-status {
        display: block;
        color: #a9bad0 !important;
        font-size: 10px;
    }

    .main-header-navbar #userImageRound {
        width: 43px !important;
        height: 43px !important;
        object-fit: cover;
        border-radius: 50%;
        border: 2px solid rgba(255,255,255,.85);
        padding: 2px;
        background: linear-gradient(135deg,#ed5365,#f3a0a9);
        box-shadow: 0 0 0 3px rgba(255,255,255,.07);
        transition: all .25s ease;
    }

    .main-header-navbar .dropdown-user-link:hover #userImageRound {
        border-color: #ff8290;
        transform: scale(1.04);
    }

    /* ================= DROPDOWN MENUS ================= */

    .main-header-navbar .dropdown-menu {
        margin-top: 12px;
        padding: 8px;
        border: 1px solid #e8edf4;
        border-radius: 14px;
        background: #fff;
        box-shadow: 0 15px 40px rgba(15,35,60,.17);
        overflow: hidden;
    }

    .main-header-navbar .dropdown-menu .dropdown-item {
        display: flex;
        align-items: center;
        gap: 7px;
        min-height: 40px;
        padding: 10px 12px;
        border-radius: 9px;
        color: #344860;
        font-size: 12px;
        font-weight: 600;
        transition: all .2s ease;
    }

    .main-header-navbar .dropdown-menu .dropdown-item i {
        font-size: 18px;
        color: #7189a3;
    }

    .main-header-navbar .dropdown-menu .dropdown-item:hover {
        background: #edf3fa;
        color: #142b49;
        padding-right: 17px;
    }

    .main-header-navbar .dropdown-menu .dropdown-item[href="/logout"]:hover {
        background: #fff0f2;
        color: #d94355;
    }

    .main-header-navbar .dropdown-menu .dropdown-item[href="/logout"]:hover i {
        color: #d94355;
    }

    .main-header-navbar .dropdown-divider {
        border-color: #edf0f5;
        margin: 6px 5px;
    }

    /* ================= NOTIFICATION DROPDOWN ================= */

    .main-header-navbar .dropdown-menu-media {
        width: 360px;
        max-width: calc(100vw - 20px);
        padding: 0;
        border-radius: 15px;
    }

    .main-header-navbar .dropdown-menu-header {
        background: #f5f8fc;
        border-bottom: 1px solid #e9eef5;
    }

    .main-header-navbar .dropdown-menu-header .dropdown-header {
        padding: 14px 16px !important;
    }

    .main-header-navbar .notification-title {
        color: #142b49;
        font-size: 13px;
        font-weight: 800;
    }

    .main-header-navbar .dropdown-menu-footer {
        background: #f7f9fc;
        border-top: 1px solid #e9eef5;
    }

    .main-header-navbar .dropdown-menu-footer .dropdown-item {
        justify-content: center;
        color: #2874bd;
        font-size: 11px;
        font-weight: 700;
    }

    /* ================= MOBILE MENU ================= */

    .main-header-navbar .mobile-menu .nav-link {
        width: 43px;
        height: 43px;
        display: flex;
        align-items: center;
        justify-content: center;
        padding: 0;
        border-radius: 13px;
        background: rgba(255,255,255,.08);
        border: 1px solid rgba(255,255,255,.09);
    }

    .main-header-navbar .mobile-menu i {
        color: #fff;
        font-size: 23px;
    }

    /* ================= RESPONSIVE ================= */

    @media(max-width:767px) {
        .main-header-navbar,
        .main-header-navbar .navbar-wrapper,
        .main-header-navbar .navbar-container,
        .main-header-navbar .navbar-collapse,
        .main-header-navbar .navbar-nav {
            height: 64px !important;
            min-height: 64px !important;
        }

        .main-header-navbar .navbar-container {
            padding: 0 9px !important;
        }

        .main-header-navbar .dropdown-user {
            margin-right: 4px;
            padding-right: 5px;
        }

        .main-header-navbar .dropdown-user-link {
            padding: 5px !important;
        }

        .main-header-navbar #userImageRound {
            width: 37px !important;
            height: 37px !important;
        }

        .main-header-navbar .dropdown-notification > .nav-link-label {
            width: 39px !important;
            height: 39px !important;
            min-width: 39px;
            border-radius: 12px;
        }

        .main-header-navbar .dropdown-notification {
            margin: 0 2px !important;
        }

        .main-header-navbar .dropdown-menu-media {
            width: 320px;
        }
    }

</style>
<body
        class="vertical-layout vertical-menu-modern boxicon-layout no-card-shadow 2-columns  navbar-sticky fixed-footer"
        data-open="click" data-menu="vertical-menu-modern" data-col="2-columns" data-layout="semi-dark-layout">

<nav class="header-navbar main-header-navbar navbar-expand-lg navbar navbar-with-menu fixed-top ">
    <div class="navbar-wrapper">
        <div class="navbar-container content">
            <div class="navbar-collapse" id="navbar-mobile">
                <div class="mr-auto float-left bookmark-wrapper d-flex align-items-center">
                    <ul class="nav navbar-nav">
                        <li class="nav-item mobile-menu d-xl-none mr-auto"><a
                                    class="nav-link nav-menu-main menu-toggle hidden-xs" href="#"><i
                                        class="ficon bx bx-menu"></i></a>
                        </li>
                    </ul>
                </div>
                <ul class="nav navbar-nav float-right">
                    <li class="dropdown dropdown-notification nav-item">
                        <a class="nav-link nav-link-label" href="#" data-toggle="dropdown"><i
                                    class="ficon bx bx-check-shield bell-notify"></i>
                            <span class="badge badge-pill badge-danger badge-up reminderNotificationAlarm">0</span>
                        </a>
                        <ul class="dropdown-menu dropdown-menu-media">
                            <li class="dropdown-menu-header">
                                <div class="dropdown-header px-1 py-75 d-flex justify-content-between">
                                    <span class="notification-title"><b class="reminderNotificationAlarm"></b> اعلان جدید</span>
                                </div>
                            </li>
                            <li class="scrollable-container media-list ps" id="reminderListShow"
                                style="height: 400px;overflow-y: auto"></li>
                            <li class="dropdown-menu-footer">
                                <a class="dropdown-item p-50 text-primary justify-content-center">خواندن همه اعلان
                                    ها</a>
                            </li>
                        </ul>
                    </li>

                    <li class="dropdown dropdown-notification nav-item">
                        <a class="nav-link nav-link-label" href="#" data-toggle="dropdown"><i
                                    class="ficon bx bx-bell bell-notify"></i>
                            <span class="badge badge-pill badge-primary badge-up showNotificationCount">0</span></a>
                        <ul class="dropdown-menu dropdown-menu-media">
                            {*                            <li class="scrollable-container media-list ps">*}
                            {*                                <div class="d-flex justify-content-between cursor-pointer border">*}
                            {*                                    <div class="media d-flex align-items-center py-0">*}
                            {*                                        <div class="media-left pr-0"><img class="mr-1"*}
                            {*                                                                          src="/public/images/icon/pdf.png"*}
                            {*                                                                          alt="avatar" height="39" width="39"></div>*}
                            {*                                        <div class="media-body">*}
                            {*                                            <h6 class="media-heading"><span*}
                            {*                                                        class="text-bold-500">به روز رسانی آماده است</span></h6><small*}
                            {*                                                    class="notification-text">لورم ایپسوم متن ساختگی با تولید*}
                            {*                                                سادگی</small>*}
                            {*                                        </div>*}
                            {*                                        <div class="media-right pl-0">*}
                            {*                                            <div class="row border-left text-center">*}
                            {*                                                <div class="col-12 px-50 py-50 border-bottom">*}
                            {*                                                    <h6 class="media-heading text-bold-500 mb-0">به‌روزرسانی</h6>*}
                            {*                                                </div>*}
                            {*                                                <div class="col-12 px-50 py-50">*}
                            {*                                                    <h6 class="media-heading mb-0">بستن</h6>*}
                            {*                                                </div>*}
                            {*                                            </div>*}
                            {*                                        </div>*}
                            {*                                    </div>*}
                            {*                                </div>*}
                            {*                                <hr>*}
                            {*                                <div class="ps__rail-x" style="left: 0; bottom: 0;">*}
                            {*                                    <div class="ps__thumb-x" tabindex="0" style="left: 0; width: 0;"></div>*}
                            {*                                </div>*}
                            {*                                <div class="ps__rail-y" style="top: 0; left: -6px;">*}
                            {*                                    <div class="ps__thumb-y" tabindex="0" style="top: 0; height: 0;"></div>*}
                            {*                                </div>*}
                            {*                            </li>*}
                            <li class="dropdown-menu-footer"><a
                                        class="dropdown-item p-50 text-primary justify-content-center"
                                        href="javascript:void(0)">خواندن همه اعلان ها</a></li>
                        </ul>
                    </li>
                    <li class="dropdown dropdown-user nav-item">
                        <a class="dropdown-toggle nav-link dropdown-user-link" href="#" data-toggle="dropdown">
                            <div class="user-nav d-sm-flex d-none">
                                <span class="user-name">{((isset($smarty.session.userFullName)) ? $smarty.session.userFullName : '')}</span>
                                <span class="user-status text-muted">{((isset($smarty.session.roleTitle)) ? $smarty.session.roleTitle : '')}</span>
                            </div>
                            <span>
                                <img class="round"
                                     id="userImageRound"
                                     src="{((isset($smarty.session.userId)) ? $userHelper->getUserImage($smarty.session.userId) : '')}"
                                     alt="avatar"
                                     height="40"
                                     width="40">
                            </span>
                        </a>
                        <div class="dropdown-menu pb-0">
                            <a class="dropdown-item" href="/Profile">
                                <i class="bx bx-user mr-50"></i>مشاهده پروفایل</a>
                            <div class="dropdown-divider mb-0"></div>
                            <a class="dropdown-item" href="/logout"><i
                                        class="bx bx-power-off mr-50"></i> خروج</a>
                            <input type="hidden" value="{APP_URL}" id="APP_URL">
                            <input type="hidden"
                                   value="{((isset($smarty.session.userInfo['internalNumber'])) ? $smarty.session.userInfo['internalNumber'] : '')}"
                                   id="localTelephoneUser">
                            <input type="hidden"
                                   value="{((isset($smarty.session.permission)) ? $smarty.session.permission : '')}"
                                   id="roleTitleUserLogin">
                        </div>
                    </li>
                </ul>
            </div>
        </div>
    </div>
</nav>
<input type="hidden" id="userLogInId" value="{((isset($smarty.session.userId)) ? $smarty.session.userId : '')}">


