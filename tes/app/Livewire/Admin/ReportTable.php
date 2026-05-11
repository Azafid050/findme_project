<?php

namespace App\Livewire\Admin;

use App\Models\Notification;
use App\Models\Report;
use Illuminate\Support\Facades\Storage;
use Livewire\Component;
use Livewire\WithPagination;

class ReportTable extends Component
{
    use WithPagination;

    public string $search = '';
    public string $statusFilter = '';

    // Properti untuk fitur alasan penolakan
    public string $rejectionReason = '';
    public ?int $selectedReportId = null;
    public bool $showRejectionModal = false;

    // Properti untuk fitur detail laporan
    public ?Report $selectedReport = null;
    public bool $showDetailModal = false;

    // Reset pagination saat search/filter berubah
    public function updatingSearch(): void
    {
        $this->resetPage();
    }

    public function updatingStatusFilter(): void
    {
        $this->resetPage();
    }

    public function setFilter(string $status): void
    {
        $this->statusFilter = $status;
        $this->resetPage();
    }

    /**
     * Menyiapkan ID laporan yang akan ditolak dan menampilkan modal
     */
    public function triggerReject(int $id): void
    {
        $this->selectedReportId = $id;
        $this->rejectionReason = ''; // Reset alasan setiap kali modal dibuka
        $this->showDetailModal = false; // Tutup modal detail jika sedang terbuka
        $this->showRejectionModal = true;
    }

    /**
     * Menutup modal dan reset state
     */
    public function closeRejectionModal(): void
    {
        $this->showRejectionModal = false;
        $this->reset(['selectedReportId', 'rejectionReason']);
    }

    /**
     * Membuka modal detail laporan
     */
    public function openDetail(int $id): void
    {
        $this->selectedReport = Report::with(['user', 'category', 'report_images'])->findOrFail($id);
        $this->showDetailModal = true;
    }

    /**
     * Menutup modal detail
     */
    public function closeDetail(): void
    {
        $this->showDetailModal = false;
        $this->selectedReport = null;
    }

    /**
     * Logika untuk memproses penolakan dari modal
     */
    public function submitRejection(): void
    {
        $this->validate([
            'rejectionReason' => 'required|min:5',
        ], [
            'rejectionReason.required' => 'Alasan penolakan wajib diisi.',
            'rejectionReason.min' => 'Alasan penolakan minimal 5 karakter.',
        ]);

        if ($this->selectedReportId) {
            // Panggil updateStatus dengan parameter alasan (reason)
            $this->updateStatus($this->selectedReportId, 'rejected', $this->rejectionReason);
            
            // Tutup modal dan reset input
            $this->closeRejectionModal();
        }
    }

    /**
     * Fungsi utama untuk update status dan kirim notifikasi
     */
    public function updateStatus(int $id, string $status, string $reason = ''): void
    {
        $report = Report::findOrFail($id);
        $report->update(['status' => $status]);

        $title = '';
        $message = '';
        $type = 'moderation';

        if ($status === 'published') {
            $title   = 'Laporan Diterbitkan! 🎉';
            $message = "Laporan '{$report->title}' kamu sudah diverifikasi dan tayang di FindMe.";
        } elseif ($status === 'rejected') {
            $title   = 'Laporan Ditolak ⚠️';
            // Gunakan alasan dari input modal jika ada
            $message = $reason !== '' 
                ? "Maaf, laporan '{$report->title}' ditolak karena: {$reason}" 
                : "Maaf, laporan '{$report->title}' tidak lolos verifikasi. Silakan periksa kembali data kamu.";
        } elseif ($status === 'finished') {
            $title   = 'Alhamdulillah, Selesai! 🥳';
            $message = "Laporan '{$report->title}' telah ditandai sebagai selesai. Terima kasih sudah menggunakan FindMe!";
            $type    = 'update';
        }

        // Simpan notifikasi ke database
        if ($title !== '') {
            Notification::create([
                'user_id'    => $report->user_id,
                'title'      => $title,
                'message'    => $message,
                'type'       => $type,
                'related_id' => $report->slug, // Mengirim slug laporan ke kolom related_id
                'read_at'    => null,
                // Kolom 'slug' notifikasi akan diisi otomatis oleh boot() di App\Models\Notification
            ]);

            // --- TRIGGER PUSH NOTIFICATION (FCM) ---
            $receiver = \App\Models\User::find($report->user_id);
            if ($receiver && $receiver->fcm_token) {
                $firebaseService = new \App\Services\FirebaseService();
                $firebaseService->sendNotification(
                    $receiver->fcm_token, 
                    $title, 
                    $message,
                    ['type' => $type, 'report_id' => $report->slug]
                );
            }
        }

        session()->flash('success', "Status laporan '{$report->title}' berhasil diperbarui menjadi " . strtoupper($status));
    }

    /**
     * Hapus laporan beserta aset gambarnya
     */
    public function deleteReport(int $id): void
    {
        $report = Report::with('report_images')->findOrFail($id);

        // Hapus thumbnail utama jika ada
        if ($report->image_path) {
            Storage::disk('public')->delete($report->image_path);
        }

        // Hapus semua gambar tambahan dari storage
        foreach ($report->report_images as $img) {
            Storage::disk('public')->delete($img->image_path);
        }

        $report->delete();

        session()->flash('success', 'Laporan dan semua aset terkait berhasil dihapus permanen.');
    }

    public function render()
    {
        $query = Report::with(['user', 'category', 'report_images'])->latest();

        if ($this->statusFilter !== '') {
            $query->where('status', $this->statusFilter);
        }

        if ($this->search !== '') {
            $search = $this->search;
            $query->where(function ($q) use ($search) {
                $q->where('title', 'LIKE', "%{$search}%")
                    ->orWhere('last_seen_location', 'LIKE', "%{$search}%")
                    ->orWhereHas('user', function ($u) use ($search) {
                        $u->where('name', 'LIKE', "%{$search}%");
                    });
            });
        }

        $reports = $query->paginate(10);

        return view('livewire.admin.report-table', ['reports' => $reports]);
    }
}