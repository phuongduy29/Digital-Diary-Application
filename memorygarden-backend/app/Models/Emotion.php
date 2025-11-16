<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Emotion extends Model
{
    use HasFactory;

    // ✅ Cho phép mass assignment
    protected $fillable = [
        'name',
        'color',
        'icon',
    ];
}
