<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class DiaryLog extends Model
{
    protected $table = 'diary_logs';

    // Nếu bạn dùng timestamp mặc định tên là created_at/updated_at thì không cần khai báo thêm.
    protected $fillable = [
        'id_diary',
        'date_create',
        'date_update',
        'value_diary',
    ];

    // Relation ngược về Diary
    public function diary()
    {
        return $this->belongsTo(Diary::class, 'id_diary');
    }
}
