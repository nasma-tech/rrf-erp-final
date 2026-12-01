{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}
<style>

    /* =====================================================
       ERP PROFILE - PREMIUM DESIGN SYSTEM
       Navy / White / Red Accent
    ===================================================== */

    .erp-profile-page {
        --ep-navy: #142B49;
        --ep-navy-2: #1D3D62;
        --ep-navy-3: #294D75;
        --ep-red: #D94B50;
        --ep-text: #27374D;
        --ep-muted: #8290A3;
        --ep-border: #E9EDF3;
        --ep-surface: #FFFFFF;
        --ep-soft: #F5F7FA;
        --ep-green: #269B73;
    }

    /* =========================================
       PROFILE HEADER
    ========================================= */

    .erp-profile-header-card {
        border: 0;
        border-radius: 15px;
        overflow: hidden;
        background: var(--ep-surface);
        box-shadow: 0 5px 25px rgba(20,43,73,.07) !important;
        position: relative;
    }

    .erp-profile-header-card:before {
        content: "";
        position: absolute;
        top: 0;
        right: 0;
        left: 0;
        height: 5px;
        background: linear-gradient(
                90deg,
                var(--ep-red) 0%,
                #E77C79 25%,
                var(--ep-navy) 25%,
                var(--ep-navy-3) 100%
        );
    }

    .erp-profile-header-card .card-body {
        padding: 30px;
    }

    .erp-profile-header {
        display: flex;
        align-items: center;
        gap: 25px;
        position: relative;
    }

    /* Avatar */

    .erp-profile-avatar {
        width: 116px;
        height: 116px;
        flex-shrink: 0;
        position: relative;
        padding: 5px;
        border-radius: 18px;
        background: linear-gradient(
                145deg,
                #D94B50,
                #F1B2A9 45%,
                #203D60
        );
        box-shadow: 0 7px 20px rgba(20,43,73,.15);
    }

    .erp-profile-avatar img {
        width: 100%;
        height: 100%;
        display: block;
        object-fit: cover;
        border-radius: 14px;
        border: 3px solid #fff;
    }

    .erp-profile-online {
        position: absolute;
        bottom: 1px;
        right: 1px;
        width: 19px;
        height: 19px;
        background: #27B47E;
        border: 4px solid #fff;
        border-radius: 50%;
        box-shadow: 0 2px 6px rgba(39,180,126,.25);
    }

    /* Profile Main */

    .erp-profile-main {
        flex: 1;
        min-width: 0;
    }

    .erp-profile-name-row {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 15px;
    }

    .erp-profile-name-row h4 {
        color: var(--ep-navy);
        font-size: 21px;
        font-weight: 800;
        letter-spacing: -.4px;
        margin-bottom: 10px;
    }

    .erp-profile-role {
        display: inline-flex;
        align-items: center;
        gap: 6px;
        background: #F0F3F8;
        color: #526984;
        padding: 6px 11px;
        border-radius: 6px;
        font-size: 11px;
        font-weight: 600;
    }

    .erp-profile-role i {
        color: var(--ep-navy);
        font-size: 15px;
    }

    .erp-profile-description {
        font-size: 12px;
        line-height: 2;
        color: #8793A4;
        margin: 15px 0 13px;
    }

    .erp-profile-status {
        display: inline-flex;
        align-items: center;
        gap: 7px;
        background: #EAF7F1;
        color: #24976E;
        padding: 7px 13px;
        border-radius: 30px;
        font-size: 11px;
        font-weight: 700;
        border: 1px solid #D7F0E5;
    }

    .erp-profile-status i {
        font-size: 8px;
    }

    .erp-profile-meta {
        display: flex;
        flex-wrap: wrap;
        gap: 22px;
    }

    .erp-profile-meta span {
        display: inline-flex;
        align-items: center;
        gap: 6px;
        color: #7E8C9F;
        font-size: 11px;
    }

    .erp-profile-meta i {
        color: var(--ep-navy-2);
        font-size: 16px;
    }

    /* Header Button */

    .erp-profile-actions {
        align-self: flex-start;
    }

    .erp-profile-edit-btn {
        display: inline-flex;
        align-items: center;
        gap: 7px;
        background: var(--ep-navy);
        color: #fff;
        padding: 11px 18px;
        border-radius: 8px;
        font-size: 12px;
        font-weight: 600;
        border: 1px solid var(--ep-navy);
        box-shadow: 0 4px 12px rgba(20,43,73,.13);
        transition: all .25s ease;
    }

    .erp-profile-edit-btn:hover {
        background: var(--ep-red);
        border-color: var(--ep-red);
        color: #fff;
        transform: translateY(-2px);
        box-shadow: 0 7px 16px rgba(217,75,80,.22);
    }

    .erp-profile-edit-btn i {
        font-size: 17px;
    }

    /* =========================================
       CONTENT CARDS
    ========================================= */

    .erp-profile-content {
        margin-top: 7px;
    }

    .erp-profile-card {
        background: var(--ep-surface);
        border: 1px solid var(--ep-border);
        border-radius: 13px;
        overflow: hidden;
        margin-bottom: 19px;
        box-shadow: 0 4px 18px rgba(20,43,73,.045) !important;
        transition: transform .25s ease, box-shadow .25s ease;
    }

    .erp-profile-card:hover {
        transform: translateY(-3px);
        box-shadow: 0 9px 25px rgba(20,43,73,.085) !important;
    }

    .erp-profile-card .card-body {
        padding: 24px;
    }

    /* Card Header */

    .erp-profile-card-header {
        display: flex;
        align-items: center;
        gap: 13px;
        position: relative;
        padding-bottom: 18px;
        margin-bottom: 22px;
        border-bottom: 1px solid var(--ep-border);
    }

    .erp-profile-card-header:after {
        content: "";
        position: absolute;
        bottom: -1px;
        right: 0;
        width: 48px;
        height: 3px;
        border-radius: 5px;
        background: var(--ep-red);
    }

    .erp-profile-card-icon {
        width: 43px;
        height: 43px;
        border-radius: 11px;
        background: linear-gradient(145deg,#F0F3F8,#E8EDF5);
        color: var(--ep-navy);
        display: flex;
        align-items: center;
        justify-content: center;
        box-shadow: inset 0 0 0 1px rgba(20,43,73,.035);
    }

    .erp-profile-card-icon i {
        font-size: 22px;
    }

    .erp-profile-card-header h5 {
        color: var(--ep-navy);
        font-size: 14px;
        font-weight: 800;
        margin: 0 0 5px;
    }

    .erp-profile-card-header small {
        font-size: 10px;
        color: #98A3B1;
    }

    /* =========================================
       PERSONAL INFORMATION
    ========================================= */

    .erp-profile-info-list {
        display: flex;
        flex-direction: column;
        gap: 10px;
    }

    .erp-profile-info-item {
        display: flex;
        align-items: center;
        gap: 13px;
        padding: 12px 11px;
        border: 1px solid transparent;
        border-radius: 10px;
        transition: all .2s ease;
    }

    .erp-profile-info-item:hover {
        background: #F7F9FC;
        border-color: #E9EEF5;
        transform: translateX(-3px);
    }

    .erp-profile-info-icon {
        width: 41px;
        height: 41px;
        flex-shrink: 0;
        border-radius: 10px;
        display: flex;
        align-items: center;
        justify-content: center;
        background: #EEF2F8;
        color: var(--ep-navy);
        transition: all .2s ease;
    }

    .erp-profile-info-item:hover .erp-profile-info-icon {
        background: var(--ep-navy);
        color: #fff;
    }

    .erp-profile-info-icon i {
        font-size: 19px;
    }

    .erp-profile-info-text {
        display: flex;
        flex-direction: column;
        gap: 6px;
        min-width: 0;
    }

    .erp-profile-info-text small {
        font-size: 10px;
        color: #98A3B1;
    }

    .erp-profile-info-text strong {
        color: var(--ep-text);
        font-size: 12px;
        font-weight: 700;
        overflow-wrap: anywhere;
    }

    /* =========================================
       ORGANIZATION INFORMATION
    ========================================= */

    .erp-profile-org-grid {
        row-gap: 17px;
    }

    .erp-profile-field {
        position: relative;
        height: 100%;
        min-height: 75px;
        display: flex;
        flex-direction: column;
        justify-content: center;
        gap: 9px;
        padding: 13px 15px;
        border-radius: 9px;
        border: 1px solid #EDF0F5;
        background: #FAFBFD;
        transition: all .2s ease;
    }

    .erp-profile-field:hover {
        border-color: #D8E0EB;
        background: #F4F7FB;
    }

    .erp-profile-field small {
        font-size: 10px;
        color: #8D9AAB;
    }

    .erp-profile-field strong {
        color: var(--ep-navy);
        font-size: 12px;
        font-weight: 700;
    }

    .erp-profile-account-status {
        color: #269B73 !important;
    }

    .erp-profile-account-status i {
        font-size: 15px;
        vertical-align: middle;
        margin-left: 4px;
    }

    /* =========================================
       BIOGRAPHY
    ========================================= */

    .erp-profile-bio-card {
        border-right: 3px solid var(--ep-navy);
    }

    .erp-profile-bio-card .erp-profile-card-header:after {
        background: var(--ep-red);
    }

    .erp-profile-bio {
        color: #68778B;
        font-size: 12px;
        line-height: 2.4;
        text-align: justify;
        padding: 2px 3px;
        margin: 0;
    }

    /* =========================================
       RESPONSIVE
    ========================================= */

    @media (max-width: 991px) {
        .erp-profile-header-card .card-body {
            padding: 23px;
        }

        .erp-profile-header {
            flex-wrap: wrap;
        }

        .erp-profile-actions {
            margin-right: auto;
        }
    }

    @media (max-width: 767px) {
        .erp-profile-header-card .card-body {
            padding: 19px;
        }

        .erp-profile-header {
            gap: 15px;
        }

        .erp-profile-avatar {
            width: 82px;
            height: 82px;
            border-radius: 13px;
        }

        .erp-profile-avatar img {
            border-radius: 10px;
        }

        .erp-profile-name-row h4 {
            font-size: 16px;
        }

        .erp-profile-description {
            margin: 12px 0;
        }

        .erp-profile-actions {
            width: 100%;
            margin: 5px 0 0;
        }

        .erp-profile-edit-btn {
            width: 100%;
            justify-content: center;
        }

        .erp-profile-meta {
            gap: 12px;
        }

        .erp-profile-card .card-body {
            padding: 18px;
        }

        .erp-profile-card-header {
            margin-bottom: 17px;
        }

        .erp-profile-field {
            min-height: 70px;
            padding: 11px;
        }

        .erp-profile-card:hover {
            transform: none;
        }
    }

    @media (max-width: 380px) {
        .erp-profile-name-row {
            flex-wrap: wrap;
        }

        .erp-profile-status {
            padding: 5px 9px;
        }

        .erp-profile-meta {
            flex-direction: column;
            gap: 8px;
        }
    }
    .erp-profile-user-code {
        display: inline-flex;
        align-items: center;
        gap: 5px;
        margin-right: 7px;
        color: #8794A5;
        font-size: 11px;
    }

    .erp-profile-user-code i {
        font-size: 15px;
    }

</style>
<div class="app-content content erp-profile-page">
    <div class="content-wrapper">

        {* Profile Header *}
        <div class="card erp-profile-header-card">
            <div class="card-content">
                <div class="card-body">
                    <div class="erp-profile-header">

                        <div class="erp-profile-avatar">
                            <img src="{$userHelper->getUserImage()}"
                                 alt="User Profile">
                            <span class="erp-profile-online"></span>
                        </div>

                        <div class="erp-profile-main">
                            <div class="erp-profile-name-row">
                                <div>
                                    <h4>{$userHelper->getUserFullName()}</h4>
                                    <span class="erp-profile-role">
                                        <i class="bx bx-briefcase-alt-2"></i>
                                        کاربر سیستم
                                    </span>
                                    <span class="erp-profile-user-code">
                                        <i class="bx bx-id-card"></i>
                                            کد پرسنلی: 10245
                                    </span>
                                </div>

                                <span class="erp-profile-status">
                                    <i class="bx bxs-circle"></i>
                                    فعال
                                </span>
                            </div>

                            <p class="erp-profile-description">
                                اطلاعات حساب کاربری و مشخصات سازمانی شما
                                در این بخش قابل مشاهده و مدیریت است.
                            </p>

                            <div class="erp-profile-meta">
                                <span>
                                    <i class="bx bx-calendar"></i>
                                    عضو از ۱۰ مهر
                                </span>
                                <span>
                                    <i class="bx bx-map"></i>
                                    تهران
                                </span>
                            </div>
                        </div>

                        <div class="erp-profile-actions">
                            <button type="button"
                                    class="btn erp-profile-edit-btn">
                                <i class="bx bx-edit-alt"></i>
                                ویرایش پروفایل
                            </button>
                        </div>

                    </div>
                </div>
            </div>
        </div>

        {* Profile Content *}
        <div class="row erp-profile-content">

            {* Contact Information *}
            <div class="col-12 col-lg-5">
                <div class="card erp-profile-card">
                    <div class="card-content">
                        <div class="card-body">

                            <div class="erp-profile-card-header">
                                <div class="erp-profile-card-icon">
                                    <i class="bx bx-user"></i>
                                </div>
                                <div>
                                    <h5>اطلاعات شخصی</h5>
                                    <small>مشخصات و اطلاعات تماس</small>
                                </div>
                            </div>

                            <div class="erp-profile-info-list">

                                <div class="erp-profile-info-item">
                                    <div class="erp-profile-info-icon">
                                        <i class="bx bx-mobile-alt"></i>
                                    </div>
                                    <div class="erp-profile-info-text">
                                        <small>شماره موبایل</small>
                                        <strong class="ltr-text">09123456789</strong>
                                    </div>
                                </div>

                                <div class="erp-profile-info-item">
                                    <div class="erp-profile-info-icon">
                                        <i class="bx bx-phone"></i>
                                    </div>
                                    <div class="erp-profile-info-text">
                                        <small>شماره تلفن</small>
                                        <strong class="ltr-text">02112345678</strong>
                                    </div>
                                </div>

                                <div class="erp-profile-info-item">
                                    <div class="erp-profile-info-icon">
                                        <i class="bx bx-envelope"></i>
                                    </div>
                                    <div class="erp-profile-info-text">
                                        <small>پست الکترونیکی</small>
                                        <strong>user@example.com</strong>
                                    </div>
                                </div>

                                <div class="erp-profile-info-item">
                                    <div class="erp-profile-info-icon">
                                        <i class="bx bx-map-pin"></i>
                                    </div>
                                    <div class="erp-profile-info-text">
                                        <small>محل سکونت</small>
                                        <strong>تهران</strong>
                                    </div>
                                </div>

                            </div>

                        </div>
                    </div>
                </div>
            </div>

            {* Organization Information *}
            <div class="col-12 col-lg-7">
                <div class="card erp-profile-card">
                    <div class="card-content">
                        <div class="card-body">

                            <div class="erp-profile-card-header">
                                <div class="erp-profile-card-icon">
                                    <i class="bx bx-buildings"></i>
                                </div>
                                <div>
                                    <h5>اطلاعات سازمانی</h5>
                                    <small>مشخصات شغلی و ارتباطات سازمانی</small>
                                </div>
                            </div>

                            <div class="row erp-profile-org-grid">

                                <div class="col-6">
                                    <div class="erp-profile-field">
                                        <small>سمت سازمانی</small>
                                        <strong>کارشناس فروش</strong>
                                    </div>
                                </div>

                                <div class="col-6">
                                    <div class="erp-profile-field">
                                        <small>واحد سازمانی</small>
                                        <strong>واحد فروش</strong>
                                    </div>
                                </div>

                                <div class="col-6">
                                    <div class="erp-profile-field">
                                        <small>مدیر مستقیم</small>
                                        <strong>جان اسنو</strong>
                                    </div>
                                </div>

                                <div class="col-6">
                                    <div class="erp-profile-field">
                                        <small>معرف</small>
                                        <strong>تونی استارک</strong>
                                    </div>
                                </div>

                                <div class="col-6">
                                    <div class="erp-profile-field">
                                        <small>تاریخ عضویت</small>
                                        <strong>۱۰ مهر ۱۴۰۵</strong>
                                    </div>
                                </div>

                                <div class="col-6">
                                    <div class="erp-profile-field">
                                        <small>وضعیت حساب</small>
                                        <strong class="erp-profile-account-status">
                                            <i class="bx bxs-check-circle"></i>
                                            فعال
                                        </strong>
                                    </div>
                                </div>

                            </div>

                        </div>
                    </div>
                </div>

                {* Biography *}
                <div class="card erp-profile-card erp-profile-bio-card">
                    <div class="card-content">
                        <div class="card-body">

                            <div class="erp-profile-card-header">
                                <div class="erp-profile-card-icon">
                                    <i class="bx bx-detail"></i>
                                </div>
                                <div>
                                    <h5>درباره من</h5>
                                    <small>معرفی و توضیحات تکمیلی</small>
                                </div>
                            </div>

                            <p class="erp-profile-bio">
                                اطلاعات مربوط به معرفی کاربر و توضیحات تکمیلی
                                در این قسمت نمایش داده می‌شود. این بخش می‌تواند
                                شامل سوابق کاری، مهارت‌ها و سایر توضیحات باشد.
                            </p>

                        </div>
                    </div>
                </div>

            </div>
        </div>

    </div>
</div>

{include 'sections/footer.tpl'}
