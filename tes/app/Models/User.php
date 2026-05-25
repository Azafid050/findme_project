<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;
use Illuminate\Support\Facades\Storage;

class User extends Authenticatable
{
    /**
     * HasApiTokens: WAJIB untuk autentikasi Bearer Token di Flutter (Sanctum)
     */
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'name',
        'slug',
        'email',
        'avatar',
        'password',
        'phone_number',
        'role',      // admin, user
        'is_banned',
        'fcm_token',
        'otp_code',        // Tambahin ini
        'otp_expires_at',  // Tambahin ini
        'otp_method',
        'google_id',
    ];

    /**
     * Data yang disembunyikan dari respons JSON API
     */
    protected $hidden = [
        'password',
        'remember_token',
        'fcm_token', // Disembunyikan agar token Firebase tidak disalahgunakan orang lain
        'slug',      // Disembunyikan agar tidak merusak tampilan UI di Flutter
        'otp_code',
    ];

    /**
     * Otomatis melampirkan link avatar saat data user dipanggil
     */
    protected $appends = ['avatar_url', 'has_password'];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'is_banned' => 'boolean',
            'otp_expires_at' => 'datetime',
        ];
    }

    /**
     * ACCESSOR: Cek apakah user punya password
     */
    public function getHasPasswordAttribute()
    {
        return !is_null($this->password);
    }

    /**
     * ROUTE MODEL BINDING: 
     * Memberitahu Laravel untuk mencari User berdasarkan kolom 'slug' di URL.
     */
    public function getRouteKeyName()
    {
        return 'slug';
    }

    /**
     * ACCESSOR: Membuat URL foto profil otomatis.
     * Logic: Jika kolom avatar ada isinya, return URL file storage.
     * Jika kosong, return inisial nama dari UI-Avatars.
     */
    public function getAvatarUrlAttribute()
    {
        if ($this->avatar) {
            // Jika avatar sudah merupakan URL (seperti dari Google), kembalikan langsung
            if (filter_var($this->avatar, FILTER_VALIDATE_URL)) {
                return $this->avatar;
            }
            return asset('storage/' . $this->avatar);
        }

        return "https://ui-avatars.com/api/?name=" . urlencode($this->name) . "&color=7F9CF5&background=EBF4FF";
    }

    /*
    |--------------------------------------------------------------------------
    | RELATIONS (Sesuai ERD FindMe)
    |--------------------------------------------------------------------------
    */

    /**
     * User memiliki banyak laporan barang (Lost/Found)
     */
    public function reports()
    {
        return $this->hasMany(Report::class);
    }

    /**
     * User memberikan banyak info penampakan (Updates)
     */
    public function reportUpdates()
    {
        return $this->hasMany(ReportUpdate::class);
    }

    /**
     * Pesan yang dikirim oleh user ini
     */
    public function sentChats()
    {
        return $this->hasMany(Chat::class, 'sender_id');
    }

    /**
     * Pesan yang diterima oleh user ini
     */
    public function receivedChats()
    {
        return $this->hasMany(Chat::class, 'receiver_id');
    }

    /**
     * Notifikasi milik user
     */
    public function notifications()
    {
        return $this->hasMany(Notification::class);
    }
}