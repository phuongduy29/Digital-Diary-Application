<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Diary;
use App\Models\Image;  // <-- Thêm import model Image

class DiaryController extends Controller
{
    // Lấy danh sách diary của user hiện tại
    public function index(Request $request)
    {
        // Eager-load images
        $diaries = $request->user()
            ->diaries()
            ->with('images')
            ->latest()
            ->get();

        // Map mỗi diary thành mảng JSON có thêm field 'image'
        $result = $diaries->map(function ($d) {
            $arr = $d->toArray();
            // Lấy ảnh đầu tiên nếu có
            $arr['image'] = isset($arr['images'][0]['image'])
                ? $arr['images'][0]['image']
                : null;
            unset($arr['images']);
            return $arr;
        });

        return response()->json($result, 200);
    }

    // Tạo mới diary
    public function store(Request $request)
    {
        $data = $request->validate([
            'emotion_id' => 'required|exists:emotions,id',
            'noidung'    => 'required',
            'location'   => 'nullable|string',
            'image'      => 'nullable|string',   // <-- Cho phép nhận base64
        ]);

        // Tạo diary
        $diary = $request->user()->diaries()->create([
            'emotion_id' => $data['emotion_id'],
            'noidung'    => $data['noidung'],
            'location'   => $data['location'] ?? null,
        ]);

        // Nếu có base64 image, lưu vào bảng images
        if (!empty($data['image'])) {
            $diary->images()->create([
                'image' => $data['image'],
                'value' => null,  // hoặc bạn lưu tên file nếu muốn
            ]);
        }

        // Trả về diary kèm ảnh đầu tiên
        $arr = $diary->load('images')->toArray();
        $arr['image'] = isset($arr['images'][0]['image'])
            ? $arr['images'][0]['image']
            : null;
        unset($arr['images']);

        return response()->json($arr, 201);
    }

    // Hiển thị chi tiết diary
    public function show($id, Request $request)
    {
        $d = $request->user()
            ->diaries()
            ->with('images')
            ->findOrFail($id);

        $arr = $d->toArray();
        $arr['image'] = isset($arr['images'][0]['image'])
            ? $arr['images'][0]['image']
            : null;
        unset($arr['images']);

        return response()->json([
            'id'          => $diary->id,
            'user_id'     => $diary->user_id,
            'emotion_id'  => $diary->emotion_id,
            'noidung'     => $diary->noidung,
            'location'    => $diary->location,
            'image'       => optional($diary->images->first())->image,
            'createdAt'   => $diary->created_at->toIso8601String(),
            'updatedAt'   => $diary->updated_at->toIso8601String(),
        ], 200);
    }

    // Cập nhật diary
    public function update(Request $request, $id)
    {
        $data = $request->validate([
            'emotion_id' => 'required|exists:emotions,id',
            'noidung'    => 'required',
            'location'   => 'nullable|string',
            'image'      => 'nullable|string',   // <-- Cho phép cập nhật base64
        ]);
        $diary = $request->user()
        ->diaries()
        ->findOrFail($id);
// ==== 1) Lấy nội dung cũ để log ====
    $oldValue = $diary->noidung;
    $oldEmotion = $diary->emotion_id;
    $oldLocation = $diary->location;
        $diary = $request->user()->diaries()->findOrFail($id);
        // Cập nhật các trường chính
        $diary->update([
            'emotion_id' => $data['emotion_id'],
            'noidung'    => $data['noidung'],
            'location'   => $data['location'] ?? null,
        ]);
// ==== 2) Tạo bản ghi diary_logs với nội dung trước update ====
    $diary->logs()->create([
       'date_create'  => now(),         // hoặc $diary->created_at nếu bạn muốn dùng thời gian ban đầu
       'date_update'  => now(),         // thời gian sửa
       'value_diary'  => $oldValue,     // lưu nội dung cũ
        ]);
        // Nếu có image, xóa ảnh cũ và lưu ảnh mới
        if (array_key_exists('image', $data)) {
            // Xóa tất cả ảnh cũ (hoặc tùy logic bạn muốn)
            $diary->images()->delete();
            if (!empty($data['image'])) {
                $diary->images()->create([
                    'image' => $data['image'],
                    'value' => null,
                ]);
            }
        }

        // Trả về diary đã cập nhật kèm ảnh
        $arr = $diary->load('images')->toArray();
        $arr['image'] = isset($arr['images'][0]['image'])
            ? $arr['images'][0]['image']
            : null;
        unset($arr['images']);

        return response()->json($arr, 200);
    }
    //Log diary
    public function logs($id, Request $request)
    {
        // Chỉ lấy của user hiện tại
        $diary = $request->user()
            ->diaries()
            ->findOrFail($id);

        $logs = $diary
            ->logs()
            ->orderBy('date_update', 'desc')
            ->get();

        return response()->json($logs, 200);
    }

    // Xoá diary
    public function destroy($id, Request $request)
    {
        $diary = $request->user()->diaries()->findOrFail($id);
        $diary->delete();
        return response()->json(['message' => 'Diary đã được xoá'], 200);
    }
}
