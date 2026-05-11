<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Portal admin FindMe untuk mengelola laporan kehilangan dan temuan barang, orang, dan hewan dari komunitas.">
    <title>FindMe | Portal Admin - Kelola Laporan Komunitas</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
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
                            950: '#1e1b4b',
                        }
                    }
                }
            }
        }
    </script>
    <style>
        .glass {
            background: rgba(255, 255, 255, 0.8);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
        }
        .gradient-text {
            background: linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        .hero-gradient {
            background: radial-gradient(ellipse 80% 50% at 50% -20%, rgba(99, 102, 241, 0.15), transparent);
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
        @keyframes move-right {
            0%, 100% { transform: translateX(0px); }
            50% { transform: translateX(30px); }
        }
        @keyframes move-diagonal {
            0%, 100% { transform: translate(0px, 0px); }
            50% { transform: translate(20px, -20px); }
        }
        
        .animate-float { animation: float 6s ease-in-out infinite; }
        .animate-float-reverse { animation: float-reverse 7s ease-in-out infinite; }
        .animate-float-slow { animation: float-slow 10s ease-in-out infinite; }
        .animate-spin-slow { animation: spin-slow 20s linear infinite; }
        .animate-pulse-glow { animation: pulse-glow 4s ease-in-out infinite; }
        .animate-move-right { animation: move-right 8s ease-in-out infinite; }
        .animate-move-diagonal { animation: move-diagonal 9s ease-in-out infinite; }
    </style>
</head>
<body class="font-sans antialiased bg-slate-50 text-slate-900 overflow-x-hidden">

    {{-- Global Animated Background Elements (Full Page) --}}
    <div class="fixed inset-0 overflow-hidden pointer-events-none z-0">
        {{-- Floating Shapes - Spread across entire viewport --}}
        <div class="absolute top-[5%] left-[5%] w-16 h-16 bg-primary-400/15 rounded-2xl animate-float" style="animation-delay: 0s;"></div>
        <div class="absolute top-[15%] right-[10%] w-12 h-12 bg-emerald-400/15 rounded-full animate-float-reverse" style="animation-delay: 1s;"></div>
        <div class="absolute top-[25%] left-[15%] w-8 h-8 bg-amber-400/20 rounded-lg rotate-45 animate-float" style="animation-delay: 2s;"></div>
        <div class="absolute top-[10%] right-[20%] w-20 h-20 border-2 border-primary-300/20 rounded-full animate-spin-slow"></div>
        <div class="absolute top-[35%] left-[3%] w-14 h-14 bg-rose-400/15 rounded-xl animate-float-slow" style="animation-delay: 0.5s;"></div>
        <div class="absolute top-[40%] right-[5%] w-10 h-10 bg-blue-400/20 rounded-full animate-move-diagonal" style="animation-delay: 1.5s;"></div>
        <div class="absolute top-[50%] left-[8%] w-6 h-6 bg-violet-400/20 rounded-md animate-float-reverse" style="animation-delay: 3s;"></div>
        <div class="absolute top-[55%] right-[12%] w-24 h-24 border border-emerald-300/15 rounded-2xl rotate-12 animate-float" style="animation-delay: 2.5s;"></div>
        <div class="absolute top-[65%] left-[12%] w-18 h-18 bg-cyan-400/15 rounded-full animate-float" style="animation-delay: 1.2s;"></div>
        <div class="absolute top-[70%] right-[8%] w-14 h-14 bg-pink-400/15 rounded-xl animate-float-reverse" style="animation-delay: 2.2s;"></div>
        <div class="absolute top-[80%] left-[6%] w-10 h-10 bg-indigo-400/20 rounded-lg rotate-45 animate-float-slow" style="animation-delay: 0.8s;"></div>
        <div class="absolute top-[85%] right-[15%] w-16 h-16 border-2 border-amber-300/15 rounded-full animate-spin-slow" style="animation-delay: 5s;"></div>
        <div class="absolute top-[90%] left-[20%] w-8 h-8 bg-teal-400/20 rounded-full animate-move-diagonal" style="animation-delay: 3.5s;"></div>
        
        {{-- Glowing Orbs - Distributed vertically --}}
        <div class="absolute top-[10%] left-[25%] w-40 h-40 bg-primary-500/8 rounded-full blur-3xl animate-pulse-glow"></div>
        <div class="absolute top-[30%] right-[15%] w-48 h-48 bg-emerald-500/8 rounded-full blur-3xl animate-pulse-glow" style="animation-delay: 2s;"></div>
        <div class="absolute top-[50%] left-[10%] w-36 h-36 bg-amber-500/8 rounded-full blur-2xl animate-pulse-glow" style="animation-delay: 1s;"></div>
        <div class="absolute top-[70%] right-[20%] w-44 h-44 bg-rose-500/8 rounded-full blur-3xl animate-pulse-glow" style="animation-delay: 3s;"></div>
        <div class="absolute top-[85%] left-[30%] w-32 h-32 bg-violet-500/8 rounded-full blur-2xl animate-pulse-glow" style="animation-delay: 1.5s;"></div>
        
        {{-- Decorative SVG Lines --}}
        <svg class="absolute top-[8%] left-[35%] w-32 h-32 text-primary-300/15 animate-move-right" viewBox="0 0 100 100" fill="none">
            <path d="M10 50 Q 50 10, 90 50 T 170 50" stroke="currentColor" stroke-width="2" fill="none"/>
        </svg>
        <svg class="absolute top-[45%] right-[25%] w-28 h-28 text-emerald-300/15 animate-float" viewBox="0 0 100 100" fill="none">
            <circle cx="50" cy="50" r="40" stroke="currentColor" stroke-width="1.5" fill="none" stroke-dasharray="10 5"/>
        </svg>
        <svg class="absolute top-[75%] left-[40%] w-24 h-24 text-amber-300/15 animate-float-reverse" viewBox="0 0 100 100" fill="none">
            <path d="M20 20 L80 20 L80 80 L20 80 Z" stroke="currentColor" stroke-width="1.5" fill="none" stroke-dasharray="8 4"/>
        </svg>
        
        {{-- Dot Patterns --}}
        <div class="absolute top-[20%] right-[35%] flex gap-2 animate-float" style="animation-delay: 1.5s;">
            <div class="w-2 h-2 bg-primary-400/30 rounded-full"></div>
            <div class="w-2 h-2 bg-primary-400/20 rounded-full"></div>
            <div class="w-2 h-2 bg-primary-400/10 rounded-full"></div>
        </div>
        <div class="absolute top-[60%] left-[25%] flex gap-2 animate-float-reverse" style="animation-delay: 2s;">
            <div class="w-2 h-2 bg-emerald-400/30 rounded-full"></div>
            <div class="w-2 h-2 bg-emerald-400/20 rounded-full"></div>
            <div class="w-2 h-2 bg-emerald-400/10 rounded-full"></div>
        </div>
        <div class="absolute top-[88%] right-[30%] flex gap-2 animate-float" style="animation-delay: 2.5s;">
            <div class="w-2 h-2 bg-rose-400/30 rounded-full"></div>
            <div class="w-2 h-2 bg-rose-400/20 rounded-full"></div>
            <div class="w-2 h-2 bg-rose-400/10 rounded-full"></div>
        </div>
        
        {{-- Plus Signs --}}
        <div class="absolute top-[12%] left-[45%] text-primary-300/20 text-2xl font-light animate-float" style="animation-delay: 0.8s;">+</div>
        <div class="absolute top-[38%] right-[8%] text-emerald-300/20 text-3xl font-light animate-float-reverse" style="animation-delay: 1.8s;">+</div>
        <div class="absolute top-[58%] left-[4%] text-amber-300/20 text-xl font-light animate-float" style="animation-delay: 2.8s;">+</div>
        <div class="absolute top-[78%] right-[40%] text-rose-300/20 text-2xl font-light animate-float-reverse" style="animation-delay: 3.2s;">+</div>
        <div class="absolute top-[92%] left-[50%] text-violet-300/20 text-xl font-light animate-float" style="animation-delay: 1.2s;">+</div>
    </div>

    {{-- Navbar --}}
    <nav class="fixed top-0 left-0 right-0 z-50 glass border-b border-slate-200/50">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="flex items-center justify-between h-16">
                {{-- Logo --}}
                <a href="/" class="flex items-center gap-2">
                    <div class="w-9 h-9 bg-primary-600 rounded-xl flex items-center justify-center">
                        <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"/>
                        </svg>
                    </div>
                    <span class="text-xl font-bold text-slate-900">Find<span class="text-primary-600">Me</span></span>
                </a>

                {{-- Nav Links Desktop --}}
                <div class="hidden md:flex items-center justify-center gap-8 absolute left-1/2 -translate-x-1/2">
                    <a href="#fitur" class="text-sm font-medium text-slate-600 hover:text-primary-600 transition-colors">Fitur</a>
                    <a href="#tentang" class="text-sm font-medium text-slate-600 hover:text-primary-600 transition-colors">Tentang</a>
                    <a href="#kontak" class="text-sm font-medium text-slate-600 hover:text-primary-600 transition-colors">Kontak</a>
                </div>

                {{-- CTA Button --}}
                <div class="flex items-center gap-3">
                    <a href="{{ route('register') }}" class="hidden sm:inline-flex px-5 py-2.5 bg-[#1b1b18] text-white text-sm font-bold rounded-xl hover:bg-primary-600 transition-all shadow-lg">
                        Gabung
                    </a>
                    <a href="{{ route('login') }}" class="hidden sm:inline-flex items-center gap-2 px-5 py-2.5 bg-primary-600 text-white text-sm font-semibold rounded-xl hover:bg-primary-700 transition-colors shadow-lg shadow-primary-600/25">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 16l-4-4m0 0l4-4m-4 4h14m-5 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h7a3 3 0 013 3v1"/>
                        </svg>
                        Masuk Admin
                    </a>
                    {{-- Mobile Menu Button --}}
                    <button id="mobile-menu-btn" class="md:hidden p-2 rounded-lg hover:bg-slate-100 transition-colors">
                        <svg class="w-6 h-6 text-slate-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16"/>
                        </svg>
                    </button>
                </div>
            </div>
        </div>

        {{-- Mobile Menu --}}
        <div id="mobile-menu" class="hidden md:hidden border-t border-slate-200/50 bg-white">
            <div class="px-4 py-4 space-y-3">
                <a href="#fitur" class="block px-4 py-2 text-sm font-medium text-slate-600 hover:bg-slate-100 rounded-lg">Fitur</a>
                <a href="#tentang" class="block px-4 py-2 text-sm font-medium text-slate-600 hover:bg-slate-100 rounded-lg">Tentang</a>
                <a href="#kontak" class="block px-4 py-2 text-sm font-medium text-slate-600 hover:bg-slate-100 rounded-lg">Kontak</a>
                <a href="{{ route('register') }}" class="block px-4 py-2 text-sm font-bold text-white bg-[#1b1b18] rounded-lg text-center hover:bg-primary-600 transition-all">Gabung</a>
                <a href="{{ route('login') }}" class="block px-4 py-2 text-sm font-semibold text-white bg-primary-600 rounded-lg text-center">Masuk Admin</a>
            </div>
        </div>
    </nav>

    {{-- Hero Section --}}
    <section class="relative pt-32 pb-20 lg:pt-40 lg:pb-32 hero-gradient overflow-hidden z-10">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative">
            <div class="text-center max-w-4xl mx-auto">
                {{-- Badge --}}
                <div class="inline-flex items-center gap-2 px-4 py-2 bg-primary-100 text-primary-700 rounded-full text-sm font-medium mb-6">
                    <span class="w-2 h-2 bg-primary-500 rounded-full animate-pulse"></span>
                    Portal Admin FindMe
                </div>

                {{-- Headline --}}
                <h1 class="text-4xl sm:text-5xl lg:text-6xl font-extrabold text-slate-900 leading-tight mb-6 text-balance">
                    Kelola Laporan
                    <span class="gradient-text">Komunitas</span>
                    dengan Mudah
                </h1>

                {{-- Subheadline --}}
                <p class="text-lg sm:text-xl text-slate-600 max-w-2xl mx-auto mb-10 leading-relaxed text-pretty">
                    Platform pencarian berbasis komunitas untuk barang hilang, orang hilang, dan hewan hilang. 
                    Verifikasi dan moderasi laporan dari pengguna dengan cepat dan efisien.
                </p>

                {{-- CTA Buttons --}}
                <div class="flex flex-col sm:flex-row items-center justify-center gap-4">
                    <a href="{{ route('login') ?? '/login' }}" class="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-8 py-4 bg-primary-600 text-white font-semibold rounded-2xl hover:bg-primary-700 transition-all shadow-xl shadow-primary-600/30 hover:shadow-2xl hover:shadow-primary-600/40 hover:-translate-y-0.5">
                        <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z"/>
                        </svg>
                        Masuk ke Dashboard
                    </a>
                    <a href="#fitur" class="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-8 py-4 bg-white text-slate-700 font-semibold rounded-2xl border border-slate-200 hover:border-slate-300 hover:bg-slate-50 transition-all">
                        Pelajari Lebih Lanjut
                        <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"/>
                        </svg>
                    </a>
                </div>
            </div>

            {{-- Feature Cards --}}
            <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mt-20">
                {{-- Card 1 --}}
                <div class="bg-white rounded-2xl p-6 border border-slate-200 shadow-sm hover:shadow-lg hover:border-primary-200 transition-all group">
                    <div class="w-12 h-12 bg-primary-100 rounded-xl flex items-center justify-center mb-4 group-hover:bg-primary-600 transition-colors">
                        <svg class="w-6 h-6 text-primary-600 group-hover:text-white transition-colors" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                        </svg>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900 mb-2">Verifikasi Laporan</h3>
                    <p class="text-slate-600 text-sm leading-relaxed">Cek keaslian setiap laporan dari komunitas. Pastikan laporan valid dan bukan spam.</p>
                </div>

                {{-- Card 2 --}}
                <div class="bg-white rounded-2xl p-6 border border-slate-200 shadow-sm hover:shadow-lg hover:border-emerald-200 transition-all group">
                    <div class="w-12 h-12 bg-emerald-100 rounded-xl flex items-center justify-center mb-4 group-hover:bg-emerald-600 transition-colors">
                        <svg class="w-6 h-6 text-emerald-600 group-hover:text-white transition-colors" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/>
                        </svg>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900 mb-2">Approve & Reject</h3>
                    <p class="text-slate-600 text-sm leading-relaxed">Setujui laporan yang valid atau tolak laporan yang tidak sesuai dengan ketentuan.</p>
                </div>

                {{-- Card 3 --}}
                <div class="bg-white rounded-2xl p-6 border border-slate-200 shadow-sm hover:shadow-lg hover:border-rose-200 transition-all group">
                    <div class="w-12 h-12 bg-rose-100 rounded-xl flex items-center justify-center mb-4 group-hover:bg-rose-600 transition-colors">
                        <svg class="w-6 h-6 text-rose-600 group-hover:text-white transition-colors" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M18.364 18.364A9 9 0 005.636 5.636m12.728 12.728A9 9 0 015.636 5.636m12.728 12.728L5.636 5.636"/>
                        </svg>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900 mb-2">Ban & Moderasi User</h3>
                    <p class="text-slate-600 text-sm leading-relaxed">Kelola dan banned user yang melanggar. Jaga komunitas tetap aman dan terpercaya.</p>
                </div>
            </div>
        </div>

    </section>

    {{-- Kategori Section --}}
    <section id="tentang" class="py-20 lg:py-28 bg-white/80 backdrop-blur-sm relative z-10">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="text-center max-w-3xl mx-auto mb-16">
                <span class="inline-block px-4 py-1.5 bg-primary-100 text-primary-700 rounded-full text-sm font-medium mb-4">Kategori Pencarian</span>
                <h2 class="text-3xl sm:text-4xl font-extrabold text-slate-900 mb-4 text-balance">Tiga Kategori Utama yang Dikelola</h2>
                <p class="text-lg text-slate-600 text-pretty">Kelola laporan kehilangan dan temuan dalam tiga kategori berbeda dari komunitas.</p>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-3 gap-8">
                {{-- Barang --}}
                <div class="relative bg-gradient-to-br from-blue-50 to-blue-100/50 rounded-3xl p-8 border border-blue-200/50 overflow-hidden group">
                    <div class="absolute top-0 right-0 w-32 h-32 bg-blue-200 rounded-full -translate-y-1/2 translate-x-1/2 opacity-50 group-hover:scale-150 transition-transform duration-500"></div>
                    <div class="relative">
                        <div class="w-16 h-16 bg-blue-500 rounded-2xl flex items-center justify-center mb-6 shadow-lg shadow-blue-500/30">
                            <svg class="w-8 h-8 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"/>
                            </svg>
                        </div>
                        <h3 class="text-2xl font-bold text-slate-900 mb-3">Barang</h3>
                        <p class="text-slate-600 leading-relaxed mb-4">Laporan kehilangan atau temuan barang seperti dompet, handphone, kunci, dokumen, dan lainnya.</p>
                        <div class="flex flex-wrap gap-2">
                            <span class="px-3 py-1 bg-blue-200/50 text-blue-700 text-xs font-medium rounded-full">Elektronik</span>
                            <span class="px-3 py-1 bg-blue-200/50 text-blue-700 text-xs font-medium rounded-full">Dokumen</span>
                            <span class="px-3 py-1 bg-blue-200/50 text-blue-700 text-xs font-medium rounded-full">Aksesoris</span>
                        </div>
                    </div>
                </div>

                {{-- Orang --}}
                <div class="relative bg-gradient-to-br from-amber-50 to-amber-100/50 rounded-3xl p-8 border border-amber-200/50 overflow-hidden group">
                    <div class="absolute top-0 right-0 w-32 h-32 bg-amber-200 rounded-full -translate-y-1/2 translate-x-1/2 opacity-50 group-hover:scale-150 transition-transform duration-500"></div>
                    <div class="relative">
                        <div class="w-16 h-16 bg-amber-500 rounded-2xl flex items-center justify-center mb-6 shadow-lg shadow-amber-500/30">
                            <svg class="w-8 h-8 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"/>
                            </svg>
                        </div>
                        <h3 class="text-2xl font-bold text-slate-900 mb-3">Orang</h3>
                        <p class="text-slate-600 leading-relaxed mb-4">Laporan orang hilang atau ditemukan. Bantu keluarga menemukan anggota keluarga yang terpisah.</p>
                        <div class="flex flex-wrap gap-2">
                            <span class="px-3 py-1 bg-amber-200/50 text-amber-700 text-xs font-medium rounded-full">Anak</span>
                            <span class="px-3 py-1 bg-amber-200/50 text-amber-700 text-xs font-medium rounded-full">Dewasa</span>
                            <span class="px-3 py-1 bg-amber-200/50 text-amber-700 text-xs font-medium rounded-full">Lansia</span>
                        </div>
                    </div>
                </div>

                {{-- Hewan --}}
                <div class="relative bg-gradient-to-br from-emerald-50 to-emerald-100/50 rounded-3xl p-8 border border-emerald-200/50 overflow-hidden group">
                    <div class="absolute top-0 right-0 w-32 h-32 bg-emerald-200 rounded-full -translate-y-1/2 translate-x-1/2 opacity-50 group-hover:scale-150 transition-transform duration-500"></div>
                    <div class="relative">
                        <div class="w-16 h-16 bg-emerald-500 rounded-2xl flex items-center justify-center mb-6 shadow-lg shadow-emerald-500/30">
                            <svg class="w-8 h-8 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4.318 6.318a4.5 4.5 0 000 6.364L12 20.364l7.682-7.682a4.5 4.5 0 00-6.364-6.364L12 7.636l-1.318-1.318a4.5 4.5 0 00-6.364 0z"/>
                            </svg>
                        </div>
                        <h3 class="text-2xl font-bold text-slate-900 mb-3">Hewan</h3>
                        <p class="text-slate-600 leading-relaxed mb-4">Laporan hewan peliharaan hilang atau ditemukan. Satukan kembali hewan dengan pemiliknya.</p>
                        <div class="flex flex-wrap gap-2">
                            <span class="px-3 py-1 bg-emerald-200/50 text-emerald-700 text-xs font-medium rounded-full">Kucing</span>
                            <span class="px-3 py-1 bg-emerald-200/50 text-emerald-700 text-xs font-medium rounded-full">Anjing</span>
                            <span class="px-3 py-1 bg-emerald-200/50 text-emerald-700 text-xs font-medium rounded-full">Lainnya</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    {{-- Fitur Admin Section --}}
    <section id="fitur" class="py-20 lg:py-28 bg-slate-50/80 backdrop-blur-sm relative z-10">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="text-center max-w-3xl mx-auto mb-16">
                <span class="inline-block px-4 py-1.5 bg-primary-100 text-primary-700 rounded-full text-sm font-medium mb-4">Fitur Admin</span>
                <h2 class="text-3xl sm:text-4xl font-extrabold text-slate-900 mb-4 text-balance">Kelola Semua Laporan dengan Mudah</h2>
                <p class="text-lg text-slate-600 text-pretty">Fitur lengkap untuk memverifikasi, memoderasi, dan mengelola laporan dari komunitas.</p>
            </div>

            <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
                {{-- Feature 1 --}}
                <div class="bg-white rounded-2xl p-6 border border-slate-200 hover:shadow-lg transition-shadow">
                    <div class="w-12 h-12 bg-primary-100 rounded-xl flex items-center justify-center mb-4">
                        <svg class="w-6 h-6 text-primary-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-6 9l2 2 4-4"/>
                        </svg>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900 mb-2">Review Laporan</h3>
                    <p class="text-slate-600 text-sm leading-relaxed">Lihat detail lengkap setiap laporan dan verifikasi keaslian informasi yang diberikan pengguna.</p>
                </div>

                {{-- Feature 2 --}}
                <div class="bg-white rounded-2xl p-6 border border-slate-200 hover:shadow-lg transition-shadow">
                    <div class="w-12 h-12 bg-emerald-100 rounded-xl flex items-center justify-center mb-4">
                        <svg class="w-6 h-6 text-emerald-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                        </svg>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900 mb-2">Approve Laporan</h3>
                    <p class="text-slate-600 text-sm leading-relaxed">Setujui laporan yang valid dan ubah status dari pending menjadi approved untuk ditampilkan.</p>
                </div>

                {{-- Feature 3 --}}
                <div class="bg-white rounded-2xl p-6 border border-slate-200 hover:shadow-lg transition-shadow">
                    <div class="w-12 h-12 bg-rose-100 rounded-xl flex items-center justify-center mb-4">
                        <svg class="w-6 h-6 text-rose-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 14l2-2m0 0l2-2m-2 2l-2-2m2 2l2 2m7-2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                        </svg>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900 mb-2">Reject Laporan</h3>
                    <p class="text-slate-600 text-sm leading-relaxed">Tolak laporan yang tidak valid, spam, atau tidak sesuai dengan ketentuan komunitas.</p>
                </div>

                {{-- Feature 4 --}}
                <div class="bg-white rounded-2xl p-6 border border-slate-200 hover:shadow-lg transition-shadow">
                    <div class="w-12 h-12 bg-amber-100 rounded-xl flex items-center justify-center mb-4">
                        <svg class="w-6 h-6 text-amber-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"/>
                        </svg>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900 mb-2">Deteksi Spam</h3>
                    <p class="text-slate-600 text-sm leading-relaxed">Identifikasi dan tangani laporan spam atau duplikat untuk menjaga kualitas platform.</p>
                </div>

                {{-- Feature 5 --}}
                <div class="bg-white rounded-2xl p-6 border border-slate-200 hover:shadow-lg transition-shadow">
                    <div class="w-12 h-12 bg-red-100 rounded-xl flex items-center justify-center mb-4">
                        <svg class="w-6 h-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M18.364 18.364A9 9 0 005.636 5.636m12.728 12.728A9 9 0 015.636 5.636m12.728 12.728L5.636 5.636"/>
                        </svg>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900 mb-2">Ban User</h3>
                    <p class="text-slate-600 text-sm leading-relaxed">Banned user yang melanggar aturan secara serius untuk menjaga keamanan komunitas.</p>
                </div>

                {{-- Feature 6 --}}
                <div class="bg-white rounded-2xl p-6 border border-slate-200 hover:shadow-lg transition-shadow">
                    <div class="w-12 h-12 bg-sky-100 rounded-xl flex items-center justify-center mb-4">
                        <svg class="w-6 h-6 text-sky-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"/>
                        </svg>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900 mb-2">Unban User</h3>
                    <p class="text-slate-600 text-sm leading-relaxed">Kembalikan akses user yang sebelumnya di-ban setelah verifikasi ulang.</p>
                </div>
            </div>
        </div>
    </section>

    {{-- CTA Section --}}
    <section class="py-20 lg:py-28 bg-primary-600 relative overflow-hidden z-10">
        <div class="absolute inset-0 bg-gradient-to-br from-primary-600 via-primary-700 to-primary-800"></div>
        <div class="absolute top-0 left-0 w-96 h-96 bg-white rounded-full -translate-x-1/2 -translate-y-1/2 opacity-5"></div>
        <div class="absolute bottom-0 right-0 w-96 h-96 bg-white rounded-full translate-x-1/2 translate-y-1/2 opacity-5"></div>
        
        <div class="relative max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 text-center">
            <h2 class="text-3xl sm:text-4xl lg:text-5xl font-extrabold text-white mb-6 text-balance">
                Siap Mengelola Laporan Komunitas?
            </h2>
            <p class="text-lg sm:text-xl text-primary-100 max-w-2xl mx-auto mb-10 text-pretty">
                Masuk ke dashboard admin dan mulai verifikasi laporan dari pengguna FindMe.
            </p>
            <a href="{{ route('login') ?? '/login' }}" class="inline-flex items-center gap-3 px-8 py-4 bg-white text-primary-700 font-bold rounded-2xl hover:bg-primary-50 transition-all shadow-xl hover:shadow-2xl hover:-translate-y-0.5">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 16l-4-4m0 0l4-4m-4 4h14m-5 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h7a3 3 0 013 3v1"/>
                </svg>
                Masuk ke Dashboard Admin
            </a>
        </div>
    </section>

    {{-- Footer --}}
    <footer id="kontak" class="bg-slate-900 text-slate-400 py-12 relative z-10">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="flex flex-col items-center gap-6 text-center">
                {{-- Logo --}}
                <div class="flex items-center gap-2">
                    <div class="w-9 h-9 bg-primary-600 rounded-xl flex items-center justify-center">
                        <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"/>
                        </svg>
                    </div>
                    <span class="text-xl font-bold text-white">Find<span class="text-primary-400">Me</span></span>
                </div>

                {{-- Links --}}
                <div class="flex items-center justify-center gap-6 text-sm">
                    <a href="#" class="hover:text-white transition-colors">Kebijakan Privasi</a>
                    <a href="#" class="hover:text-white transition-colors">Syarat & Ketentuan</a>
                    <a href="#" class="hover:text-white transition-colors">Bantuan</a>
                </div>

                {{-- Copyright --}}
                <p class="text-sm">
                    &copy; {{ date('Y') }} FindMe. All rights reserved.
                </p>
            </div>
        </div>
    </footer>

    {{-- Mobile Menu Script --}}
    <script>
        const mobileMenuBtn = document.getElementById('mobile-menu-btn');
        const mobileMenu = document.getElementById('mobile-menu');

        mobileMenuBtn.addEventListener('click', () => {
            mobileMenu.classList.toggle('hidden');
        });

        // Close mobile menu when clicking on a link
        mobileMenu.querySelectorAll('a').forEach(link => {
            link.addEventListener('click', () => {
                mobileMenu.classList.add('hidden');
            });
        });
    </script>
</body>
</html>
