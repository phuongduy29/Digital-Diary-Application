<?php
namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Password;
use Illuminate\Support\Facades\Hash;

class ResetPasswordController extends Controller
{
    public function reset(Request $request)
    {
        $request->validate([
            'token'                  => 'required',
            'mail'                   => 'required|email|exists:users,mail',
            'password'               => 'required|min:6|confirmed',
            'password_confirmation'  => 'required',
        ]);

        // Bypass Password::reset() helper vì nó vẫn mặc định dùng 'email'
        $broker = Password::broker();
        $user   = $broker->getUser(['mail' => $request->mail]);
        $status = Password::reset(
                    [
                        'email'                 => $request->mail,
                        'password'              => $request->password,
                        'password_confirmation' => $request->password_confirmation,
                        'token'                 => $request->token,
                    ],
        if (! $broker->tokenExists($user, $request->token)) {
            return response()->json(['message' => 'Invalid token'], 422);
        }

        // reset mật khẩu
        $user->password = Hash::make($request->password);
        $user->save();

        // xóa token
        $broker->getRepository()->delete($request->token);

        return response()->json(['message' => 'Password has been reset'], 200);
    }
}
