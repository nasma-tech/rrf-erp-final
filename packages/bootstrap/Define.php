<?php
//bootstrap required

use Packages\View\Helpers\FlashMessageHelper;

require_once __DIR__ . '/Errors.php';
require_once dirname(__DIR__) . '/DataVisibility/DataHelpers.php';

// define
define('APP_URL', $_SERVER['REQUEST_SCHEME'] . '://' . $_SERVER['HTTP_HOST']);
define('__SOURCE__', $_SERVER['DOCUMENT_ROOT'] . '/');


// shared objects
const view = new \Packages\View\View();
const validator = new \Packages\Validation\Validator();
const csrf = new \Packages\Security\Csrf();
const permissionHelper = new \Packages\Helpers\PermissionHelper();
const fileHelper = new \Packages\Helpers\FileHelper();
const userHelper = new \Packages\Helpers\UserHelper();

const dateTimeHelper = new \Packages\Helpers\DateTimeHelper();
const textNormalizer = new \Packages\Support\Text\TextNormalizer();
const persianTextNormalizer = new \Packages\Support\Text\PersianTextNormalizer();

const numberNormalizer = new \Packages\Support\Number\NumberNormalizer();

const numberToWord = new \Packages\Support\Number\NumberToWord();