<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Report; 
use App\Models\ReportUpdate;
use App\Models\Notification; 
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Http;

class ReportUpdateController extends Controller
{
    /**
     * Helper untuk mengirim notifikasi via FCM V1
     */
    private function sendNotification($token, $title, $body, $data = [])
    {
        if (!$token) return;
        
        $firebaseService = new \App\Services\FirebaseService();
        $firebaseService->sendNotification($token, $title, $body, $data);
    }
    /**
     * Flutter kirim data komentar (Sighting) ke sini
     */
    public function store(Request $request, $reportSlug)
    {
        // 1. Cek dulu, report-nya ada nggak?
        $report = Report::where('slug', $reportSlug)->first();
        if (!$report) {
            return response()->json([
                'success' => false,
                'message' => 'Laporan utama tidak ditemukan.'
            ], 404);
        }

        $request->validate([
            'update_description' => 'required|string',
            'location_name'      => 'required|string',
            'latitude'           => 'nullable|numeric|between:-90,90', 
            'longitude'          => 'nullable|numeric|between:-180,180',
            'image'              => 'nullable|image|mimes:jpeg,png,jpg|max:2048',
        ]);

        $imagePath = null;
        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('sightings', 'public');
        }

        $update = ReportUpdate::create([
            'report_id'          => $report->id,
            'user_id'            => Auth::id(),
            'update_description' => $request->update_description,
            'location_name'      => $request->location_name,
            'latitude'           => $request->latitude,
            'longitude'          => $request->longitude,
            'image_path'         => $imagePath,
            'status'             => 'pending', 
        ]);

        // --- LOGIC OTOMATISASI NOTIFIKASI (FIXED) ---
        // Kirim notif ke pemilik laporan jika yang membuat update bukan si pemilik sendiri
        if ($report->user_id !== Auth::id()) {
            
            // Membuat pesan yang lebih spesifik
            $notificationMessage = Auth::user()->name . ' memberikan komentar di ' . $request->location_name;

            Notification::create([
                'user_id'    => $report->user_id, // Targetnya pemilik laporan
                'title'      => 'Komentar Baru: ' . $report->title,
                'message'    => $notificationMessage, 
                'type'       => 'update',
                'related_id' => $report->slug, // Tetap gunakan slug untuk kemudahan navigasi di Flutter
            ]);

            // --- TRIGGER PUSH NOTIFICATION (FCM) ---
            $receiver = User::find($report->user_id);
            if ($receiver && $receiver->fcm_token) {
                $this->sendNotification(
                    $receiver->fcm_token, 
                    'Komentar Baru: ' . $report->title,
                    $notificationMessage,
                    ['type' => 'update', 'report_id' => $report->slug]
                );
            }
        }

        return response()->json([
            'success' => true,
            'message' => 'Komentar berhasil dikirim, menunggu moderasi.',
            'data'    => $update->load('user') 
        ], 201);
    }

    /**
     * Ambil daftar sighting untuk ditampilkan di layar "Status Real-time"
     * Jika dia pemilik laporan, dia bisa lihat yang statusnya 'pending' untuk divalidasi.
     */
    public function index($reportSlug)
    {
        $report = Report::where('slug', $reportSlug)->first();
        if (!$report) {
            return response()->json(['success' => false, 'message' => 'Laporan tidak ditemukan'], 404);
        }

        $query = ReportUpdate::with('user')->where('report_id', $report->id);

        // Jika bukan pemilik laporan, hanya bisa melihat yang sudah 'valid'
        if ($report->user_id !== Auth::id()) {
            $query->where('status', 'valid');
        }

        $updates = $query->latest()->get();

        return response()->json([
            'success' => true,
            'data'    => $updates
        ]);
    }

    /**
     * Pemilik laporan memvalidasi info sighting (valid/invalid)
     */
    public function updateStatus(Request $request, $updateId)
    {
        $update = ReportUpdate::with('report')->find($updateId);
        
        if (!$update) {
            return response()->json(['success' => false, 'message' => 'Info penampakan tidak ditemukan'], 404);
        }

        // Cek apakah yang akses adalah pemilik laporan asli
        if ($update->report->user_id !== Auth::id()) {
            return response()->json(['success' => false, 'message' => 'Akses ditolak. Hanya pemilik laporan yang bisa memvalidasi.'], 403);
        }

        $request->validate([
            'status' => 'required|in:valid,invalid'
        ]);

        $update->update(['status' => $request->status]);

        // Opsional: Kirim notif balik ke orang yang kasih info
        Notification::create([
            'user_id'    => $update->user_id,
            'title'      => 'Komentar Anda ' . ($request->status == 'valid' ? 'Divalidasi' : 'Ditolak'),
            'message'    => 'Pemilik laporan telah memverifikasi komentar Anda di ' . $update->location_name,
            'type'       => 'update_verification',
            'related_id' => $update->report->slug,
        ]);

        // --- TRIGGER PUSH NOTIFICATION (FCM) ---
        $receiver = User::find($update->user_id);
        if ($receiver && $receiver->fcm_token) {
            $this->sendNotification(
                $receiver->fcm_token, 
                'Komentar: ' . ($request->status == 'valid' ? 'Divalidasi' : 'Ditolak'),
                'Pemilik laporan telah memverifikasi komentar Anda di ' . $update->location_name,
                ['type' => 'update_verification', 'report_id' => $update->report->slug]
            );
        }

        return response()->json([
            'success' => true,
            'message' => 'Status komentar berhasil diperbarui',
            'data'    => $update
        ]);
    }

    /**
     * Menghapus info sighting yang tidak valid
     */
    public function destroy($updateId)
    {
        $update = ReportUpdate::with('report')->find($updateId);
        
        if (!$update) {
            return response()->json(['success' => false, 'message' => 'Info penampakan tidak ditemukan'], 404);
        }

        // Cek apakah yang akses adalah pemilik laporan asli
        if ($update->report->user_id !== Auth::id()) {
            return response()->json(['success' => false, 'message' => 'Akses ditolak. Hanya pemilik laporan yang bisa menghapus.'], 403);
        }

        if ($update->image_path) {
            \Illuminate\Support\Facades\Storage::disk('public')->delete($update->image_path);
        }

        $update->delete();

        return response()->json([
            'success' => true,
            'message' => 'Komentar berhasil dihapus'
        ]);
    }

    /**
     * Ambil komentar (sightings) yang dibuat oleh user yang sedang login
     */
    public function mySightings()
    {
        $updates = ReportUpdate::with(['report', 'report.user'])
            ->where('user_id', \Illuminate\Support\Facades\Auth::id())
            ->latest()
            ->get();

        return response()->json([
            'success' => true,
            'data'    => $updates
        ]);
    }
}