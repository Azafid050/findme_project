<?php

namespace App\Mail;

use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class OtpMail extends Mailable
{
    use Queueable, SerializesModels;

    // Variabel ini akan menangkap angka OTP dari Controller
    public $otp;

    /**
     * Simpan data OTP ke dalam property class
     */
    public function __construct($otp)
    {
        $this->otp = $otp;
    }

    /**
     * Atur Judul/Subjek Email
     */
    public function envelope(): Envelope
    {
        return new Envelope(
            subject: 'Kode Verifikasi FindMe Kamu',
        );
    }

    /**
     * Arahkan ke file tampilan (Blade)
     */
    public function content(): Content
    {
        return new Content(
            markdown: 'emails.otp', // Ini merujuk ke resources/views/emails/otp.blade.php
        );
    }

    public function attachments(): array
    {
        return [];
    }
}