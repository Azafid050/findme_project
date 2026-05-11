<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">

    <title>Daftar - FindMe</title>

    {{-- Fonts --}}
    <link rel="preconnect" href="https://fonts.bunny.net">
    <link href="https://fonts.bunny.net/css?family=plus-jakarta-sans:400,500,600,700,800" rel="stylesheet" />

    {{-- Tailwind CSS --}}
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    fontFamily: {
                        sans: ['Plus Jakarta Sans', 'system-ui', 'sans-serif'],
                    },
                    colors: {
                        primary: {
                            50: '#eef2ff',
                            100: '#e0e7ff',
                            200: '#c7d2fe',
                            300: '#a5b4fc',
                            400: '#818cf8',
                            500: '#6366f1',
                            600: '#4f46e5',
                            700: '#4338ca',
                            800: '#3730a3',
                            900: '#312e81',
                        }
                    }
                }
            }
        }
    </script>

    <style>
        .glass {
            background: rgba(255, 255, 255, 0.85);
            backdrop-filter: blur(16px);
            -webkit-backdrop-filter: blur(16px);
        }
        
        /* Floating Animation */
        @keyframes float {
            0%, 100% { transform: translateY(0px) rotate(0deg); }
            50% { transform: translateY(-20px) rotate(5deg); }
        }
        @keyframes float-reverse {
            0%, 100% { transform: translateY(0px) rotate(0deg); }
            50% { transform: translateY(20px) rotate(-5deg); }
        }
        @keyframes float-slow {
            0%, 100% { transform: translateY(0px) translateX(0px); }
            25% { transform: translateY(-15px) translateX(10px); }
            50% { transform: translateY(-5px) translateX(20px); }
            75% { transform: translateY(-20px) translateX(10px); }
        }
        @keyframes spin-slow {
            from { transform: rotate(0deg); }
            to { transform: rotate(360deg); }
        }
        @keyframes pulse-glow {
            0%, 100% { opacity: 0.3; transform: scale(1); }
            50% { opacity: 0.6; transform: scale(1.1); }
        }
        
        .animate-float { animation: float 6s ease-in-out infinite; }
        .animate-float-reverse { animation: float-reverse 7s ease-in-out infinite; }
        .animate-float-slow { animation: float-slow 10s ease-in-out infinite; }
        .animate-spin-slow { animation: spin-slow 20s linear infinite; }
        .animate-pulse-glow { animation: pulse-glow 4s ease-in-out infinite; }

        input:focus {
            outline: none;
            border-color: #4f46e5;
            box-shadow: 0 0 0 3px rgba(79, 70, 229, 0.1);
        }
    </style>
