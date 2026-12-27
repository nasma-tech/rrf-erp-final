<?php

namespace Packages\ReportMail;

use DateTimeImmutable;
use DateTimeZone;
use Packages\MailService\MailService;
use Packages\MailService\MailTemplate;
use RuntimeException;
use Throwable;

class ReportMailScheduler
{
    public function __construct(
        private MailService  $mailService,
        private MailTemplate $mailTemplate,
        private string       $stateDirectory
    )
    {
    }

    public function run(array $jobs): array
    {
        if (!is_dir($this->stateDirectory) &&
            !mkdir($this->stateDirectory, 0700, true) &&
            !is_dir($this->stateDirectory)) {
            throw new RuntimeException('Cannot create report scheduler directory.');
        }

        $lock = fopen($this->stateDirectory . '/scheduler.lock', 'c');

        if (!$lock) {
            throw new RuntimeException('Cannot open scheduler lock.');
        }

        if (!flock($lock, LOCK_EX | LOCK_NB)) {
            fclose($lock);
            return ['scheduler' => 'locked'];
        }

        try {
            $results = [];

            foreach ($jobs as $key => $job) {
                try {
                    if (!preg_match('/^[a-zA-Z0-9_-]+$/D', $key)) {
                        throw new RuntimeException('Invalid report job key.');
                    }

                    if (!($job['enabled'] ?? false)) {
                        $results[$key] = 'disabled';
                        continue;
                    }

                    $now = new DateTimeImmutable(
                        'now',
                        new DateTimeZone($job['timezone'] ?? 'Asia/Tehran')
                    );

                    $times = $job['times'] ?? [$job['time'] ?? ''];
                    sort($times);

                    foreach ($times as $time) {
                        if (!preg_match('/^(?:[01]\d|2[0-3]):[0-5]\d$/D', $time)) {
                            throw new RuntimeException('Invalid schedule time.');
                        }
                    }

                    // آخرین نوبتی که ساعت آن رسیده است
                    $dueTime = null;

                    foreach ($times as $time) {
                        if ($now->format('H:i') >= $time) {
                            $dueTime = $time;
                        }
                    }

                    if ($dueTime === null) {
                        $results[$key] = 'not_due';
                        continue;
                    }

                    $slot = str_replace(':', '-', $dueTime);

                    $stateFile = $this->stateDirectory . '/' . $key . '_' . $slot . '.date';
                    $today = $now->format('Y-m-d');

                    if (is_file($stateFile) && trim((string)file_get_contents($stateFile)) === $today) {
                        $results[$key] = 'already_queued';
                        continue;
                    }

                    if (!filter_var($job['receiver'] ?? '', FILTER_VALIDATE_EMAIL)) {
                        throw new RuntimeException('Invalid report recipient.');
                    }

                    $reportClass = $job['report'];
                    $report = (new $reportClass())->make();

                    $body = $this->mailTemplate->mailTemplate(
                        $report['subject'],
                        $report['body']
                    );

                    $queued = $this->mailService->addMailToQueue(
                        $report['subject'],
                        $job['receiver'],
                        $body,
                        $job['cc'] ?? [],
                        $report['attachments']
                    );

                    if (!$queued) {
                        throw new RuntimeException('Mail queue insert failed.');
                    }

                    $temp = $stateFile . '.tmp';

                    if (file_put_contents($temp, $today, LOCK_EX) === false ||
                        !rename($temp, $stateFile)) {
                        throw new RuntimeException('Mail queued but scheduler state could not be saved.');
                    }

                    $results[$key] = 'queued';
                } catch (Throwable $exception) {
                    $results[$key] = 'error: ' . $exception->getMessage();
                }
            }

            return $results;
        } finally {
            flock($lock, LOCK_UN);
            fclose($lock);
        }
    }
}
