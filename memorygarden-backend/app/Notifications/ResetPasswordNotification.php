<?php

namespace App\Notifications;

use Illuminate\Auth\Notifications\ResetPassword as BaseReset;
use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Bus\Queueable;

class ResetPasswordNotification extends BaseReset
{
    use Queueable;

    /**
     * URL đầy đủ để người dùng nhấn vào đặt lại mật khẩu
     *
     * @var string
     */
    protected string $resetUrl;

    /**
     * @param string $resetUrl — ví dụ: http://your-domain/reset-password/{token}?mail=...
     */
    public function __construct(string $resetUrl)
    {
        parent::__construct($resetUrl); // đảm bảo BaseReset khởi tạo token
        $this->resetUrl = $resetUrl;
    }

    /**
     * Gửi qua mail
     */
    public function via($notifiable): array
    {
        return ['mail'];
    }

    /**
     * Xây dựng nội dung email
     */
    public function toMail($notifiable): MailMessage
    {
        return (new MailMessage)
            ->subject('Đặt lại mật khẩu của bạn')
            ->line('Bạn nhận được email này vì chúng tôi đã nhận được yêu cầu đặt lại mật khẩu cho tài khoản của bạn.')
            // Ở đây dùng thẳng URL bạn truyền vào, không gọi route()
            ->action('Đặt lại mật khẩu', $this->resetUrl)
            ->line('Nếu bạn không yêu cầu đặt lại mật khẩu, bạn có thể bỏ qua email này.');
    }
}
