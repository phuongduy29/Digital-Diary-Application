<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ForgotPasswordController;
use App\Http\Controllers\Api\ResetPasswordController;
use App\Http\Controllers\Api\DiaryController;
use App\Http\Controllers\Api\DiaryLogController;
use App\Http\Controllers\Api\UserController;
use App\Http\Controllers\Api\ChangePasswordController;

// Public routes
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login'])->name('login');

// API quên mật khẩu:
Route::post('/password/email', [ForgotPasswordController::class, 'sendResetLinkEmail']);
Route::post('/password/reset', [ResetPasswordController::class, 'reset']);

// Các route dưới đây được bảo vệ bởi middleware auth:sanctum
Route::middleware('auth:sanctum')->group(function () {
    
    // Diary management
    Route::get('/diaries', [DiaryController::class, 'index']);
    Route::post('/diaries', [DiaryController::class, 'store']);
    Route::get('/diaries/{id}', [DiaryController::class, 'show']);
    Route::put('/diaries/{id}', [DiaryController::class, 'update']);
    Route::delete('/diaries/{id}', [DiaryController::class, 'destroy']);
    
    // Xem log của diary
    Route::get('/diaries/{id}/logs', [DiaryLogController::class, 'index']);
    
    // Profile
    Route::get('/profile', [UserController::class, 'profile']);
    Route::put('/profile', [UserController::class, 'updateProfile']);
    
    // Đăng xuất (nếu cần)
    Route::post('/logout', [AuthController::class, 'logout']);

    //Log nhật kí
    Route::get('diaries/{id}/logs', [App\Http\Controllers\Api\DiaryController::class, 'logs']);
    
    //đổi mật khẩu
    Route::middleware('auth:sanctum')->post('password/change', ChangePasswordController::class);
});
