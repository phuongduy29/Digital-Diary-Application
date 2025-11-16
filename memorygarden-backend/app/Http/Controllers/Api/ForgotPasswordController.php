<?php
namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Password;

class ForgotPasswordController extends Controller
{
    public function sendResetLinkEmail(Request $request)
{
    // 1) validate
    $request->validate([
      'mail' => 'required|email|exists:users,mail'
    ]);

    // 2) gửi link reset
    $status = Password::sendResetLink(
      $request->only('mail')
    );

    // 3) xử lý response
    if ($status === Password::RESET_LINK_SENT) {
      return response()->json(['message' => __($status)], 200);
    }

    return response()->json(['message' => __($status)], 422);
}
}
