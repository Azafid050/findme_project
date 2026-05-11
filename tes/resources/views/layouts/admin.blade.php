<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin FindMe</title>
    
    <script src="https://cdn.jsdelivr.net/npm/apexcharts"></script>

    @vite(['resources/css/app.css', 'resources/js/app.js'])
    @livewireStyles

    <style>
        .livewire-progress-bar {
            background: linear-gradient(90deg, #6366f1, #f59e0b, #10b981) !important; 
        }
        ::-webkit-scrollbar {
            width: 6px;
        }
        ::-webkit-scrollbar-track {
            background: #1e293b;
        }
        ::-webkit-scrollbar-thumb {
            background: linear-gradient(180deg, #6366f1, #8b5cf6);
            border-radius: 10px;
        }
        ::-webkit-scrollbar-thumb:hover {
            background: linear-gradient(180deg, #4f46e5, #7c3aed);
        }
    </style>
</head>
<body class="bg-slate-100 antialiased">
    <div class="flex h-screen overflow-hidden">
        {{-- Sidebar --}}
        <aside class="w-72 bg-gradient-to-b from-slate-900 via-slate-900 to-slate-800 text-white flex flex-col shadow-2xl z-20">
            {{-- Logo Section --}}
            <div class="p-6 border-b border-slate-700/50">
                <div class="flex items-center gap-3">
                    <div class="w-10 h-10 bg-gradient-to-br from-indigo-500 to-blue-500 rounded-xl flex items-center justify-center shadow-lg shadow-indigo-500/30">
                        <svg class="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path>
                        </svg>
                    </div>
                    <div>
                        <h1 class="text-xl font-bold bg-gradient-to-r from-indigo-400 via-amber-400 to-emerald-400 bg-clip-text text-transparent">FindMe</h1>
                        <p class="text-[10px] text-slate-500 font-medium tracking-wider uppercase">Admin Panel</p>
                    </div>
                </div>
            </div>

            {{-- Navigation --}}
            <nav class="flex-1 p-4 space-y-2 overflow-y-auto">
                <p class="px-3 text-[10px] font-bold text-slate-500 uppercase tracking-widest mb-4">Menu Utama</p>
                
                <a href="{{ route('admin.dashboard') }}" 
                   wire:navigate 
                   class="flex items-center gap-3 p-3.5 rounded-xl transition-all duration-300 group
                   {{ request()->routeIs('admin.dashboard') 
                      ? 'bg-gradient-to-r from-indigo-500/20 to-blue-500/10 border border-indigo-500/30 text-white shadow-lg shadow-indigo-500/10' 
                      : 'text-slate-400 hover:bg-slate-800/50 hover:text-white' }}">
                    <div class="w-9 h-9 rounded-lg flex items-center justify-center transition-all duration-300
                        {{ request()->routeIs('admin.dashboard') 
                           ? 'bg-gradient-to-br from-indigo-500 to-blue-500 shadow-md shadow-indigo-500/30' 
                           : 'bg-slate-800 group-hover:bg-gradient-to-br group-hover:from-indigo-500 group-hover:to-blue-500' }}">
                        <svg class="h-5 w-5 text-white" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z" />
                        </svg>
                    </div>
                    <div>
                        <span class="font-semibold text-sm">Dashboard</span>
                        <p class="text-[10px] text-slate-500">Statistik & Analitik</p>
                    </div>
                    @if(request()->routeIs('admin.dashboard'))
                        <div class="ml-auto w-1.5 h-8 bg-gradient-to-b from-indigo-400 to-blue-500 rounded-full"></div>
                    @endif
                </a>

                <a href="{{ route('admin.reports.index') }}" 
                   wire:navigate 
                   class="flex items-center gap-3 p-3.5 rounded-xl transition-all duration-300 group
                   {{ request()->routeIs('admin.reports.index') 
                      ? 'bg-gradient-to-r from-amber-500/20 to-orange-500/10 border border-amber-500/30 text-white shadow-lg shadow-amber-500/10' 
                      : 'text-slate-400 hover:bg-slate-800/50 hover:text-white' }}">
                    <div class="w-9 h-9 rounded-lg flex items-center justify-center transition-all duration-300
                        {{ request()->routeIs('admin.reports.index') 
                           ? 'bg-gradient-to-br from-amber-500 to-orange-500 shadow-md shadow-amber-500/30' 
                           : 'bg-slate-800 group-hover:bg-gradient-to-br group-hover:from-amber-500 group-hover:to-orange-500' }}">
                        <svg class="h-5 w-5 text-white" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-3 7h3m-3 4h3m-6-4h.01M9 16h.01" />
                        </svg>
                    </div>
                    <div>
                        <span class="font-semibold text-sm">Moderasi Laporan</span>
                        <p class="text-[10px] text-slate-500">Review & Approve</p>
                    </div>
                    @if(request()->routeIs('admin.reports.index'))
                        <div class="ml-auto w-1.5 h-8 bg-gradient-to-b from-amber-400 to-orange-500 rounded-full"></div>
                    @endif
                </a>

                <a href="{{ route('admin.users') }}" 
                   wire:navigate 
                   class="flex items-center gap-3 p-3.5 rounded-xl transition-all duration-300 group
                   {{ request()->routeIs('admin.users') 
                      ? 'bg-gradient-to-r from-emerald-500/20 to-green-500/10 border border-emerald-500/30 text-white shadow-lg shadow-emerald-500/10' 
                      : 'text-slate-400 hover:bg-slate-800/50 hover:text-white' }}">
                    <div class="w-9 h-9 rounded-lg flex items-center justify-center transition-all duration-300
                        {{ request()->routeIs('admin.users') 
                           ? 'bg-gradient-to-br from-emerald-500 to-green-500 shadow-md shadow-emerald-500/30' 
                           : 'bg-slate-800 group-hover:bg-gradient-to-br group-hover:from-emerald-500 group-hover:to-green-500' }}">
                        <svg class="h-5 w-5 text-white" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z" />
                        </svg>
                    </div>
                    <div>
                        <span class="font-semibold text-sm">Manajemen User</span>
                        <p class="text-[10px] text-slate-500">Kelola Pengguna</p>
                    </div>
                    @if(request()->routeIs('admin.users'))
                        <div class="ml-auto w-1.5 h-8 bg-gradient-to-b from-emerald-400 to-green-500 rounded-full"></div>
                    @endif
                </a>
            </nav>
            
            {{-- Version Info --}}
            <div class="p-4 border-t border-slate-700/50">
                <div class="bg-gradient-to-r from-slate-800 to-slate-800/50 p-4 rounded-xl border border-slate-700/50">
                    <div class="flex items-center gap-3">
                        <div class="w-8 h-8 bg-gradient-to-br from-violet-500 to-purple-500 rounded-lg flex items-center justify-center">
                            <svg class="w-4 h-4 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 10V3L4 14h7v7l9-11h-7z"></path>
                            </svg>
                        </div>
                        <div>
                            <p class="text-[10px] text-slate-500 uppercase font-bold tracking-wider">Versi Aplikasi</p>
                            <p class="text-sm font-bold bg-gradient-to-r from-violet-400 to-purple-400 bg-clip-text text-transparent">v1.0.0-MVP</p>
                        </div>
                    </div>
                </div>
            </div>
        </aside>

        {{-- Main Content --}}
        <main class="flex-1 flex flex-col overflow-hidden">
            {{-- Modern Header --}}
            <header class="bg-white shadow-sm h-20 px-8 flex justify-between items-center z-10 border-b border-slate-200">
                <div>
                    <h2 class="text-xl font-bold text-slate-800 tracking-tight">Panel Kontrol</h2>
                    <p class="text-xs text-slate-400 font-medium">Selamat datang kembali, <span class="text-indigo-500 font-semibold">Admin</span></p>
                </div>
                
                <div class="flex items-center gap-6">
                    {{-- Quick Stats --}}
                    <div class="hidden lg:flex items-center gap-4 pr-6 border-r border-slate-200">
                        <div class="flex items-center gap-2 px-3 py-1.5 bg-gradient-to-r from-indigo-50 to-blue-50 rounded-lg border border-indigo-100">
                            <div class="w-2 h-2 bg-indigo-500 rounded-full animate-pulse"></div>
                            <span class="text-xs font-semibold text-indigo-600">Online</span>
                        </div>
                    </div>

                    {{-- Profile Admin Section --}}
                    <div class="flex items-center gap-4 pr-6 border-r border-slate-200">
                        <div class="text-right hidden sm:block">
                            <p class="text-sm font-bold text-slate-800 leading-none mb-1">{{ auth()->user()->name }}</p>
                            <p class="text-[11px] font-medium text-slate-400">{{ auth()->user()->phone_number ?? 'Administrator' }}</p>
                        </div>
                        
                        {{-- Avatar --}}
                        <a href="{{ route('admin.profile') }}" wire:navigate class="relative group cursor-pointer">
                            <div class="absolute -inset-1 bg-gradient-to-r from-indigo-500 via-amber-500 to-emerald-500 rounded-full opacity-0 group-hover:opacity-100 blur transition-all duration-300"></div>
                            <img src="{{ auth()->user()->avatar_url }}" 
                                 alt="Admin Avatar" 
                                 class="relative w-11 h-11 rounded-full border-2 border-white object-cover shadow-lg transition-transform duration-300 group-hover:scale-105">
                            {{-- Online Indicator --}}
                            <span class="absolute bottom-0 right-0 w-3.5 h-3.5 bg-gradient-to-br from-emerald-400 to-green-500 border-2 border-white rounded-full shadow-sm"></span>
                            
                            {{-- Tooltip --}}
                            <div class="absolute -bottom-12 left-1/2 -translate-x-1/2 bg-slate-800 text-white text-[10px] px-3 py-1.5 rounded-lg opacity-0 group-hover:opacity-100 transition-all duration-300 whitespace-nowrap z-30 shadow-lg">
                                <div class="absolute -top-1 left-1/2 -translate-x-1/2 w-2 h-2 bg-slate-800 rotate-45"></div>
                                Edit Profil
                            </div>
                        </a>
                    </div>

                    {{-- Logout Button --}}
                    <form method="POST" action="{{ route('logout') }}">
                        @csrf
                        <button type="submit" class="flex items-center gap-2 text-rose-500 font-bold text-sm hover:bg-gradient-to-r hover:from-rose-50 hover:to-pink-50 px-4 py-2.5 rounded-xl transition-all duration-300 group border border-transparent hover:border-rose-200">
                            <svg class="h-5 w-5 transition-transform duration-300 group-hover:translate-x-1" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1" />
                            </svg>
                            Logout
                        </button>
                    </form>
                </div>
            </header>

            {{-- Page Content --}}
            <div class="flex-1 overflow-y-auto bg-gradient-to-br from-slate-50 to-slate-100 p-8">
                @if(session('success'))
                    <div class="mb-6 p-4 bg-gradient-to-r from-emerald-50 to-green-50 border border-emerald-200 text-emerald-700 rounded-xl shadow-sm flex items-center gap-3"
                         x-data="{ show: true }"
                         x-show="show"
                         x-transition:enter="transition ease-out duration-300"
                         x-transition:enter-start="opacity-0 transform -translate-y-2"
                         x-transition:enter-end="opacity-100 transform translate-y-0">
                        <div class="w-10 h-10 bg-gradient-to-br from-emerald-500 to-green-500 rounded-xl flex items-center justify-center shadow-sm flex-shrink-0">
                            <svg class="h-5 w-5 text-white" viewBox="0 0 20 20" fill="currentColor">
                                <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd" />
                            </svg>
                        </div>
                        <span class="font-semibold flex-1">{{ session('success') }}</span>
                        <button @click="show = false" class="p-1 hover:bg-emerald-100 rounded-lg transition-colors">
                            <svg class="w-4 h-4 text-emerald-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                            </svg>
                        </button>
                    </div>
                @endif

                @isset($slot)
                    {{ $slot }}
                @else
                    @yield('content')
                @endisset
            </div>
        </main>
    </div>

    @livewireScripts
</body>
</html>