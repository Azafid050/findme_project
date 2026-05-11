<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Password;
use Illuminate\Support\Str;
use Illuminate\Auth\Events\PasswordReset;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Http;
use Carbon\Carbon;

class AuthController extends Controller
{
    /**
     * Registrasi User Baru (Tanpa Token Langsung)
     */
    public function register(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|unique:users',
            'password' => 'required|string|min:8|confirmed',
            'phone_number' => 'required|string|max:15',
            'fcm_token' => 'nullable|string', 
        ]);

        // --- START: LOGIC SLUG OTOMATIS ---
        $baseSlug = Str::slug($request->name);
        $slug = $baseSlug;
        
        $count = User::where('slug', 'LIKE', "{$baseSlug}%")->count();
        if ($count > 0) {
            $slug = $baseSlug . '-' . ($count + 1);
        }
        // --- END: LOGIC SLUG OTOMATIS ---

        $user = User::create([
            'name' => $request->name,
            'slug' => $slug,
            'email' => $request->email,
            'password' => Hash::make($request->password),
            'phone_number' => $request->phone_number,
            'fcm_token' => $request->fcm_token, 
            'role' => 'user',
            'is_banned' => false,
        ]);

        // Token dihapus dari sini agar user wajib verifikasi OTP dulu
        return response()->json([
            'success' => true,
            'message' => 'Registrasi Berhasil. Silakan verifikasi akun Anda melalui OTP.',
            'user' => $user, 
        ], 201);
    }

    /**
     * Login User (Tanpa Token Langsung - Menunggu OTP)
     */
    public function login(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
            'password' => 'required',
            'fcm_token' => 'nullable|string', 
        ]);

        $user = User::where('email', $request->email)->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Email atau password salah'
            ], 401);
        }

        if ($user->is_banned) {
            return response()->json([
                'success' => false,
                'message' => 'Akun Anda ditangguhkan.'
            ], 403);
        }

        if ($request->has('fcm_token')) {
            $user->update(['fcm_token' => $request->fcm_token]);
        }

        // Token dihapus dari sini agar sesuai desain "Is that you?" kamu
        return response()->json([
            'success' => true,
            'message' => 'Kredensial benar. Silakan lakukan verifikasi OTP.',
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'avatar' => $user->avatar,
                'phone_number' => $user->phone_number
            ],
        ]);
    }

    /**
     * REQUEST OTP (Gmail / WhatsApp)
     */
    public function requestOtp(Request $request)
    {
        $request->validate([
            'identifier' => 'required', // Bisa email atau phone_number
            'method' => 'required|in:gmail,whatsapp',
        ]);

        $user = User::where('email', $request->identifier)
                    ->orWhere('phone_number', $request->identifier)
                    ->first();

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'User tidak ditemukan'
            ], 404);
        }

        $otp = rand(1000, 9999);
        
        $user->update([
            'otp_code' => $otp,
            'otp_expires_at' => Carbon::now()->addMinutes(5),
            'otp_method' => $request->method,
        ]);

        if ($request->method == 'gmail') {
            Mail::to($user->email)->send(new \App\Mail\OtpMail($otp));
            $msg = 'OTP berhasil dikirim ke Email';
        } else {
            Http::withHeaders([
                'Authorization' => env('FONNTE_TOKEN'), 
            ])->post('https://api.fonnte.com/send', [
                'target' => $user->phone_number,
                'message' => "Kode OTP FindMe kamu: $otp. Berlaku 5 menit.",
            ]);
            $msg = 'OTP berhasil dikirim ke WhatsApp';
        }

        return response()->json([
            'success' => true,
            'message' => $msg
        ]);
    }

    /**
     * VERIFIKASI OTP (Satu-satunya sumber Token Bearer)
     */
    public function verifyOtp(Request $request)
    {
        $request->validate([
            'identifier' => 'required',
            'otp_code' => 'required|numeric',
        ]);

        $user = User::where(function($query) use ($request) {
                        $query->where('email', $request->identifier)
                              ->orWhere('phone_number', $request->identifier);
                    })
                    ->where('otp_code', $request->otp_code)
                    ->first();

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Kode OTP salah'
            ], 422);
        }

        if ($user->otp_expires_at && $user->otp_expires_at->isPast()) {
            return response()->json([
                'success' => false, 
                'message' => 'Kode OTP sudah kadaluarsa'
            ], 422);
        }

        $user->update([
            'otp_code' => null, 
            'otp_expires_at' => null,
            'email_verified_at' => now()
        ]);

        // Token dibuat di sini setelah verifikasi sukses
        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Verifikasi berhasil',
            'token' => $token,
            'user' => $user
        ]);
    }

    /**
     * UPDATE PROFIL USER
     */
    public function updateProfile(Request $request)
    {
        $user = Auth::user();

        $request->validate([
            'name' => 'nullable|string|max:255',
            'phone_number' => 'nullable|string|max:15',
            'avatar' => 'nullable|image|mimes:jpeg,png,jpg|max:2048', 
        ]);

        if ($request->has('name')) $user->name = $request->name;
        if ($request->has('phone_number')) $user->phone_number = $request->phone_number;

        if ($request->hasFile('avatar')) {
            if ($user->avatar && Storage::disk('public')->exists($user->avatar)) {
                Storage::disk('public')->delete($user->avatar);
            }
            $path = $request->file('avatar')->store('avatars', 'public');
            $user->avatar = $path;
        }

        $user->save();

        return response()->json([
            'success' => true,
            'message' => 'Profil berhasil diperbarui',
            'user' => $user
        ]);
    }

    /**
     * TAMPILKAN PROFIL USER
     */
    public function showProfile(User $user)
    {
        return response()->json([
            'success' => true,
            'message' => 'Data profil berhasil dimuat',
            'data' => $user->load('reports')
        ]);
    }

    /**
     * Kirim Link Reset Password
     */
    public function sendResetLinkEmail(Request $request)
    {
        $request->validate(['email' => 'required|email']);

        $status = Password::sendResetLink($request->only('email'));

        return $status === Password::RESET_LINK_SENT
            ? response()->json(['success' => true, 'message' => 'Link reset password telah dikirim ke email.'])
            : response()->json(['success' => false, 'message' => 'Gagal mengirim email reset.'], 400);
    }

    /**
     * Eksekusi Reset Password
     */
    public function resetPassword(Request $request)
    {
        $request->validate([
            'token' => 'required',
            'email' => 'required|email',
            'password' => 'required|min:8|confirmed',
        ]);

        $status = Password::reset(
            $request->only('email', 'password', 'password_confirmation', 'token'),
            function ($user, $password) {
                $user->forceFill([
                    'password' => Hash::make($password)
                ])->setRememberToken(Str::random(60))->save();

                event(new PasswordReset($user));
            }
        );

        return $status === Password::PASSWORD_RESET
            ? response()->json(['success' => true, 'message' => 'Password berhasil diubah.'])
            : response()->json(['success' => false, 'message' => 'Gagal mengubah password (token mungkin expired).'], 400);
    }

    /**
     * Logout
     */
    public function logout(Request $request)
    {
        $user = $request->user();
        $user->update(['fcm_token' => null]);
        
        $user->currentAccessToken()->delete();

        return response()->json([
            'success' => true,
            'message' => 'Berhasil logout'
        ]);
    }

    public function updateFcmToken(Request $request)
    {
        $request->validate([
            'fcm_token' => 'required|string',
        ]);

        $user = Auth::user();
        $user->update(['fcm_token' => $request->fcm_token]);

        return response()->json([
            'success' => true,
            'message' => 'FCM Token updated successfully',
        ]);
    }
}