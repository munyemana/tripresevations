<?php

function appLog($message, $context = []) {
    $logFile = __DIR__ . '/../logs/api.log';

    $date = date('Y-m-d H:i:s');
    $contextStr = !empty($context) ? json_encode($context, JSON_UNESCAPED_UNICODE) : '';

    $logLine = "[$date] $message $contextStr" . PHP_EOL;

    file_put_contents($logFile, $logLine, FILE_APPEND | LOCK_EX);
}
