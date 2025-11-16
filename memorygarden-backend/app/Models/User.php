<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;
use App\Models\Diary; // Thêm dòng này nếu chưa có

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'username',
        'mail',
        'password',
        'fullname',
        'status',
        'date',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
        ];
    }

    // ✅ Thêm hàm quan hệ diaries
    public function diaries()
    {
        return $this->hasMany(Diary::class, 'user_id');
    }
    public function getEmailForPasswordReset()
    {
        return $this->mail;
    }
    public function getAuthIdentifierName()
    {
    return 'mail'; // Laravel mặc định dùng 'email', ta override để dùng 'mail'
    }
    public function sendPasswordResetNotification($token)
    {
        $url = url("/password/reset/{$token}?mail={$this->mail}");
    // dispatch notification (dùng built-in hoặc tự viết)
        $this->notify(new \App\Notifications\ResetPasswordNotification($url));
    }
}
