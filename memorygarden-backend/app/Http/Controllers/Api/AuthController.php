<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    // Đăng ký
    public function register(Request $request)
    {
        $data = $request->validate([
            'username' => 'required|unique:users,username',
            'mail'     => 'required|email|unique:users,mail',
            'password' => 'required|min:6',
            'fullname' => 'required'
        ]);

        $user = User::create([
            'username' => $data['username'],
            'mail'     => $data['mail'],
            'password' => Hash::make($data['password']),
            'fullname' => $data['fullname'],
            // Nếu status được định nghĩa là enum thì truyền giá trị mặc định (vd: 'active')
            'status'   => 'active',
            'date'     => now(),
        ]);

        $token = $user->createToken('api-token')->plainTextToken;

        // Loại bỏ trường nhạy cảm trước khi trả về
        $user->makeHidden(['password']);

        return response()->json([
            'user'  => $user,
            'token' => $token
        ], 201);
    }

    // Đăng nhập
    public function login(Request $request)
    {
        $data = $request->validate([
            'mail'     => 'required|email',
            'password' => 'required'
        ]);

        $user = User::where('mail', $data['mail'])->first();
        if (!$user || !Hash::check($data['password'], $user->password)) {
            throw ValidationException::withMessages([
                'mail' => ['The provided credentials are incorrect.'],
            ]);
        }

        $token = $user->createToken('api-token')->plainTextToken;

        $user->makeHidden(['password']);

        return response()->json([
            'user'  => $user,
            'token' => $token
        ], 200);
    }

    // Đăng xuất: Xoá token hiện tại
    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Đã đăng xuất'
        ], 200);
    }
}
