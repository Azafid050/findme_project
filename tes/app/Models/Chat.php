<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Chat extends Model
{
    use HasFactory;

    protected $fillable = [
        'sender_id',
        'receiver_id',
        'report_id',
        'message',
        'image_path',
        'audio_path',
        'type',
        'is_read',
        'deleted_at_sender',
        'deleted_at_receiver',
        'is_vaulted',
        'vault_pin',
        'is_muted',
        'disappearing_duration',
        'is_deleted',
    ];

    /**
     * Relasi ke User sebagai Pengirim
     */
    public function sender()
    {
        return $this->belongsTo(User::class, 'sender_id');
    }

    /**
     * Relasi ke User sebagai Penerima
     */
    public function receiver()
    {
        return $this->belongsTo(User::class, 'receiver_id');
    }

    /**
     * Relasi ke Laporan yang sedang dibahas di chat ini
     */
    public function report()
    {
        return $this->belongsTo(Report::class);
    }

    /**
     * Casting is_read agar di Flutter terbaca sebagai Boolean
     */
    protected $casts = [
        'is_read' => 'boolean',
        'is_vaulted' => 'boolean',
        'is_muted' => 'boolean',
        'is_deleted' => 'boolean',
    ];

    protected $appends = ['image_url', 'audio_url'];

    public function getImageUrlAttribute()
    {
        return $this->image_path ? asset('storage/' . $this->image_path) : null;
    }

    public function getAudioUrlAttribute()
    {
        if (!$this->audio_path) return null;
        $filename = basename($this->audio_path);
        // Menggunakan route helper agar Laravel otomatis memberikan prefix /api/
        return route('audio.proxy', ['filename' => $filename]);
    }
}