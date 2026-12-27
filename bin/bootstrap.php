<?php

$root = dirname(__DIR__);

$_SERVER['DOCUMENT_ROOT'] = $root;
$_SERVER['REQUEST_SCHEME'] = 'http';
$_SERVER['HTTP_HOST'] = 'localhost';

require_once $root . '/vendor/autoload.php';

$dotenv = Dotenv\Dotenv::createImmutable($root);
$dotenv->load();

require_once $root . '/packages/Database/Eloquent.php';
require_once $root . '/packages/Starter.php';