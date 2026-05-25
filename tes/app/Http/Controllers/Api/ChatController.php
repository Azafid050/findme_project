<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Chat;
use App\Models\Report;
use App\Models\Notification;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Http;

class ChatController extends Controller
{
    /**
     * Helper untuk mengirim notifikasi via FCM V1
     */
    private function sendNotification($token, $title, $body, $data = [], $silent = false)
    {
        if (!$token) return;

        $firebaseService = new \App\Services\FirebaseService();
        $firebaseService->sendNotification($token, $title, $body, $data, $silent);
    }

    /**
     * 1. Mengirim Pesan Baru
     * Mendukung pengiriman teks saja, gambar saja, atau keduanya.
     */
    public function sendMessage(Request $request)
    {
        $request->validate([
            'receiver_id' => 'required|exists:users,id',
            'report_id'   => 'required|exists:reports,id',
            'message'     => 'nullable|string',
            'image'       => 'nullable|file|max:2048',
            'audio'       => 'nullable|file|max:10240', // Max 10MB, relax mimes
        ]);

        $imagePath = null;
        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('chats', 'public');
        }

        $audioPath = null;
        if ($request->hasFile('audio')) {
            // Gunakan storeAs untuk memastikan ekstensi file benar
            $filename = 'voice_' . time() . '_' . uniqid() . '.wav';
            $audioPath = $request->file('audio')->storeAs('chats/audio', $filename, 'public');
        }

        // Tentukan tipe pesan
        $type = 'text';
        if ($imagePath) $type = 'image';
        if ($audioPath) $type = 'audio';

        // Cek apakah ada chat sebelumnya untuk mewarisi pengaturan privasi
        $latestChat = Chat::where('report_id', $request->report_id)
            ->where(function($q) use ($request) {
                $q->where(function($inner) use ($request) {
                    $inner->where('sender_id', Auth::id())->where('receiver_id', $request->receiver_id);
                })->orWhere(function($inner) use ($request) {
                    $inner->where('sender_id', $request->receiver_id)->where('receiver_id', Auth::id());
                });
            })
            ->latest('id')
            ->first();

        $isVaulted = $latestChat ? $latestChat->is_vaulted : false;
        $vaultPin = $latestChat ? $latestChat->vault_pin : null;
        $isMuted = $latestChat ? $latestChat->is_muted : false;
        $disappearingDuration = $latestChat ? $latestChat->disappearing_duration : 0;

        $chat = Chat::create([
            'sender_id'   => Auth::id(),
            'receiver_id' => $request->receiver_id,
            'report_id'   => $request->report_id,
            'message'     => $request->message,
            'image_path'  => $imagePath,
            'audio_path'  => $audioPath,
            'type'        => $type,
            'is_read'     => false,
            'is_vaulted'  => $isVaulted,
            'vault_pin'   => $vaultPin,
            'is_muted'    => $isMuted,
            'disappearing_duration' => $disappearingDuration,
        ]);

        // --- LOGIC OTOMATISASI NOTIFIKASI CHAT (FIXED) ---
        $report = Report::find($request->report_id);
        
        // Mengatur isi pesan notifikasi agar dinamis sesuai input chat
        if ($audioPath) {
            $notificationMessage = Auth::user()->name . ' mengirimkan pesan suara.';
        } elseif ($imagePath) {
            $notificationMessage = Auth::user()->name . ' mengirimkan gambar.';
        } else {
            $notificationMessage = Auth::user()->name . ': ' . Str::limit($request->message, 50);
        }

        Notification::create([
            'user_id'    => $request->receiver_id, // Target: Si penerima chat
            'title'      => 'Pesan Baru: ' . ($report ? $report->title : 'FindMe'),
            'message'    => $notificationMessage, // Pesan sekarang sinkron dengan chat asli
            'type'       => 'chat',
            'related_id' => $report ? $report->slug : $request->report_id, // Menggunakan slug report
        ]);

        // --- TRIGGER PUSH NOTIFICATION (FCM) ---
        $receiver = User::find($request->receiver_id);
        if ($receiver && $receiver->fcm_token) {
            $this->sendNotification(
                $receiver->fcm_token, 
                'Pesan Baru: ' . ($report ? $report->title : 'FindMe'),
                $notificationMessage,
                ['type' => 'chat', 'report_id' => $request->report_id],
                $isMuted
            );
        }

