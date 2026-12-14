{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}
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
