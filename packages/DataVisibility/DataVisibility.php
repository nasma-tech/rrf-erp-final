<?php

namespace Packages\DataVisibility;

use App\Models\RoleDataScopesModel\RoleDataScopesModel;
use App\Models\UserDataScopesModel\UserDataScopesModel;
use Closure;

class DataVisibility
{

    private const string SCOPE_ALL = 'all';
    private const string SCOPE_OWN = 'own';
    private const string SCOPE_SUBORDINATES = 'subordinates';

    private int $userId;
    private int $roleId;

    private ?Closure $teamChildrenResolver;

    private array $scopeCache = [];
    private ?array $allowedUserIdsCache = null;

    public function __construct(?Closure $teamChildrenResolver = null)
    {
        $user = userObject();

        $this->userId = (int)($user->userId ?? 0);
        $this->roleId = (int)($user->roleId ?? -1);

        $this->teamChildrenResolver = $teamChildrenResolver;
    }

    /**
     * تنظیم تابع دریافت زیرمجموعه‌های کاربر
     */
    public function setTeamChildrenResolver(Closure $resolver): self
    {
        $this->teamChildrenResolver = $resolver;

        $this->allowedUserIdsCache = null;

        return $this;
    }

    /**
     * دریافت محدوده دسترسی کاربر برای یک ماژول
     */

    /**
     * دریافت محدوده دسترسی کاربر برای یک ماژول
     */
    public function getScope(string $moduleKey): string
    {
        // جلوگیری از ورودی خالی
        $moduleKey = trim($moduleKey);

        if ($moduleKey === '') {
            throw new \InvalidArgumentException('Module key cannot be empty.');
        }

        // استفاده از کش
        if (isset($this->scopeCache[$moduleKey])) {
            return $this->scopeCache[$moduleKey];
        }

        // Super Admin همیشه دسترسی کامل دارد.
        if ($this->roleId === 0) {
            return $this->scopeCache[$moduleKey] = self::SCOPE_ALL;
        }

        // ابتدا تنظیم اختصاصی کاربر بررسی می‌شود.
        $userScope = UserDataScopesModel::query()
            ->where('user_id', $this->userId)
            ->where('module_key', $moduleKey)
            ->value('scope');

        if ($this->isValidScope($userScope)) {
            return $this->scopeCache[$moduleKey] = $userScope;
        }

        // در صورت نبود تنظیم اختصاصی، تنظیم Role بررسی می‌شود.
        $roleScope = RoleDataScopesModel::query()
            ->where('role_id', $this->roleId)
            ->where('module_key', $moduleKey)
            ->value('scope');

        if ($this->isValidScope($roleScope)) {
            return $this->scopeCache[$moduleKey] = $roleScope;
        }

        // محدوده پیش‌فرض: خود کاربر و زیرمجموعه‌ها
        return $this->scopeCache[$moduleKey] = self::SCOPE_SUBORDINATES;
    }


    /**
     * اعمال محدوده مشاهده روی Query مربوط به Eloquent
     */

    /**
     * اعمال محدوده دسترسی روی Query مربوط به Eloquent
     */
    public function apply(
        $query,
        string $moduleKey,
        string $ownerColumn
    ) {
        // اگر شناسه کاربر معتبر نباشد، هیچ اطلاعاتی نمایش داده نشود.
        if ($this->userId <= 0) {
            return $query->whereRaw('1 = 0');
        }

        // اعتبارسنجی نام ستون
        if (!$this->isValidColumn($ownerColumn)) {
            throw new \InvalidArgumentException(
                "Invalid owner column: {$ownerColumn}"
            );
        }

        // دریافت سطح دسترسی
        $scope = $this->getScope($moduleKey);

        // دسترسی کامل
        if ($scope === self::SCOPE_ALL) {
            return $query;
        }

        // فقط اطلاعات متعلق به خود کاربر
        if ($scope === self::SCOPE_OWN) {
            return $query->where($ownerColumn, '=', $this->userId);
        }

        // اطلاعات خود کاربر و زیرمجموعه‌ها
        if ($scope === self::SCOPE_SUBORDINATES) {
            $userIds = $this->getAllowedUserIds();

            return $query->whereIn($ownerColumn, $userIds);
        }

        // رفتار امن در صورت دریافت محدوده ناشناخته
        return $query->whereRaw('1 = 0');
    }


    /**
     * دریافت شناسه کاربر و تمام زیرمجموعه‌های او
     */
    public function getAllowedUserIds(): array
    {
        if ($this->allowedUserIdsCache !== null) {
            return $this->allowedUserIdsCache;
        }

        // خود کاربر همیشه در محدوده مجاز است.
        $userIds = [$this->userId];

        if ($this->teamChildrenResolver === null) {
            // رفتار امن در صورت تنظیم نشدن سرویس چارت
            return $this->allowedUserIdsCache = $userIds;
        }

        $teamData = ($this->teamChildrenResolver)($this->userId);

        if (!is_array($teamData)) {
            return $this->allowedUserIdsCache = $userIds;
        }

        foreach ($teamData as $teams) {

            if (!is_array($teams)) {
                continue;
            }

            foreach ($teams as $team) {

                if (
                    !is_array($team) ||
                    empty($team['children']) ||
                    !is_array($team['children'])
                ) {
                    continue;
                }

                foreach ($team['children'] as $child) {

                    if (!isset($child['userId'])) {
                        continue;
                    }

                    $childUserId = (int)$child['userId'];

                    if ($childUserId > 0) {
                        $userIds[] = $childUserId;
                    }
                }
            }
        }

        $userIds = array_values(array_unique($userIds));

        return $this->allowedUserIdsCache = $userIds;
    }

    /**
     * اعتبارسنجی محدوده دسترسی
     */
    private function isValidScope(?string $scope): bool
    {
        return in_array(
            $scope,
            [
                self::SCOPE_ALL,
                self::SCOPE_OWN,
                self::SCOPE_SUBORDINATES,
            ],
            true
        );
    }

    /**
     * اعتبارسنجی نام ستون
     */
    private function isValidColumn(string $column): bool
    {
        return (bool)preg_match(
            '/^[a-zA-Z_][a-zA-Z0-9_]*(\.[a-zA-Z_][a-zA-Z0-9_]*)?$/',
            $column
        );
    }
}