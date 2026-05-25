<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ReportController;
use App\Http\Controllers\Api\ReportUpdateController;
use App\Http\Controllers\Api\ChatController; 
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Admin\AdminDashboardController; // Import Controller Admin
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API Routes - FindMe Project
|--------------------------------------------------------------------------
*/

// --- ROUTE PUBLIK (Tanpa Login) ---
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::post('/login/google', [AuthController::class, 'loginGoogle']);

// ROUTE OTP (Baru)
Route::post('/request-otp', [AuthController::class, 'requestOtp']);
Route::post('/verify-otp', [AuthController::class, 'verifyOtp']);

Route::post('/forgot-password', [AuthController::class, 'sendResetLinkEmail']);
Route::post('/reset-password', [AuthController::class, 'resetPassword']);

// Route untuk menyajikan audio secara proxy agar kompatibel dengan Android (Tanpa Auth untuk kemudahan Player)
Route::get('/audio-proxy/{filename}', [ChatController::class, 'serveAudio'])->name('audio.proxy');

// Route untuk melihat profil user lain menggunakan SLUG
Route::get('/users/{user}', [AuthController::class, 'showProfile']); 

Route::get('/categories', [ReportController::class, 'getCategories']);
Route::get('/reports', [ReportController::class, 'index']); 
Route::get('/reports/{report}', [ReportController::class, 'show']); 

// --- ROUTE ADMIN (Khusus untuk Postman / Integrasi Admin) ---
Route::prefix('admin')->group(function () {
    Route::patch('/reports/{id}', [AdminDashboardController::class, 'updateStatus']);
    Route::post('/users/{id}/toggle-ban', [AdminDashboardController::class, 'toggleBan']);
});

// --- ROUTE TERPROTEKSI (Harus membawa Token Sanctum) ---
Route::middleware('auth:sanctum')->group(function () {
    
    // --- MANAJEMEN PROFIL USER ---
    Route::get('/user', function (Request $request) {
        $user = $request->user();
        return response()->json([
            'success' => true,
            'data' => $user->loadCount(['reports', 'reportUpdates'])
        ]);
    });

    // ROUTE Update Profile (Avatar & Phone Number)
    Route::post('/user/update-profile', [AuthController::class, 'updateProfile']);
    Route::post('/user/update-fcm-token', [AuthController::class, 'updateFcmToken']);
    
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::post('/change-password', [AuthController::class, 'changePassword']);

    // --- Manajemen Laporan (User Actions) ---
    Route::get('/my-reports', [ReportController::class, 'myReports']); 
    
    Route::post('/reports', [ReportController::class, 'store']); 
    
    // Update & Delete menggunakan binding {report} (Slug)
    Route::post('/reports/{report}', [ReportController::class, 'update']); 
    Route::delete('/reports/{report}', [ReportController::class, 'destroy']);

    // --- Manajemen Penampakan (Sighting / Report Updates) ---
    Route::post('/reports/{report}/updates', [ReportUpdateController::class, 'store']);
    Route::get('/my-sightings', [ReportUpdateController::class, 'mySightings']);
    Route::get('/reports/{report}/updates', [ReportUpdateController::class, 'index']); // Pindah ke sini agar bisa deteksi pemilik
    Route::put('/updates/{updateId}/status', [ReportUpdateController::class, 'updateStatus']);
    Route::delete('/updates/{updateId}', [ReportUpdateController::class, 'destroy']);

    // --- Sistem Chat (User-to-User) ---
    Route::get('/chats/inbox', [ChatController::class, 'getInbox']); 
    Route::post('/chats', [ChatController::class, 'sendMessage']);
    Route::delete('/chats/conversation', [ChatController::class, 'deleteConversation']);
    Route::post('/chats/privacy', [ChatController::class, 'updatePrivacy']);
    Route::delete('/chats/message/{id}', [ChatController::class, 'deleteMessage']);
    
    // Menggunakan {report} (slug) untuk konteks chat barang apa yang dibahas
    Route::get('/chats/{report}/{otherUserId}', [ChatController::class, 'getMessages']);

    // --- SISTEM NOTIFIKASI ---
    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::get('/notifications/unread-count', [NotificationController::class, 'unreadCount']);
    Route::post('/notifications/{notification}/read', [NotificationController::class, 'markAsRead']);
    Route::post('/notifications/read-all', [NotificationController::class, 'markAllAsRead']);
    Route::post('/notifications/delete-bulk', [NotificationController::class, 'deleteBulk']);

});