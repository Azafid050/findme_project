<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Storage;

class ReportUpdate extends Model
{
    use HasFactory;

    protected $fillable = [
        'report_id',
        'user_id',
        'update_description',
        'location_name',
        'latitude',      // TAMBAHAN: Koordinat GPS
        'longitude',     // TAMBAHAN: Koordinat GPS
        'image_path',
        'status',        // pending, valid, invalid
    ];

    /**
     * Otomatis melampirkan URL foto saat dikirim ke API
     */
    protected $appends = ['image_url'];

    /**
     * Pastikan status dan tanggal memiliki tipe data yang benar
     */
    protected $casts = [
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
        'latitude'   => 'float', // Cast ke float agar presisi saat di Flutter
        'longitude'  => 'float', // Cast ke float agar presisi saat di Flutter
    ];

    /**
     * ACCESSOR: Membuat URL lengkap untuk foto penampakan
     */
    public function getImageUrlAttribute()
    {
        if ($this->image_path) {
            // Menggunakan asset() lebih aman untuk local development
            return asset('storage/' . $this->image_path);
        }
        
        return null; 
    }

    /**
     * Relasi balik ke Laporan Utama
     */
    public function report()
    {
        return $this->belongsTo(Report::class);
    }

    /**
     * Relasi ke User yang memberikan info penampakan
     */
    public function user()
    {
        return $this->belongsTo(User::class);
    }
}