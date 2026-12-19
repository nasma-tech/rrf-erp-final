<?php
use App\Controllers\salesTeam\salesTeam;
use Packages\DataVisibility\DataVisibility;
if (!function_exists('dataVisibility')) {
    function dataVisibility(): DataVisibility
    {
        $team = new salesTeam();
        return new DataVisibility(
            function (int $userId) use ($team) {
                return $team->getUserSaleTeamChildren(
                    userId: $userId,
                    teamId: null,
                    returnAdditionalData: false
                );
            }
        );
    }
}
