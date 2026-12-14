<?php

namespace Packages\Helpers;

use App\Models\MenuModel\MenuModel;

class ButtonHelper
{
    public function actionButtons($params): string
    {
        return '<div>' .
            $this->deleteButton($params) . $this->editButton($params) . $this->viewButton($params) .
            '</div>';
    }

    public function refreshAndAddButton($name): string
    {
        return $this->addButton($name) . $this->refreshBtn();
    }


    public function refreshAndBackButton(int $size = 1): string
    {
        return '<div class="header-action-buttons">'
            . $this->backBtn($size)
            . $this->refreshBtn($size)
            . '</div>';
    }

    public function addButton($name): string
    {
        $menuId = $this->getCurrentMenuId();
        if (PermissionHelper::can('create', $menuId)) {
            return '<a href="addIndex" style="cursor: pointer;" class="badge badge-primary text-white addIndexButton">
                افزودن ' . htmlspecialchars($name) . ' جدید
            </a>';
        }
        return '';
    }

    public function refreshBtn(int $size = 1): string
    {
        return match ($size) {
            1 => '<a dir="rtl" class="badge badge-secondary text-white" id="refreshBtn" style="float: left;margin-right: 5px;margin-left: 5px;cursor: pointer"> تازه سازی صفحه </a>',
            2 => '<a dir="rtl" class="btn btn-sm btn-secondary text-white" id="refreshBtn" style="float: left;margin-right: 5px;margin-left: 5px;cursor: pointer"><i class="bx bx-repost"></i> تازه سازی صفحه</a>',
            default => ''
        };
    }

    public function backBtn(int $size = 1): string
    {
        return match ($size) {
            1 => '<a dir="rtl" class="badge badge-warning text-white" id="backBtn" style="float: left;cursor: pointer"> بازگشت</a>',
            2 => '<a dir="rtl" class="btn btn-sm btn-warning text-white" id="backBtn" style="float: left;cursor: pointer"><i class="bx bx-undo"></i> بازگشت</a>',
            default => ''
        };
    }

    public function refreshAndBackBtn(): string
    {
        return $this->backBtn() . $this->refreshBtn();
    }

    //edit button
    public function editButton($params): string
    {
        $menuId = $this->getCurrentMenuId();
        if (PermissionHelper::can('edit', $menuId)) {
            return '<a href="editIndex/' . $params . '" class="badge badge-warning badge-icon text-white"><i class="bx bxs-edit-alt" style="font-size: 14px"></i></a>';
        }
        return '';
    }

    //delete button
    public function deleteButton($params): string
    {
        $menuId = $this->getCurrentMenuId();
        if (PermissionHelper::can('delete', $menuId)) {
            return '<a href="deleteIndex/' . $params . '" data-id="' . $params . '" class="badge badge-danger badge-icon deleteButton" style="margin-right: 2px"><i class="bx bxs-trash-alt" style="font-size: 14px"></i></a>';
        }
        return '';
    }

    //view button
    public function viewButton($params): string
    {
        $menuId = $this->getCurrentMenuId();
        if (PermissionHelper::can('view', $menuId)) {
            return '<a href="viewIndex/' . $params . '" class="badge badge-info badge-icon text-white" style="margin-right: 2px"><i class="bx bx-show-alt" style="font-size: 14px"></i></a>';
        }
        return '';
    }

    //get id from current url
    private function getCurrentMenuId(): int
    {
        $path = explode('/', trim($_SERVER['REQUEST_URI'], '/'))[0] ?? '';
        $menu = MenuModel::query()->where('menu_english_name', '=', "$path")->first();
        return (int)$menu?->id;
    }


    //new

    public function createButton(): string
    {
        return "<a type='button' class='erp-btn-add'>
                <i class='bx bx-plus'></i>
                <span>افزودن</span>
            </a>";
    }

    public function backButton(): string
    {
        return "<button type='button' class='erp-btn-back'>
                <i class='bx bx-left-arrow-alt'></i>
                <span>بازگشت</span>
            </button>";
    }

    public function refreshButton(): string
    {
        return "<button type='button' class='erp-btn-reload'>
                <i class='bx bx-revision'></i>
                <span>بارگذاری مجدد</span>
            </button>";
    }

    public function createAndBackButton(): string
    {
        return $this->backButton().' '. $this->refreshButton().' '.$this->createButton();
    }

    public function refreshAndBackButtonn(): string
    {
        return $this->backButton().' '. $this->refreshButton();
    }

    public function mainButton(): string
    {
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

                {$this->updateButton()}
                {$this->showButton()}
                <div class='erp-action-divider'></div>
                {$this->distroyButton()}

            </div>
        </div>
    ";
    }

    public function updateButton(): string
    {
        return "
        <a class='dropdown-item action-edit' href='#'>
            <i class='bx bx-edit-alt'></i>
            <span>ویرایش</span>
        </a>
    ";
    }

    public function showButton(): string
    {
        return "
        <a class='dropdown-item action-show' href='#'>
            <i class='bx bx-show'></i>
            <span>مشاهده</span>
        </a>
    ";
    }

    public function distroyButton(): string
    {
        return "
        <a class='dropdown-item action-delete' href='#'>
            <i class='bx bx-trash'></i>
            <span>حذف</span>
        </a>
    ";
    }
}