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
                    <li class="dropdown dropdown-notification nav-item erp-notification-dropdown">
                        <a class="nav-link nav-link-label"
                           href="javascript:void(0)"
                           data-toggle="dropdown">
                            <i class="ficon bx bx-bell bell-notify"></i>
                            <span class="badge badge-pill badge-primary badge-up showNotificationCount">{(isset($invoiceListNotification[$smarty.session.userId]))?count($invoiceListNotification[$smarty.session.userId]):0}</span>
                        </a>
                        <ul class="dropdown-menu dropdown-menu-media erp-notification-menu">

                            <!-- Header -->
                            <li class="dropdown-menu-header erp-notification-header">
                                <div class="d-flex justify-content-between align-items-center px-1 py-1">
                                    <div>
                                        <h6 class="mb-25">اعلان‌های سیستم</h6>
                                        <small>آخرین رویدادهای ERP</small>
                                    </div>
                                    <span class="erp-notification-count showNotificationCount">{(isset($invoiceListNotification[$smarty.session.userId]))?count($invoiceListNotification[$smarty.session.userId]):0} اعلان جدید</span>
                                </div>
                            </li>

                            <!-- Filter -->
                            <li class="erp-notification-filter">
                                <button type="button" class="active" data-filter="all">همه</button>
                                <button type="button" data-filter="unread">خوانده نشده</button>
                            </li>

                            <li class="scrollable-container media-list ps erp-notification-list"
                                id="notificationListShow">
                                {if isset($invoiceListNotification[$smarty.session.userId])}
                                    {foreach $invoiceListNotification[$smarty.session.userId] as $item}
                                        <div class="erp-notification-item unread">
                                            <div class="erp-notification-icon info">
                                                <i class="bx bx-file"></i>
                                            </div>
                                            <div class="erp-notification-detail">
                                                <div class="erp-notification-item-title">
                                                    {$item['title']}
                                                    <span class="erp-notification-dot"></span>
                                                </div>
                                                <p>{$item['description']}</p>
                                                <div class="erp-notification-item-footer">
                                                    <span><i class="bx bx-time-five"></i>{$item['timeAgo']}</span>
                                                    <a href="{$item['url']}">مشاهده <i
                                                                class="bx bx-chevron-left"></i></a>
                                                </div>

                                            </div>
                                        </div>
                                    {/foreach}
                                {/if}
                            </li>

                            <!-- Empty State -->
                            <li class="erp-notification-empty d-none">
                                <i class="bx bx-bell-off"></i>
                                <strong>اعلانی وجود ندارد</strong>
                                <span>اعلانی برای نمایش وجود ندارد.</span>
                            </li>

                            <!-- Footer -->
                            {*                            <li class="dropdown-menu-footer erp-notification-footer">*}
                            {*                                <a href="javascript:void(0)"*}
                            {*                                   id="readAllNotifications"*}
                            {*                                   class="dropdown-item">*}
                            {*                                    <i class="bx bx-check-double"></i>*}
                            {*                                    خواندن همه اعلان‌ها*}
                            {*                                </a>*}
                            {*                            </li>*}

                        </ul>
                    </li>
                    <li class="dropdown dropdown-notification nav-item">
                        <a class="nav-link nav-link-label" href="#" data-toggle="dropdown"><i
                                    class="ficon bx bx-bell bell-notify"></i>
                            <span class="badge badge-pill badge-primary badge-up showNotificationCount">0</span></a>
                        <ul class="dropdown-menu dropdown-menu-media">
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


