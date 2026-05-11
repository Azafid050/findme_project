<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Report;
use App\Models\Category;
use App\Models\ReportImage;
use App\Models\User;
use App\Models\Notification;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Http;

class ReportController extends Controller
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
    public function getCategories()
    {
        $categories = Category::all();
        return response()->json([
            'success' => true,
            'data'    => $categories
        ]);
    }

    public function index(Request $request)
    {
        $query = Report::with(['user', 'category', 'report_images'])
            ->where('status', 'published');

        // --- TAMBAHAN: Filter berdasarkan SLUG Kategori ---
        if ($request->has('category')) {
            $query->whereHas('category', function($q) use ($request) {
                $q->where('slug', $request->category);
            });
        }

        if ($request->has('category_id')) {
            $query->where('category_id', $request->category_id);
        }

        if ($request->has('type')) {
            $query->where('type', $request->type);
        }

        if ($request->has('search')) {
            $search = $request->search;
            $query->where(function($q) use ($search) {
                $q->where('title', 'LIKE', "%$search%")
                  ->orWhere('last_seen_location', 'LIKE', "%$search%");
            });
        }

        $reports = $query->latest()->get();

        return response()->json([
            'success' => true,
            'data'    => $reports
        ]);
    }

    public function myReports(Request $request)
    {
        $query = Report::where('user_id', Auth::id())->with(['report_images', 'category']);

        if ($request->has('status')) {
            $query->where('status', $request->status);
        }

        $reports = $query->latest()->get();

        return response()->json([
            'success' => true,
            'data'    => $reports
        ]);
    }

    /**
     * STORE: Membuat laporan baru.
     * Slug dibuat di sini dan akan menjadi permanen (Link Abadi).
     */
    public function store(Request $request)
    {
        $request->validate([
            'category_id'        => 'required|exists:categories,id',
            'type'               => 'required|in:lost,found',
            'title'              => 'required|string|max:255',
            'description'        => 'required',
            'last_seen_location' => 'required',
            'latitude'           => 'required|numeric|between:-90,90',
            'longitude'          => 'required|numeric|between:-180,180',
            'image'              => 'nullable|image|mimes:jpeg,png,jpg|max:2048', 
            'images'             => 'nullable|array', 
            'images.*'           => 'image|mimes:jpeg,png,jpg|max:2048',
        ]);

        // --- LOGIC SLUG RAPI (Hanya dibuat saat Store) ---
        $baseSlug = Str::slug($request->title);
        $slug = $baseSlug;
        
        $count = Report::where('slug', 'LIKE', "{$baseSlug}%")->count();
        if ($count > 0) {
            $slug = $baseSlug . '-' . ($count + 1);
        }

        $imagePath = null;
        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('reports', 'public');
        }

        $report = Report::create([
            'user_id'            => Auth::id(),
            'category_id'        => $request->category_id,
            'type'               => $request->type,
            'title'              => $request->title,
            'slug'               => $slug,
            'description'        => $request->description,
            'last_seen_location' => $request->last_seen_location,
            'latitude'           => $request->latitude,
            'longitude'          => $request->longitude,
            'status'             => 'pending', 
            'image_path'         => $imagePath, 
        ]);

        if ($request->hasFile('images')) {
            foreach ($request->file('images') as $file) {
                $additionalPath = $file->store('reports/gallery', 'public');
                ReportImage::create([
                    'report_id'  => $report->id,
                    'image_path' => $additionalPath,
                ]);
            }
        }

        return response()->json([
            'success' => true,
            'message' => 'Laporan berhasil dibuat',
            'data'    => $report->load('report_images')
        ], 201);
    }

    public function show(Report $report)
    {
        return response()->json([
            'success' => true, 
            'data'    => $report->load(['user', 'category', 'report_images', 'updates.user'])
        ]);
    }

    /**
     * UPDATE: Kategori & Slug dikunci (Professional Strategy).
     * Judul & deskripsi tetap bisa diedit.
     */
    public function update(Request $request, Report $report)
    {
        if ($report->user_id !== Auth::id()) {
            return response()->json(['success' => false, 'message' => 'Akses ditolak'], 403);
        }

        $request->validate([
            // category_id tidak disertakan agar tidak bisa diubah
            'type'               => 'sometimes|in:lost,found',
            'title'              => 'sometimes|string|max:255',
            'description'        => 'sometimes',
            'last_seen_location' => 'sometimes',
            'latitude'           => 'sometimes|numeric|between:-90,90',
            'longitude'          => 'sometimes|numeric|between:-180,180',
            'status'             => 'sometimes|in:pending,published,finished,rejected',
            'image'              => 'nullable|image|mimes:jpeg,png,jpg|max:2048',
        ]);

        // Filter: Hanya ambil field yang diizinkan (Kategori & Slug diabaikan)
        $data = $request->only([
            'type', 'title', 'description', 
            'last_seen_location', 'latitude', 'longitude', 'status'
        ]);

        if ($request->hasFile('image')) {
            if ($report->image_path) {
                Storage::disk('public')->delete($report->image_path);
            }
            $data['image_path'] = $request->file('image')->store('reports', 'public');
        }

        // NOTE: Logic update slug dihapus. 
        // URL tetap sama walaupun judul berubah agar link tidak broken.

        $oldStatus = $report->status;
        $report->update($data);

        // --- TRIGGER NOTIFIKASI MODERASI (FCM) ---
        if ($request->has('status') && $request->status !== $oldStatus) {
            $statusLabels = [
                'published' => 'Disetujui',
                'rejected'  => 'Ditolak',
                'finished'  => 'Selesai',
                'pending'   => 'Tertunda'
            ];
            
            $statusLabel = $statusLabels[$request->status] ?? $request->status;
            $notifTitle = "Status Laporan: " . $statusLabel;
            $notifBody = "Laporan Anda '" . $report->title . "' kini berstatus " . $statusLabel;

            Notification::create([
                'user_id'    => $report->user_id,
                'title'      => $notifTitle,
                'message'    => $notifBody,
                'type'       => 'moderation',
                'related_id' => $report->slug,
            ]);

            $receiver = User::find($report->user_id);
            if ($receiver && $receiver->fcm_token) {
                $this->sendNotification(
                    $receiver->fcm_token, 
                    $notifTitle,
                    $notifBody,
                    ['type' => 'moderation', 'report_id' => $report->slug]
                );
            }
        }

        return response()->json([
            'success' => true,
            'message' => 'Laporan berhasil diperbarui.',
            'data'    => $report->load(['user', 'category', 'report_images'])
        ]);
    }

    public function destroy(Report $report)
    {
        if ($report->user_id !== Auth::id()) {
            return response()->json(['success' => false, 'message' => 'Akses ditolak'], 403);
        }

        if ($report->image_path) {
            Storage::disk('public')->delete($report->image_path);
        }

        foreach ($report->report_images as $img) {
            Storage::disk('public')->delete($img->image_path);
        }

        $report->delete();

        return response()->json([
            'success' => true, 
            'message' => 'Laporan dan semua foto berhasil dihapus'
        ]);
    }
}