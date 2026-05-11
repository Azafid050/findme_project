<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str; // Tambahan: Import Str untuk UUID

class Notification extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'title',
        'message',
        'type',        // moderation, update, chat
        'related_id',
        'slug',
        'read_at',
    ];

    /**
     * Logic Otomatisasi Slug UUID
     * Menambahkan slug unik secara otomatis sebelum data disimpan ke database
     */
    protected static function boot()
    {
        parent::boot();

        static::creating(function ($notification) {
            // Otomatis buat slug pake UUID pas data mau disimpan
            $notification->slug = (string) Str::uuid();
        });
    }

    /**
     * Sembunyikan slug dari respons API agar UI Flutter rapi
     */
    protected $hidden = [
        'slug',
    ];

    /**
     * Casting data agar Flutter menerima tipe data yang benar
     */
    protected $casts = [
        'read_at' => 'datetime',
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
    ];

    /**
     * Relasi Balik: Notifikasi ini milik siapa?
     */
    public function user()
    {
        return $this->belongsTo(User::class);
    }
}