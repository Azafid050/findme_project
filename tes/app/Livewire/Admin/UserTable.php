<?php

namespace App\Livewire\Admin;

use App\Models\Report;
use App\Models\User;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Storage;
use Livewire\Component;
use Livewire\WithPagination;

class UserTable extends Component
{
    use WithPagination;

    public string $search = '';

    public function updatingSearch(): void
    {
        $this->resetPage();
    }

    public function toggleBan(int $id): void
    {
        $user = User::findOrFail($id);
        $user->is_banned = !$user->is_banned;
        $user->save();

        $status = $user->is_banned ? 'diblokir' : 'diaktifkan kembali';
        session()->flash('success', "Akun {$user->name} berhasil {$status}.");
    }

    public function deleteUser(int $id): void
    {
        $user = User::findOrFail($id);

        if ($user->id === Auth::id()) {
            session()->flash('error', 'Tindakan terlarang: Anda tidak bisa menghapus akun admin sendiri.');
            return;
        }

        // Hapus file laporan
        $reports = Report::where('user_id', $user->id)->with('report_images')->get();
        foreach ($reports as $report) {
            if ($report->image_path) {
                Storage::disk('public')->delete($report->image_path);
            }
            foreach ($report->report_images as $img) {
                Storage::disk('public')->delete($img->image_path);
            }
        }

        // Hapus foto profil
        if ($user->profile_photo_path) {
            Storage::disk('public')->delete($user->profile_photo_path);
        }

        $user->delete();

        session()->flash('success', "User {$user->name} dan seluruh data terkait berhasil dihapus permanen.");
    }

    public function render()
    {
        $query = User::where('role', '!=', 'admin')->latest();

        if ($this->search !== '') {
            $search = $this->search;
            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                    ->orWhere('email', 'like', "%{$search}%");
            });
        }

        $users = $query->paginate(15);

        return view('livewire.admin.user-table', ['users' => $users]);
    }
}

