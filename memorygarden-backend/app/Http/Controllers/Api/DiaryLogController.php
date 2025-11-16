<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\DiaryLog;
use App\Models\Diary;

class DiaryLogController extends Controller
{
    // Lấy log của một diary cụ thể
    public function index($diaryId, Request $request)
    {
        // Kiểm tra quyền: đảm bảo diary thuộc về user hiện tại
        $diary = $request->user()->diaries()->findOrFail($diaryId);
        
        $logs = DiaryLog::where('id_diary', $diary->id)->latest()->get();
        return response()->json($logs, 200);
    }
}
