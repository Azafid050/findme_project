<div>
    {{-- Loading Bar Progresif --}}
    <div wire:loading.block class="fixed top-0 left-0 w-full z-50">
        <div class="h-1 bg-gradient-to-r from-indigo-500 via-amber-500 to-emerald-500 animate-pulse"></div>
    </div>

    {{-- Flash Messages --}}
    @if(session('success'))
        <div class="mb-6 p-4 bg-gradient-to-r from-emerald-50 to-green-50 border border-emerald-200 text-emerald-700 rounded-2xl font-semibold text-sm flex items-center gap-3 shadow-sm">
            <div class="w-8 h-8 bg-gradient-to-br from-emerald-500 to-green-500 rounded-xl flex items-center justify-center flex-shrink-0">
                <svg class="w-4 h-4 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                </svg>
            </div>
            {{ session('success') }}
        </div>
    @endif
    
    @if(session('error'))
        <div class="mb-6 p-4 bg-gradient-to-r from-rose-50 to-pink-50 border border-rose-200 text-rose-700 rounded-2xl font-semibold text-sm flex items-center gap-3 shadow-sm">
            <div class="w-8 h-8 bg-gradient-to-br from-rose-500 to-pink-500 rounded-xl flex items-center justify-center flex-shrink-0">
                <svg class="w-4 h-4 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                </svg>
            </div>
            {{ session('error') }}
        </div>
    @endif

    {{-- Search Bar --}}
    <div class="flex justify-end mb-8">
        <div class="relative w-full md:w-80">
            <input type="text"
                   wire:model.live.debounce.400ms="search"
                   placeholder="Nama atau email..."
                   class="w-full pl-12 pr-4 py-3.5 rounded-2xl border-2 border-slate-200 focus:ring-4 focus:ring-indigo-100 focus:border-indigo-400 outline-none text-sm transition-all shadow-sm bg-white">
            <div class="absolute left-4 top-3.5 w-6 h-6 bg-gradient-to-br from-indigo-500 to-blue-500 rounded-lg flex items-center justify-center">
                <svg class="w-3.5 h-3.5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path>
                </svg>
            </div>
            {{-- Loading indicator --}}
            <div wire:loading wire:target="search" class="absolute right-4 top-4">
                <svg class="animate-spin h-5 w-5 text-indigo-500" fill="none" viewBox="0 0 24 24">
                    <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                    <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4z"></path>
                </svg>
            </div>
        </div>
    </div>

    {{-- User Table Card --}}
    <div class="bg-white rounded-2xl shadow-sm border border-slate-200 overflow-hidden">
        <div class="overflow-x-auto">
            <table class="w-full text-left border-collapse">
                <thead>
                    <tr class="bg-gradient-to-r from-indigo-50 via-amber-50 to-emerald-50 border-b border-slate-200">
                        <th class="px-6 py-4 text-xs font-semibold text-indigo-600 uppercase tracking-wider">User & Kontak</th>
                        <th class="px-6 py-4 text-xs font-semibold text-amber-600 uppercase tracking-wider">Email</th>
                        <th class="px-6 py-4 text-xs font-semibold text-emerald-600 uppercase tracking-wider">Tanggal Join</th>
                        <th class="px-6 py-4 text-xs font-semibold text-violet-600 uppercase tracking-wider text-center">Status</th>
                        <th class="px-6 py-4 text-xs font-semibold text-slate-500 uppercase tracking-wider text-center">Aksi</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-slate-100">
                    @forelse($users as $user)
                    <tr class="hover:bg-gradient-to-r hover:from-slate-50/50 hover:to-transparent transition-all duration-200" wire:key="user-{{ $user->id }}">
                        <td class="px-6 py-5">
                            <div class="flex items-center gap-4">
                                @if($user->avatar)
                                    <div class="w-12 h-12 rounded-xl overflow-hidden ring-2 ring-indigo-100 shadow-sm">
                                        <img src="{{ asset('storage/' . $user->avatar) }}" class="w-full h-full object-cover">
                                    </div>
                                @else
                                    <div class="w-12 h-12 rounded-xl bg-gradient-to-br from-indigo-500 to-blue-500 flex items-center justify-center text-white font-bold text-lg shadow-sm shadow-indigo-200">
                                        {{ substr($user->name, 0, 1) }}
                                    </div>
                                @endif
                                <div>
                                    <h4 class="font-semibold text-slate-800">{{ $user->name }}</h4>
                                    <div class="flex items-center gap-2 mt-1">
                                        <span class="inline-flex items-center px-2 py-0.5 rounded-md text-[10px] font-bold uppercase tracking-wide bg-gradient-to-r from-indigo-100 to-blue-100 text-indigo-700">{{ $user->role }}</span>
                                        <span class="text-xs text-slate-400">{{ $user->phone_number }}</span>
                                    </div>
                                </div>
                            </div>
                        </td>
                        <td class="px-6 py-5">
                            <span class="text-sm text-slate-600 font-medium">{{ $user->email }}</span>
                        </td>
                        <td class="px-6 py-5">
                            <span class="inline-flex items-center gap-2 px-3 py-1.5 rounded-lg text-xs font-semibold bg-gradient-to-r from-amber-50 to-orange-50 text-amber-700 border border-amber-200">
                                <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"></path>
                                </svg>
                                {{ $user->created_at->format('d M Y') }}
                            </span>
                        </td>

                        {{-- Status Column --}}
                        <td class="px-6 py-5">
                            <div class="flex justify-center">
                                @if($user->is_banned)
                                    <div class="flex items-center gap-2 px-3 py-1.5 rounded-xl bg-gradient-to-r from-rose-50 to-pink-50 text-rose-600 border border-rose-200">
                                        <span class="relative flex h-2 w-2">
                                            <span class="animate-ping absolute inline-flex h-full w-full rounded-full bg-rose-400 opacity-75"></span>
                                            <span class="relative inline-flex rounded-full h-2 w-2 bg-rose-500"></span>
                                        </span>
                                        <span class="text-xs font-bold uppercase tracking-wide">Banned</span>
                                    </div>
                                @else
                                    <div class="flex items-center gap-2 px-3 py-1.5 rounded-xl bg-gradient-to-r from-emerald-50 to-green-50 text-emerald-600 border border-emerald-200">
                                        <span class="w-2 h-2 rounded-full bg-emerald-500"></span>
                                        <span class="text-xs font-bold uppercase tracking-wide">Aktif</span>
                                    </div>
                                @endif
                            </div>
                        </td>

                        {{-- Action Column --}}
                        <td class="px-6 py-5">
                            <div class="flex justify-center gap-2">
                                {{-- Button Ban/Unban --}}
                                @if($user->is_banned)
                                    <button wire:click="toggleBan({{ $user->id }})"
                                            wire:loading.attr="disabled"
                                            class="flex items-center gap-2 px-4 py-2.5 bg-gradient-to-r from-emerald-500 to-green-500 hover:from-emerald-600 hover:to-green-600 text-white rounded-xl text-xs font-bold transition-all shadow-sm shadow-emerald-200 disabled:opacity-50">
                                        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path></svg>
                                        Unban
                                    </button>
                                @else
                                    <button wire:click="toggleBan({{ $user->id }})"
                                            wire:loading.attr="disabled"
                                            class="flex items-center gap-2 px-4 py-2.5 bg-gradient-to-r from-rose-50 to-pink-50 border border-rose-200 text-rose-600 hover:from-rose-500 hover:to-pink-500 hover:text-white hover:border-transparent rounded-xl text-xs font-bold transition-all disabled:opacity-50">
                                        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M18.364 18.364A9 9 0 005.636 5.636m12.728 12.728A9 9 0 015.636 5.636m12.728 12.728L5.636 5.636"></path></svg>
                                        Ban User
                                    </button>
                                @endif

                                {{-- Button Delete User --}}
                                <button wire:click="deleteUser({{ $user->id }})"
                                        wire:confirm="PERINGATAN: Menghapus user akan menghapus seluruh data laporan dan aset fotonya secara permanen. Lanjutkan?"
                                        wire:loading.attr="disabled"
                                        class="p-2.5 bg-slate-100 text-slate-500 hover:bg-rose-100 hover:text-rose-600 rounded-xl transition-all disabled:opacity-50"
                                        title="Hapus User Permanen">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path>
                                    </svg>
                                </button>
                            </div>
                        </td>
                    </tr>
                    @empty
                    <tr>
                        <td colspan="5" class="px-6 py-16 text-center">
                            <div class="flex flex-col items-center">
                                <div class="w-20 h-20 bg-gradient-to-br from-indigo-100 via-amber-50 to-emerald-100 rounded-2xl flex items-center justify-center mb-4">
                                    <svg class="w-10 h-10 text-indigo-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0z"></path>
                                    </svg>
                                </div>
                                <p class="text-slate-700 font-semibold">User tidak ditemukan</p>
                                <p class="text-slate-400 text-sm mt-1">Coba kata kunci pencarian yang berbeda</p>
                            </div>
                        </td>
                    </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>

    {{-- Pagination --}}
    <div class="mt-8">
        {{ $users->links(data: ['scrollTo' => false]) }}
    </div>
</div>