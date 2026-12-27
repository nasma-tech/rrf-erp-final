<?php

namespace Packages\MailService;

use Packages\Services\Pdf\MpdfService;
use PHPMailer\PHPMailer\PHPMailer;
use Mpdf\Mpdf;
use Mpdf\Output\Destination;

date_default_timezone_set("Asia/Tehran");

class MailSender
{
    private $mailer;

    public function __construct()
    {
        $this->mailer = new PHPMailer(true);
        $this->mailer->isSMTP();
        $this->mailer->Host = $_ENV['MAIL_HOST'];
        $this->mailer->SMTPAuth = true;
        $this->mailer->SMTPSecure = PHPMailer::ENCRYPTION_SMTPS;
        $this->mailer->CharSet = "UTF-8";
        $this->mailer->isHTML(true);
        $this->mailer->Username = $_ENV['MAIL_USERNAME'];
        $this->mailer->Password = $_ENV['MAIL_PASSWORD'];
        $this->mailer->Port = $_ENV['MAIL_PORT'];
    }

    public function sendEmail(
        string $mailSubject,
        string $mailReceiverAddress,
        string $mailBody,
        array  $mailCcAddressData = [],
        array  $fileAddress = []
    ): array
    {
        try {
            $this->mailer->clearAllRecipients();
            $this->mailer->clearAttachments();

            $this->mailer->setFrom($_ENV['MAIL_USERNAME'], $_ENV['MAIL_RECEIVER']);
            $this->mailer->addAddress($mailReceiverAddress, $mailReceiverAddress);
            $this->mailer->Subject = $mailSubject;
            $this->mailer->Body = $mailBody;
            $this->mailer->AltBody = strip_tags($mailBody);

            foreach ($mailCcAddressData as $mailCcAddressDatum) {
                $this->mailer->addCC($mailCcAddressDatum, $mailCcAddressDatum);
            }

            foreach ($fileAddress as $fileData) {

                $fileData = (array)$fileData;

                switch ($fileData['type']) {

                    case 'stringify':

                        if (
                            empty($fileData['tempPath']) ||
                            !is_file($fileData['tempPath']) ||
                            !is_readable($fileData['tempPath'])
                        ) {
                            throw new \RuntimeException('فایل موقت پیوست یافت نشد.');
                        }

                        $content = file_get_contents($fileData['tempPath']);

                        if ($content === false) {
                            throw new \RuntimeException('خطا در خواندن فایل پیوست.');
                        }

                        $filename = $fileData['name']
                            ?? (($fileData['filename'] ?? 'attachment') . '.' . ($fileData['extension'] ?? 'html'));

                        $mime = $fileData['mime']
                            ?? 'application/' . ($fileData['extension'] ?? 'octet-stream');

                        if ($mime === 'text/html') {
                            $mpdfService = new MpdfService();
                            $pdf = $mpdfService->makePdfObject([
                                'mode' => 'utf-8',
                                'format' => 'A4-L',
                                'default_font' => 'xbzar',
                                'default_font_size' => 10,
                                'autoArabic' => true,
                                'autoLangToFont' => false,
                                'autoScriptToLang' => false,
                            ]);

                            $pdf->SetDirectionality('rtl');
                            $pdf->WriteHTML($content);

                            $content = $pdf->Output('', Destination::STRING_RETURN);

                            $filename = pathinfo($filename, PATHINFO_FILENAME) . '.pdf';
                            $mime = 'application/pdf';

                            unset($pdf);
                        }

                        $this->mailer->addStringAttachment(
                            $content,
                            $filename,
                            'base64',
                            $mime
                        );

                        break;

                    case 'file':

                        $filename = $fileData['name']
                            ?? (($fileData['filename'] ?? 'attachment') . '.' . ($fileData['extension'] ?? ''));

                        $this->mailer->addAttachment(
                            $fileData['storagePath'],
                            $filename
                        );

                        break;

                    default:
                        throw new \InvalidArgumentException('نوع پیوست ایمیل معتبر نیست.');
                }
            }

            return [
                'status' => $this->mailer->send()
            ];

        } catch (\Throwable $e) {

            return [
                'status' => false,
                'errorCode' => $e->getCode(),
                'errorMessage' => $e->getMessage(),
            ];
        }
    }
}
