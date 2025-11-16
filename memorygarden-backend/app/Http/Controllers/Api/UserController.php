<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class UserController extends Controller
{
    // Lấy profile của user hiện tại
    public function profile(Request $request)
    {
        $user = $request->user();
        $user->makeHidden(['password']);
        return response()->json($user, 200);
    }

    // Cập nhật profile
    public function updateProfile(Request $request)
    {
        $user = $request->user();

        $data = $request->validate([
            'username' => 'sometimes|required|unique:users,username,' . $user->id,
            'mail'     => 'sometimes|required|email|unique:users,mail,' . $user->id,
            'fullname' => 'sometimes|required|string',
            'avatar'   => 'sometimes|nullable|string', // Hoặc rule upload file nếu dùng
            'password' => 'sometimes|nullable|min:6|confirmed',
        ]);

        if (isset($data['username'])) {
            $user->username = $data['username'];
        }
        if (isset($data['mail'])) {
            $user->mail = $data['mail'];
        }
        if (isset($data['fullname'])) {
            $user->fullname = $data['fullname'];
        }
        if (array_key_exists('avatar', $data)) {
            $user->avatar = $data['avatar'];
        }
        if (!empty($data['password'])) {
            $user->password = Hash::make($data['password']);
        }
        $user->save();

        $user->makeHidden(['password']);

        return response()->json($user, 200);
    }
}
