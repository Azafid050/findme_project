<?php

namespace App\Livewire\Admin;

use Livewire\Component;
use Livewire\WithFileUploads;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Auth;

class ProfileAdmin extends Component
{
    use WithFileUploads;

    public $name;
    public $phone_number;
    public $avatar;
    public $current_avatar;

    /**
     * Inisialisasi data saat komponen dimuat
     */
    public function mount()
    {
        $user = Auth::user();
        $this->name = $user->name;
        $this->phone_number = $user->phone_number;
        $this->current_avatar = $user->avatar_url;
    }

    /**
     * Proses simpan perubahan profil
     */
    public function save()
    {
        // Ambil data user terbaru dari DB
        $user = Auth::user();

        $this->validate([
            'name' => 'required|string|max:255',
            'phone_number' => 'required|string|max:15',
            'avatar' => 'nullable|image|max:1024', // Max 1MB
        ]);

        try {
            // Siapkan data dasar
            $updateData = [
                'name' => $this->name,
                'slug' => Str::slug($this->name),
                'phone_number' => $this->phone_number,
            ];

            // Cek jika ada upload avatar baru
            if ($this->avatar) {
                // Hapus foto lama jika ada di storage dan database
                if ($user->avatar && Storage::disk('public')->exists($user->avatar)) {
                    Storage::disk('public')->delete($user->avatar);
                }
                
                // Simpan foto baru ke public/avatars
                $path = $this->avatar->store('avatars', 'public');
                $updateData['avatar'] = $path;
            }

            // Eksekusi Update
            $user->update($updateData);

            // Bersihkan temporary upload agar tidak berat
            $this->reset('avatar');
            
            // Beri sinyal ke layout/navbar
            $this->dispatch('profile-updated');

            // Flash Message
            session()->flash('success', 'Profil berhasil diperbarui!');

            // KUNCI: Gunakan redirect bawaan Livewire tapi paksa refresh 
            // agar cache gambar di browser benar-benar rontok.
            return redirect(route('admin.profile'));

        } catch (\Exception $e) {
            session()->flash('error', 'Gagal update: ' . $e->getMessage());
        }
    }

    public function render()
    {
        return view('livewire.admin.profile-admin');
    }
}