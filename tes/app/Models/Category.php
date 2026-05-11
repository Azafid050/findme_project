<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Category extends Model
{
    use HasFactory;

    /**
     * Kolom yang dapat diisi.
     */
    protected $fillable = [
        'name',
        'slug',
        'icon_path', 
    ];

    /**
     * Kita hanya sembunyikan timestamp agar JSON lebih ramping.
     * Slug HARUS muncul supaya Flutter tahu 'key' untuk filter laporan.
     */
    protected $hidden = [
        'created_at',
        'updated_at',
    ];

    /**
     * Menggunakan slug sebagai identitas di URL/Routing.
     */
    public function getRouteKeyName()
    {
        return 'slug';
    }

    /**
     * Relasi ke Model Report.
     */
    public function reports()
    {
        return $this->hasMany(Report::class);
    }
}