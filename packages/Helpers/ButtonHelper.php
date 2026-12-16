<?php

namespace Packages\Helpers;

use App\Models\MenuModel\MenuModel;

class ButtonHelper
{

    protected array $crudAccess = [
        'edit',
        'view',
        'delete',
    ];

    //get id from current url
    private function getCurrentMenuId(): int
    {
        $path = explode('/', trim($_SERVER['REQUEST_URI'], '/'))[0] ?? '';
        $menu = MenuModel::query()->where('menu_english_name', '=', "$path")->first();
        return (int)$menu?->id;
    }

    public function createButton(string $label = 'افزودن', string $link = 'addIndex'): ?string
    {
        $menuId = $this->getCurrentMenuId();
        if (PermissionHelper::can('create', $menuId)) {
            return "<a type='button' href='$link' class='erp-btn-add'>
                    <i class='bx bx-plus'></i>
                    <span>$label</span>
                </a>";
        }
        return null;
    }

    public function backButton(): string
    {
        return "<button type='button' onclick='history.back()' class='erp-btn-back'>
                    <i class='bx bx-left-arrow-alt'></i>
                    <span>بازگشت</span>
                </button>";
    }

    public function reloadButton(): string
    {
        return "<button type='button' onclick='window.location.reload()' class='erp-btn-reload'>
                <i class='bx bx-revision'></i>
                <span>بارگذاری مجدد</span>
            </button>";
    }

    public function createAndBackButton(): string
    {
        return $this->backButton() . ' ' . $this->reloadButton() . ' ' . $this->createButton();
    }

    public function reloadAndBackButton(): string
    {
        return $this->backButton() . ' ' . $this->reloadButton();
    }

    public function customMainButton(int $id, array $customButtons = []): string
    {
        $customHtml = implode('', $customButtons);
        return "
        <div class='dropdown erp-action-menu' dir='rtl'>
            <button type='button'
                class='erp-action-trigger'
                data-toggle='dropdown'
                aria-haspopup='true'
                aria-expanded='false'
                aria-label='عملیات'>
                <i class='bx bx-dots-vertical-rounded'></i>
            </button>
            <div class='dropdown-menu dropdown-menu-right erp-action-dropdown'>
                {$customHtml}
            </div>
        </div>
    ";
    }

    public function mainButton(int $id, array $customButtons = []): ?string
    {
        $menuId = $this->getCurrentMenuId();
        $countCrud = 0;
        foreach ($this->crudAccess as $row) {
            if (PermissionHelper::can($row, $menuId)) {
                $countCrud++;
            }
        }
        $disabled = (($countCrud == 0)?'disabled':'');
        $customHtml = !empty($customButtons) ? "<div class='erp-action-divider'></div>" . implode('', $customButtons) : "";
        return "
                <div class='dropdown erp-action-menu' dir='rtl'>
                    <button type='button'
                        $disabled
                        class='erp-action-trigger'
                        data-toggle='dropdown'
                        aria-haspopup='true'
                        aria-expanded='false'
                        aria-label='عملیات'>
                    <i class='bx bx-dots-vertical-rounded'></i>
                </button>
                    <div class='dropdown-menu dropdown-menu-right erp-action-dropdown'>
                {$this->updateButton($id)}
                {$this->showButton($id)}
                {$customHtml}
                <div class='erp-action-divider'></div>
                {$this->distroyButton($id)}
            </div>
                </div>";
    }

    public function customButton(string $label, string $bxIcon = '', string $link = '', string $id = '', string $calss = '', array $data = []): string
    {
        $attributes = '';
        foreach ($data as $key => $value) {
            $attributes .= htmlspecialchars($key, ENT_QUOTES, 'UTF-8')
                . '="'
                . htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8')
                . '" ';
        }
        return "
        <a class='dropdown-item $calss'
           id='{$id}'
           href='{$link}'
           {$attributes}>
            <i class='bx {$bxIcon}'></i>
            <span>{$label}</span>
        </a>
    ";
    }

    public function updateButton($id): ?string
    {
        $menuId = $this->getCurrentMenuId();
        if (PermissionHelper::can('edit', $menuId)) {
            return "
                <a class='dropdown-item action-edit' href='editIndex/{$id}'>
                    <i class='bx bx-edit-alt'></i>
                    <span>ویرایش</span>
                </a>";
        }
        return null;
    }

    public function showButton($id): ?string
    {
        $menuId = $this->getCurrentMenuId();
        if (PermissionHelper::can('view', $menuId)) {
            return "
                <a class='dropdown-item action-show' href='deleteIndex/{$id}'>
                    <i class='bx bx-show'></i>
                    <span>مشاهده</span>
                </a>
            ";
        }
        return null;
    }

    public function distroyButton($id): ?string
    {
        $menuId = $this->getCurrentMenuId();
        if (PermissionHelper::can('delete', $menuId)) {
            return "
                <a class='dropdown-item action-delete' href='viewIndex/{$id}'>
                    <i class='bx bx-trash'></i>
                    <span>حذف</span>
                </a>";
        }
        return null;
    }
}