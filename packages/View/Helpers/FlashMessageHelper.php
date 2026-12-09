<?php
namespace Packages\View\Helpers;

class FlashMessageHelper
{
    public function formCallBack(): string
    {
        if (isset($_COOKIE['successMessage'])) {
            return $this->render(
                'success',
                'bx-check-double',
                'عملیات با موفقیت انجام شد',
                $_COOKIE['successMessage']
            );
        }

        if (isset($_COOKIE['failedMessage'])) {
            return $this->render(
                'danger',
                'bx-error',
                'عملیات با خطا مواجه شد',
                $_COOKIE['failedMessage']
            );
        }

        return '';
    }

    private function render(
        string $type,
        string $icon,
        string $title,
        string $message
    ): string {
        $message = htmlspecialchars(
            (string) $message,
            ENT_QUOTES | ENT_SUBSTITUTE,
            'UTF-8'
        );
        return '
            <div class="erp-flash erp-flash--' . $type . '" role="alert">
                <div class="erp-flash__icon">
                    <i class="bx ' . $icon . '"></i>
                </div>
                <div class="erp-flash__body">
                    <div class="erp-flash__heading">
                        <span class="erp-flash__title">' . $title . '</span>
                        <span class="erp-flash__badge">
                            ' . ($type === 'success' ? 'موفقیت' : 'خطا') . '
                        </span>
                    </div>

                    <div class="erp-flash__message">
                        ' . $message . '
                    </div>
                </div>

                <button type="button"
                        class="erp-flash__close"
                        data-dismiss="alert"
                        aria-label="بستن پیام">
                    <i class="bx bx-x"></i>
                </button>

                <div class="erp-flash__progress"></div>

            </div>
        ';
    }
}
