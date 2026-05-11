<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Storage;

class Report extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'category_id',
        'type',                // lost / found
        'title',
        'slug',                
        'description',
        'last_seen_location',  // Teks alamat
        'latitude',            // TAMBAHAN: Koordinat GPS
        'longitude',           // TAMBAHAN: Koordinat GPS
        'status',              
        'image_path',          // Foto utama/cover
    ];

    /**
     * Field yang disembunyikan agar tidak muncul di respons JSON API
     */
    protected $hidden = [
        // 'slug', // SLUG TIDAK BOLEH DI-HIDDEN karena dipakai oleh Flutter untuk endpoint API
    ];

    /**
     * Otomatis melampirkan URL foto saat dikirim ke API
     */
    protected $appends = ['image_url'];

    /**
     * CASTING: Supaya Flutter menerima tipe data yang pas (bukan String semua)
     */
    protected $casts = [
        'latitude'   => 'float',    // Biar jadi double di Flutter
        'longitude'  => 'float',    // Biar jadi double di Flutter
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
    ];

    /**
     * ACCESSOR: URL lengkap untuk foto utama
     */
    public function getImageUrlAttribute()
    {
        if ($this->image_path) {
            return asset('storage/' . $this->image_path);
        }
        return null; 
    }

    /**
     * Gunakan SLUG sebagai kunci pencarian di Route
     * Meskipun di-$hidden, fungsi ini tetap berjalan normal untuk sistem URL
     */
    public function getRouteKeyName()
    {
        return 'slug';
    }

    /**
     * Relasi ke User (Pembuat Laporan)
     */
    public function user()
    {
        return $this->belongsTo(User::class);
    }

    /**
     * Relasi ke Kategori
     */
    public function category()
    {
        return $this->belongsTo(Category::class);
    }

    /**
     * Mendapatkan galeri foto tambahan
     */
    public function report_images()
    {
        return $this->hasMany(ReportImage::class);
    }

    /**
     * Relasi ke Info Update/Penampakan (Sighting) dari user lain
     */
    public function updates()
    {
        return $this->hasMany(ReportUpdate::class, 'report_id');
    }

    /**
     * Relasi ke Chat yang membahas laporan ini
     */
    public function chats()
    {
        return $this->hasMany(Chat::class);
    }

    public function moderation_notes()
    {
    return $this->hasMany(Notification::class, 'related_id')
                ->where('type', 'moderation')
                ->latest();
    }
}