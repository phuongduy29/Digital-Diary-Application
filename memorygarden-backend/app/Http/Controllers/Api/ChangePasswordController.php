<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class ChangePasswordController extends Controller
{

    /**
     * Thay đổi mật khẩu cho user đã xác thực
     */
    public function __invoke(Request $request)
    {
        $data = $request->validate([
            'current_password'              => 'required',
            'new_password'                  => 'required|min:6',
            'new_password_confirmation'     => 'required|same:new_password',
        ]);

        $user = $request->user();

        // Kiểm tra mật khẩu hiện tại
        if (! Hash::check($data['current_password'], $user->password)) {
            return response()->json([
                'message' => 'Mật khẩu hiện tại không đúng',
            ], 422);
        }

        // Cập nhật mật khẩu mới
        $user->password = Hash::make($data['new_password']);
        $user->save();

        return response()->json([
            'message' => 'Đổi mật khẩu thành công',
        ], 200);
    }
}
