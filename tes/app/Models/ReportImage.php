<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Storage;

class ReportImage extends Model
{
    use HasFactory;

    protected $fillable = [
        'report_id',
        'image_path',
    ];

    /**
     * Otomatis menambahkan field 'image_url' saat model diubah jadi JSON/Array
     */
    protected $appends = ['image_url'];

    /**
     * ACCESSOR: Mengubah path mentah (reports/gallery/abc.jpg) 
     * menjadi URL lengkap (http://127.0.0.1:8000/storage/reports/gallery/abc.jpg)
     */
    public function getImageUrlAttribute()
    {
        if ($this->image_path) {
            return url(Storage::url($this->image_path));
        }
        
        return null;
    }

    /**
     * Relasi Balik: Foto gallery ini milik Laporan (Report) mana?
     */
    public function report()
    {
        return $this->belongsTo(Report::class);
    }
}