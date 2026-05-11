<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Notification;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class NotificationController extends Controller
{
    /**
     * 1. Menampilkan daftar notifikasi (Terbaru & Bisa Filter)
     * Postman: GET /api/notifications?status=unread atau ?status=read
     */
    public function index(Request $request)
    {
        // Mulai query berdasarkan user yang sedang login
        $query = Notification::where('user_id', Auth::id());

        // Logika Filter Status
        if ($request->has('status')) {
            if ($request->status == 'unread') {
                $query->whereNull('read_at'); // Ambil yang belum dibaca saja
            } elseif ($request->status == 'read') {
                $query->whereNotNull('read_at'); // Ambil yang sudah dibaca saja
            }
        }

        // Ambil data dengan urutan terbaru (latest() = created_at desc)
        $notifications = $query->latest()->get();

        return response()->json([
            'success' => true,
            'message' => 'Daftar notifikasi berhasil diambil',
            'data'    => $notifications
        ]);
    }

    /**
     * 2. Menghitung jumlah notifikasi BELUM dibaca
     * Postman: GET /api/notifications/unread-count
     */
    public function unreadCount()
    {
        $count = Notification::where('user_id', Auth::id())
            ->whereNull('read_at')
            ->count();

        return response()->json([
            'success' => true,
            'unread_count' => $count
        ]);
    }

    /**
     * 3. Menandai satu notifikasi sebagai "Dibaca"
     * Postman: POST /api/notifications/{id}/read
     */
    public function markAsRead(Notification $notification)
    {
        // Proteksi: Pastikan notifikasi ini milik user yang sedang login
        if ($notification->user_id !== Auth::id()) {
            return response()->json([
                'success' => false, 
                'message' => 'Unauthorized'
            ], 403);
        }

        $notification->update(['read_at' => now()]);

        return response()->json([
            'success' => true,
            'message' => 'Notifikasi ditandai sebagai dibaca'
        ]);
    }

    /**
     * 4. Menandai SEMUA notifikasi sebagai dibaca sekaligus
     * Postman: POST /api/notifications/read-all
     */
    public function markAllAsRead()
    {
        Notification::where('user_id', Auth::id())
            ->whereNull('read_at')
            ->update(['read_at' => now()]);

        return response()->json([
            'success' => true,
            'message' => 'Semua notifikasi berhasil dibaca'
        ]);
    }

    /**
     * 5. Menghapus banyak notifikasi sekaligus
     * Postman: POST /api/notifications/delete-bulk
     */
    public function deleteBulk(Request $request)
    {
        $request->validate([
            'ids' => 'required|array',
            'ids.*' => 'exists:notifications,id'
        ]);

        Notification::where('user_id', Auth::id())
            ->whereIn('id', $request->ids)
            ->delete();

        return response()->json([
            'success' => true,
            'message' => 'Notifikasi berhasil dihapus'
        ]);
    }
}