<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use App\Models\Image;
use App\Models\DiaryLog;

class Diary extends Model
{
    protected $fillable = [
        'emotion_id',
        'noidung',
        'location',
        'user_id', // cần có nếu bạn lưu user tạo nhật ký
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
    public function images()
    {
        return $this->hasMany(Image::class, 'id_diary');
    }
    public function logs()
    {
        return $this->hasMany(DiaryLog::class, 'id_diary');
    }
}
