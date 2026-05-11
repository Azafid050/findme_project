<?php

use App\Http\Controllers\ProfileController;
use App\Http\Controllers\Admin\AdminDashboardController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| Web Routes - FindMe Admin Panel
|--------------------------------------------------------------------------
*/

Route::get('/', function () {
    return view('welcome');
});

/**
 * DASHBOARD UTAMA
 */
Route::get('/dashboard', [AdminDashboardController::class, 'index'])
    ->middleware(['auth', 'verified', 'admin'])
    ->name('dashboard');

/**
 * GRUP ROUTE ADMIN
 * Catatan: Aksi (update status, hapus, ban) kini ditangani langsung
 * oleh Livewire Components (ReportTable & UserTable), bukan route web.
 */
Route::middleware(['auth', 'admin'])->prefix('admin')->group(function () {
    // Dashboard
    Route::get('/dashboard', [AdminDashboardController::class, 'index'])->name('admin.dashboard');

    // Moderasi Laporan (hanya GET, aksi via Livewire)
    Route::get('/reports', [AdminDashboardController::class, 'reports'])->name('admin.reports.index');

    // Manajemen User (hanya GET, aksi via Livewire)
    Route::get('/users', [AdminDashboardController::class, 'users'])->name('admin.users');

    Route::get('/profile', [AdminDashboardController::class, 'profile'])->name('admin.profile');
});

/**
 * PROFILE MANAGEMENT
 */
Route::middleware('auth')->group(function () {
    Route::get('/profile', [ProfileController::class, 'edit'])->name('profile.edit');
    Route::patch('/profile', [ProfileController::class, 'update'])->name('profile.update');
    Route::delete('/profile', [ProfileController::class, 'destroy'])->name('profile.destroy');
});

require __DIR__.'/auth.php';