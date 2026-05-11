<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;

class AdminDashboardController extends Controller
{
    /**
     * Halaman Dashboard Statistik
     * Data diambil oleh Livewire\Admin\DashboardStats
     */
    public function index()
    {
        return view('admin.dashboard');
    }

    /**
     * Halaman Moderasi Laporan
     * Data & aksi dikelola oleh Livewire\Admin\ReportTable
     */
    public function reports()
    {
        return view('admin.reports');
    }

    /**
     * Halaman Manajemen User
     * Data & aksi dikelola oleh Livewire\Admin\UserTable
     */
    public function users()
    {
        return view('admin.users');
    }

    public function profile()
    {
        return view('admin.profile');
    }
}