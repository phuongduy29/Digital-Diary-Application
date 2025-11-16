<?php
namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Image extends Model
{
    protected $table = 'images';
    public $timestamps = true;             // created_at, updated_at
    protected $fillable = [                // mass-assignment
        'id_diary',
        'image',   // chuỗi base64
        'value',   // nếu bạn muốn lưu tên file
    ];

    // Mối quan hệ ngược về Diary
    public function diary()
    {
        return $this->belongsTo(Diary::class, 'id_diary');
    }
}