        return response()->json([
            'success' => true,
            'message' => 'Pesan terkirim!',
            'data'    => $chat->load(['sender', 'receiver'])
        ]);
    }

    /**
     * 2. Ambil Riwayat Chat antara dua orang untuk laporan tertentu
     * Otomatis menandai pesan sebagai 'terbaca' (is_read = true).
     */
    public function getMessages($reportId, $otherUserId)
    {
        $myId = Auth::id();

        // Tandai pesan dari lawan bicara sebagai terbaca
        Chat::where('report_id', $reportId)
            ->where('sender_id', $otherUserId)
            ->where('receiver_id', $myId)
            ->where('is_read', false)
            ->update(['is_read' => true]);

        // Tandai juga notifikasi chat terkait laporan ini sebagai terbaca
        Notification::where('user_id', $myId)
            ->where('type', 'chat')
            ->where(function($q) use ($reportId) {
                $q->where('related_id', (string)$reportId)
                  ->orWhere('related_id', Report::find($reportId)?->slug);
            })
            ->whereNull('read_at')
            ->update(['read_at' => now()]);

        $messages = Chat::where('report_id', $reportId)
            ->where(function($query) use ($myId, $otherUserId) {
                // Pesan yang dikirim oleh saya dan BELUM saya hapus
                $query->where(function($q) use ($myId, $otherUserId) {
                    $q->where('sender_id', $myId)
                      ->where('receiver_id', $otherUserId)
                      ->whereNull('deleted_at_sender');
                })
                // Pesan yang diterima oleh saya dan BELUM saya hapus
                ->orWhere(function($q) use ($myId, $otherUserId) {
                    $q->where('sender_id', $otherUserId)
                      ->where('receiver_id', $myId)
                      ->whereNull('deleted_at_receiver');
                });
            })
            ->orderBy('created_at', 'asc')
            ->get();

        return response()->json([
            'success' => true,
            'data'    => $messages
        ]);
    }

    /**
     * 3. Mendapatkan Daftar Inbox (List Chat)
     * Mengelompokkan chat berdasarkan partner bicara dan laporan terkait.
     */
    public function getInbox(Request $request)
    {
        $myId = Auth::id();
        $isVaulted = filter_var($request->query('is_vaulted', false), FILTER_VALIDATE_BOOLEAN);

        // Subquery untuk mengambil ID pesan terakhir dari setiap percakapan unik yang BELUM dihapus
        $subQuery = Chat::select(DB::raw('MAX(id) as id'))
            ->where('is_vaulted', $isVaulted)
            ->where(function($query) use ($myId) {
                $query->where(function($q) use ($myId) {
                    $q->where('sender_id', $myId)->whereNull('deleted_at_sender');
                })->orWhere(function($q) use ($myId) {
                    $q->where('receiver_id', $myId)->whereNull('deleted_at_receiver');
                });
            })
            ->groupBy(
                DB::raw('LEAST(sender_id, receiver_id)'), 
                DB::raw('GREATEST(sender_id, receiver_id)'), 
                'report_id'
            );

        $inbox = Chat::with(['sender', 'receiver', 'report.category'])
            ->whereIn('id', $subQuery)
            ->orderBy('created_at', 'desc')
            ->get()
            ->map(function ($chat) use ($myId) {
                // Tentukan siapa lawan bicaranya
                $otherUserId = ($chat->sender_id == $myId) ? $chat->receiver_id : $chat->sender_id;
                
                // Jika pesan telah dihapus, ubah isi teksnya untuk ringkasan inbox
                if ($chat->is_deleted) {
                    $chat->message = 'Pesan ini telah dihapus';
                }

                // Hitung jumlah pesan yang belum dibaca dari lawan bicara tersebut
                $chat->unread_count = Chat::where('report_id', $chat->report_id)
                    ->where('sender_id', $otherUserId)
                    ->where('receiver_id', $myId)
                    ->where('is_read', false)
                    ->count();
                    
                return $chat;
            });

        return response()->json([
            'success' => true,
            'message' => 'Daftar Inbox berhasil diambil',
            'data'    => $inbox
        ]);
    }

    /**
     * 4. Menghapus Riwayat Chat (Soft Delete per User)
     * Benar-benar terhapus dari DB jika kedua pihak sudah menghapus.
     */
    public function deleteConversation(Request $request)
    {
        $request->validate([
            'other_user_id' => 'required|exists:users,id',
            'report_id' => 'required|exists:reports,id',
        ]);

        $myId = Auth::id();
        $otherUserId = $request->other_user_id;
        $reportId = $request->report_id;

        // Tandai sebagai dihapus oleh pengirim (jika saya pengirimnya)
        Chat::where('report_id', $reportId)
            ->where('sender_id', $myId)
            ->where('receiver_id', $otherUserId)
            ->update(['deleted_at_sender' => now()]);

        // Tandai sebagai dihapus oleh penerima (jika saya penerimanya)
        Chat::where('report_id', $reportId)
            ->where('sender_id', $otherUserId)
            ->where('receiver_id', $myId)
            ->update(['deleted_at_receiver' => now()]);

        // Hapus permanen dari database HANYA JIKA kedua belah pihak sudah menandai hapus
        Chat::where('report_id', $reportId)
            ->where(function($query) use ($myId, $otherUserId) {
                $query->where(function($q) use ($myId, $otherUserId) {
                    $q->where('sender_id', $myId)->where('receiver_id', $otherUserId);
                })->orWhere(function($q) use ($myId, $otherUserId) {
                    $q->where('sender_id', $otherUserId)->where('receiver_id', $myId);
                });
            })
            ->whereNotNull('deleted_at_sender')
            ->whereNotNull('deleted_at_receiver')
            ->delete();

        return response()->json([
            'success' => true,
            'message' => 'Riwayat percakapan berhasil dihapus'
        ]);
    }

    /**
     * Mengubah pengaturan privasi untuk seluruh percakapan
     */
    public function updatePrivacy(Request $request)
    {
        $request->validate([
            'report_id' => 'required|exists:reports,id',
            'other_user_id' => 'required|exists:users,id',
            'is_vaulted' => 'nullable|boolean',
            'vault_pin' => 'nullable|string',
            'is_muted' => 'nullable|boolean',
            'disappearing_duration' => 'nullable|integer',
        ]);

        $myId = Auth::id();
        $otherUserId = $request->other_user_id;
        $reportId = $request->report_id;

        $updateData = [];
        if ($request->has('is_vaulted')) $updateData['is_vaulted'] = $request->is_vaulted;
        if ($request->has('vault_pin')) $updateData['vault_pin'] = $request->vault_pin;
        if ($request->has('is_muted')) $updateData['is_muted'] = $request->is_muted;
        if ($request->has('disappearing_duration')) $updateData['disappearing_duration'] = $request->disappearing_duration;

        if (empty($updateData)) {
            return response()->json([
                'success' => false,
                'message' => 'Tidak ada data privasi yang diubah'
            ], 400);
        }

        // Perbarui semua pesan dalam percakapan ini
        Chat::where('report_id', $reportId)
            ->where(function($query) use ($myId, $otherUserId) {
                $query->where(function($q) use ($myId, $otherUserId) {
                    $q->where('sender_id', $myId)->where('receiver_id', $otherUserId);
                })->orWhere(function($q) use ($myId, $otherUserId) {
                    $q->where('sender_id', $otherUserId)->where('receiver_id', $myId);
                });
            })
            ->update($updateData);

        return response()->json([
            'success' => true,
            'message' => 'Pengaturan privasi percakapan berhasil diperbarui',
            'data' => $updateData
        ]);
    }

    /**
     * Menghapus pesan (unsend) untuk pengirim dan penerima
     */
    public function deleteMessage($id)
    {
        $myId = Auth::id();
        $chat = Chat::find($id);

        if (!$chat) {
            return response()->json([
                'success' => false,
                'message' => 'Pesan tidak ditemukan'
            ], 404);
        }

        if ($chat->sender_id !== $myId) {
            return response()->json([
                'success' => false,
                'message' => 'Anda tidak memiliki otoritas untuk menghapus pesan ini'
            ], 403);
        }

        $chat->is_deleted = true;

        if ($chat->image_path) {
            \Illuminate\Support\Facades\Storage::disk('public')->delete($chat->image_path);
            $chat->image_path = null;
        }

        if ($chat->audio_path) {
            \Illuminate\Support\Facades\Storage::disk('public')->delete($chat->audio_path);
            $chat->audio_path = null;
        }

        $chat->message = null;
        $chat->save();

        return response()->json([
            'success' => true,
            'message' => 'Pesan berhasil dihapus',
            'data' => $chat
        ]);
    }

    /**
     * Jalur khusus untuk menyajikan file audio agar kompatibel dengan Android
     */
    public function serveAudio($filename)
    {
        // Jalur Standar
        $path = storage_path('app/public/chats/audio/' . $filename);
        
        if (!file_exists($path)) {
            // Jalur Fallback (Public)
            $path = public_path('storage/chats/audio/' . $filename);
        }

        if (!file_exists($path)) {
            return response()->json([
                'error' => 'File tidak ditemukan di server',
                'filename' => $filename,
                'absolute_path_checked' => $path
            ], 404);
        }

        return response()->file($path, [
            'Content-Type' => 'audio/wav',
            'Accept-Ranges' => 'bytes',
        ]);
    }
}