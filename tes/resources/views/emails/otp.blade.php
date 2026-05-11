<x-mail::message>
# Halo Pengguna FindMe!

Terima kasih telah bergabung. Gunakan kode OTP di bawah ini untuk memverifikasi akun Anda atau melakukan login:

<x-mail::panel>
# {{ $otp }}
</x-mail::panel>

Kode ini akan kadaluarsa dalam waktu **5 menit**. Mohon jangan memberikan kode ini kepada siapapun demi keamanan akun Anda.

Jika Anda tidak merasa meminta kode ini, silakan abaikan email ini.

Terima kasih,<br>
Tim Admin {{ config('app.name') }}
</x-mail::message>