</head>
<body class="font-sans antialiased bg-slate-50 text-slate-900 min-h-screen overflow-x-hidden">

    {{-- Animated Background Elements --}}
    <div class="fixed inset-0 overflow-hidden pointer-events-none z-0">
        {{-- Floating Shapes --}}
        <div class="absolute top-[10%] left-[5%] w-16 h-16 bg-primary-400/15 rounded-2xl animate-float" style="animation-delay: 0s;"></div>
        <div class="absolute top-[20%] right-[10%] w-12 h-12 bg-emerald-400/15 rounded-full animate-float-reverse" style="animation-delay: 1s;"></div>
        <div class="absolute top-[40%] left-[8%] w-8 h-8 bg-amber-400/20 rounded-lg rotate-45 animate-float" style="animation-delay: 2s;"></div>
        <div class="absolute top-[15%] right-[20%] w-20 h-20 border-2 border-primary-300/20 rounded-full animate-spin-slow"></div>
        <div class="absolute top-[60%] left-[3%] w-14 h-14 bg-rose-400/15 rounded-xl animate-float-slow" style="animation-delay: 0.5s;"></div>
        <div class="absolute top-[70%] right-[5%] w-10 h-10 bg-blue-400/20 rounded-full animate-float" style="animation-delay: 1.5s;"></div>
        <div class="absolute top-[80%] left-[12%] w-6 h-6 bg-violet-400/20 rounded-md animate-float-reverse" style="animation-delay: 3s;"></div>
        <div class="absolute top-[30%] right-[8%] w-24 h-24 border border-emerald-300/15 rounded-2xl rotate-12 animate-float" style="animation-delay: 2.5s;"></div>
        <div class="absolute top-[85%] right-[15%] w-18 h-18 bg-cyan-400/15 rounded-full animate-float" style="animation-delay: 1.2s;"></div>
        
        {{-- Glowing Orbs --}}
        <div class="absolute top-[15%] left-[20%] w-40 h-40 bg-primary-500/10 rounded-full blur-3xl animate-pulse-glow"></div>
        <div class="absolute top-[50%] right-[15%] w-48 h-48 bg-emerald-500/10 rounded-full blur-3xl animate-pulse-glow" style="animation-delay: 2s;"></div>
        <div class="absolute top-[75%] left-[25%] w-36 h-36 bg-amber-500/8 rounded-full blur-2xl animate-pulse-glow" style="animation-delay: 1s;"></div>
        
        {{-- Plus Signs --}}
        <div class="absolute top-[25%] left-[15%] text-primary-300/20 text-2xl font-light animate-float" style="animation-delay: 0.8s;">+</div>
        <div class="absolute top-[55%] right-[12%] text-emerald-300/20 text-3xl font-light animate-float-reverse" style="animation-delay: 1.8s;">+</div>
        <div class="absolute top-[80%] left-[40%] text-amber-300/20 text-xl font-light animate-float" style="animation-delay: 2.8s;">+</div>
    </div>

    {{-- Main Content --}}
    <div class="relative z-10 min-h-screen flex flex-col justify-center py-12 px-4 sm:px-6 lg:px-8">
        <div class="sm:mx-auto sm:w-full sm:max-w-md">
            {{-- Logo --}}
            <a href="/" class="flex items-center justify-center gap-2 mb-8">
                <div class="w-12 h-12 bg-primary-600 rounded-2xl flex items-center justify-center shadow-lg shadow-primary-600/25">
                    <svg class="w-7 h-7 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"/>
                    </svg>
                </div>
                <span class="text-2xl font-bold text-slate-900">Find<span class="text-primary-600">Me</span></span>
            </a>

            {{-- Card --}}
            <div class="glass rounded-3xl shadow-xl shadow-slate-200/50 border border-white/50 p-8">
                <div class="text-center mb-8">
                    <h2 class="text-2xl font-bold text-slate-900">Buat Akun Baru</h2>
                    <p class="mt-2 text-sm text-slate-500">Bergabung dengan komunitas FindMe</p>
                </div>

                <form method="POST" action="{{ route('register') }}" class="space-y-5">
                    @csrf

                    {{-- Name --}}
                    <div>
                        <label for="name" class="block text-sm font-semibold text-slate-700 mb-2">Nama Lengkap</label>
                        <input id="name" type="text" name="name" value="{{ old('name') }}" required autofocus autocomplete="name"
                            class="w-full px-4 py-3 bg-white border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 transition-all duration-200"
                            placeholder="Masukkan nama lengkap">
                        @error('name')
                            <p class="mt-2 text-sm text-red-500">{{ $message }}</p>
                        @enderror
                    </div>

                    {{-- Email --}}
                    <div>
                        <label for="email" class="block text-sm font-semibold text-slate-700 mb-2">Email</label>
                        <input id="email" type="email" name="email" value="{{ old('email') }}" required autocomplete="username"
                            class="w-full px-4 py-3 bg-white border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 transition-all duration-200"
                            placeholder="nama@email.com">
                        @error('email')
                            <p class="mt-2 text-sm text-red-500">{{ $message }}</p>
                        @enderror
                    </div>

                    {{-- Phone Number --}}
                    <div>
                        <label for="phone_number" class="block text-sm font-semibold text-slate-700 mb-2">Nomor WhatsApp</label>
                        <input id="phone_number" type="text" name="phone_number" value="{{ old('phone_number') }}" required
                            class="w-full px-4 py-3 bg-white border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 transition-all duration-200"
                            placeholder="08123456789">
                        @error('phone_number')
                            <p class="mt-2 text-sm text-red-500">{{ $message }}</p>
                        @enderror
                    </div>

                    {{-- Password --}}
                    <div>
                        <label for="password" class="block text-sm font-semibold text-slate-700 mb-2">Password</label>
                        <input id="password" type="password" name="password" required autocomplete="new-password"
                            class="w-full px-4 py-3 bg-white border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 transition-all duration-200"
                            placeholder="Minimal 8 karakter">
                        @error('password')
                            <p class="mt-2 text-sm text-red-500">{{ $message }}</p>
                        @enderror
                    </div>

                    {{-- Confirm Password --}}
                    <div>
                        <label for="password_confirmation" class="block text-sm font-semibold text-slate-700 mb-2">Konfirmasi Password</label>
                        <input id="password_confirmation" type="password" name="password_confirmation" required autocomplete="new-password"
                            class="w-full px-4 py-3 bg-white border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 transition-all duration-200"
                            placeholder="Ulangi password">
                        @error('password_confirmation')
                            <p class="mt-2 text-sm text-red-500">{{ $message }}</p>
                        @enderror
                    </div>

                    {{-- Submit Button --}}
                    <button type="submit"
                        class="w-full py-3.5 bg-primary-600 text-white font-semibold rounded-xl hover:bg-primary-700 transition-all duration-200 shadow-lg shadow-primary-600/25 mt-6">
                        Daftar Sekarang
                    </button>
                </form>

                {{-- Login Link --}}
                <div class="mt-6 text-center">
                    <p class="text-sm text-slate-500">
                        Sudah punya akun?
                        <a href="{{ route('login') }}" class="font-semibold text-primary-600 hover:text-primary-700 transition-colors">
                            Masuk di sini
                        </a>
                    </p>
                </div>
            </div>

            {{-- Back to Home --}}
            <div class="mt-6 text-center">
                <a href="/" class="inline-flex items-center gap-2 text-sm text-slate-500 hover:text-slate-700 transition-colors">
                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18"/>
                    </svg>
                    Kembali ke Beranda
                </a>
            </div>
        </div>
    </div>

</body>
</html>