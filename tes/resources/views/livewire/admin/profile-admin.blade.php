<div class="max-w-4xl mx-auto">
    {{-- Notifikasi Sukses --}}
    @if (session()->has('success'))
        <div x-data="{ show: true }" x-show="show" x-init="setTimeout(() => show = false, 3000)" 
             x-transition:enter="transition ease-out duration-300"
             x-transition:enter-start="opacity-0 translate-y-2"
             x-transition:enter-end="opacity-100 translate-y-0"
             x-transition:leave="transition ease-in duration-200"
             x-transition:leave-start="opacity-100 translate-y-0"
             x-transition:leave-end="opacity-0 translate-y-2"
             class="mb-6 p-4 bg-gradient-to-r from-emerald-50 to-green-50 border border-emerald-200 text-emerald-700 rounded-2xl shadow-sm flex justify-between items-center">
            <div class="flex items-center gap-3">
                <div class="w-10 h-10 bg-gradient-to-br from-emerald-500 to-green-500 rounded-xl flex items-center justify-center shadow-sm">
                    <svg class="h-5 w-5 text-white" fill="currentColor" viewBox="0 0 20 20">
                        <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd"/>
                    </svg>
                </div>
                <span class="font-semibold">{{ session('success') }}</span>
            </div>
            <button @click="show = false" class="p-1.5 hover:bg-emerald-100 rounded-lg transition-colors">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
                </svg>
            </button>
        </div>
    @endif

    {{-- Card Container --}}
    <div class="bg-white rounded-3xl shadow-sm border border-slate-200 overflow-hidden">
        
        {{-- Header Form --}}
        <div class="px-8 py-6 border-b border-slate-100 bg-gradient-to-r from-indigo-50 via-amber-50 to-emerald-50">
            <div class="flex justify-between items-center">
                <div class="flex items-center gap-4">
                    <div class="w-12 h-12 bg-gradient-to-br from-indigo-500 to-blue-500 rounded-2xl flex items-center justify-center shadow-lg shadow-indigo-200">
                        <svg class="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"/>
                        </svg>
                    </div>
                    <div>
                        <h3 class="text-xl font-bold text-slate-800">Pengaturan Profil Admin</h3>
                        <p class="text-sm text-slate-500 mt-0.5">Kelola informasi identitas akun admin FindMe kamu.</p>
                    </div>
                </div>
                <a href="{{ route('admin.dashboard') }}" wire:navigate 
                   class="p-2.5 bg-white hover:bg-slate-50 border border-slate-200 rounded-xl text-slate-400 hover:text-slate-600 transition-all shadow-sm">
                    <svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                    </svg>
                </a>
            </div>
        </div>

        <form wire:submit.prevent="save" class="p-8">
            <div class="flex flex-col md:flex-row gap-10 items-start">
                
                {{-- Kiri: Upload & Preview Avatar --}}
                <div class="flex flex-col items-center gap-5 w-full md:w-auto">
                    <div class="relative group">
                        {{-- Decorative Ring --}}
                        <div class="absolute -inset-2 bg-gradient-to-br from-indigo-500 via-amber-500 to-emerald-500 rounded-full opacity-20 blur-sm group-hover:opacity-40 transition-opacity"></div>
                        
                        {{-- Preview Gambar --}}
                        <div class="relative">
                            @if ($avatar)
                                <img src="{{ $avatar->temporaryUrl() }}" class="w-40 h-40 rounded-full object-cover border-4 border-white shadow-xl ring-2 ring-indigo-100">
                            @else
                                <img src="{{ $current_avatar ? $current_avatar . '?t=' . time() : 'https://ui-avatars.com/api/?name=' . urlencode($name) . '&background=6366f1&color=fff' }}" 
                                     class="w-40 h-40 rounded-full object-cover border-4 border-white shadow-xl ring-2 ring-indigo-100">
                            @endif
                            
                            {{-- Overlay Hover untuk Upload --}}
                            <label class="absolute inset-0 flex flex-col items-center justify-center bg-gradient-to-br from-indigo-600/80 to-blue-600/80 rounded-full opacity-0 group-hover:opacity-100 transition-all duration-300 cursor-pointer text-white backdrop-blur-sm">
                                <div class="w-12 h-12 bg-white/20 rounded-xl flex items-center justify-center mb-2">
                                    <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 9a2 2 0 012-2h.93a2 2 0 001.664-.89l.812-1.22A2 2 0 0110.07 4h3.86a2 2 0 011.664.89l.812 1.22A2 2 0 0018.07 7H19a2 2 0 012 2v9a2 2 0 01-2 2H5a2 2 0 01-2-2V9z" />
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 13a3 3 0 11-6 0 3 3 0 016 0z" />
                                    </svg>
                                </div>
                                <span class="text-xs font-bold uppercase tracking-wide">Ganti Foto</span>
                                <input type="file" wire:model="avatar" class="hidden" accept="image/*">
                            </label>
                        </div>
                    </div>

                    {{-- Progress Loading saat Upload --}}
                    <div wire:loading wire:target="avatar" class="flex items-center gap-2 px-4 py-2 bg-gradient-to-r from-indigo-50 to-blue-50 rounded-xl border border-indigo-100">
                        <svg class="animate-spin h-4 w-4 text-indigo-600" viewBox="0 0 24 24">
                            <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4" fill="none"></circle>
                            <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                        </svg>
                        <span class="text-xs font-semibold text-indigo-600">Sedang memproses...</span>
                    </div>

                    {{-- Hint Text --}}
                    <p class="text-xs text-slate-400 text-center max-w-[160px]">Klik foto untuk mengganti. Format: JPG, PNG. Maks 2MB</p>
                </div>

                {{-- Kanan: Input Field --}}
                <div class="flex-1 space-y-6 w-full">
                    {{-- Nama Input --}}
                    <div>
                        <label class="flex items-center gap-2 text-sm font-bold text-slate-700 mb-3">
                            <span class="w-6 h-6 bg-gradient-to-br from-indigo-100 to-blue-100 rounded-lg flex items-center justify-center">
                                <svg class="w-3.5 h-3.5 text-indigo-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"/>
                                </svg>
                            </span>
                            Nama Lengkap Admin
                        </label>
                        <input type="text" wire:model="name" 
                               placeholder="Masukkan nama lengkap"
                               class="w-full px-5 py-4 rounded-2xl border-2 border-slate-200 focus:ring-4 focus:ring-indigo-500/10 focus:border-indigo-500 transition-all outline-none bg-slate-50/50 hover:border-slate-300 text-slate-800 font-medium">
                        @error('name') 
                            <span class="flex items-center gap-1.5 text-rose-500 text-xs mt-2 font-medium">
                                <svg class="w-4 h-4" fill="currentColor" viewBox="0 0 20 20">
                                    <path fill-rule="evenodd" d="M18 10a8 8 0 11-16 0 8 8 0 0116 0zm-7 4a1 1 0 11-2 0 1 1 0 012 0zm-1-9a1 1 0 00-1 1v4a1 1 0 102 0V6a1 1 0 00-1-1z" clip-rule="evenodd"/>
                                </svg>
                                {{ $message }}
                            </span> 
                        @enderror
                    </div>

                    {{-- Phone Input --}}
                    <div>
                        <label class="flex items-center gap-2 text-sm font-bold text-slate-700 mb-3">
                            <span class="w-6 h-6 bg-gradient-to-br from-emerald-100 to-green-100 rounded-lg flex items-center justify-center">
                                <svg class="w-3.5 h-3.5 text-emerald-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 5a2 2 0 012-2h3.28a1 1 0 01.948.684l1.498 4.493a1 1 0 01-.502 1.21l-2.257 1.13a11.042 11.042 0 005.516 5.516l1.13-2.257a1 1 0 011.21-.502l4.493 1.498a1 1 0 01.684.949V19a2 2 0 01-2 2h-1C9.716 21 3 14.284 3 6V5z"/>
                                </svg>
                            </span>
                            Nomor Telepon (WhatsApp)
                        </label>
                        <div class="relative">
                            <div class="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                                <span class="px-2.5 py-1.5 bg-gradient-to-r from-slate-100 to-slate-50 rounded-lg text-sm font-bold text-slate-500 border border-slate-200">+62</span>
                            </div>
                            <input type="text" wire:model="phone_number" 
                                   placeholder="812 3456 7890"
                                   class="w-full pl-20 pr-5 py-4 rounded-2xl border-2 border-slate-200 focus:ring-4 focus:ring-emerald-500/10 focus:border-emerald-500 transition-all outline-none bg-slate-50/50 hover:border-slate-300 text-slate-800 font-medium">
                        </div>
                        @error('phone_number') 
                            <span class="flex items-center gap-1.5 text-rose-500 text-xs mt-2 font-medium">
                                <svg class="w-4 h-4" fill="currentColor" viewBox="0 0 20 20">
                                    <path fill-rule="evenodd" d="M18 10a8 8 0 11-16 0 8 8 0 0116 0zm-7 4a1 1 0 11-2 0 1 1 0 012 0zm-1-9a1 1 0 00-1 1v4a1 1 0 102 0V6a1 1 0 00-1-1z" clip-rule="evenodd"/>
                                </svg>
                                {{ $message }}
                            </span> 
                        @enderror
                    </div>

                    {{-- Submit Button --}}
                    <div class="pt-4">
                        <button type="submit" wire:loading.attr="disabled" 
                                class="w-full bg-gradient-to-r from-indigo-600 to-blue-600 hover:from-indigo-700 hover:to-blue-700 text-white font-bold py-4 rounded-2xl shadow-lg shadow-indigo-200 transition-all active:scale-[0.98] disabled:opacity-50 flex items-center justify-center gap-2">
                            <span wire:loading.remove wire:target="save" class="flex items-center gap-2">
                                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/>
                                </svg>
                                Simpan Perubahan Profil
                            </span>
                            <span wire:loading wire:target="save" class="flex items-center gap-2">
                                <svg class="animate-spin h-5 w-5" viewBox="0 0 24 24">
                                    <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4" fill="none"></circle>
                                    <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                                </svg>
                                Menyimpan...
                            </span>
                        </button>
                    </div>

                    {{-- Security Hint --}}
                    <div class="flex items-start gap-3 p-4 bg-gradient-to-r from-amber-50 to-orange-50 rounded-xl border border-amber-100">
                        <div class="w-8 h-8 bg-gradient-to-br from-amber-400 to-orange-400 rounded-lg flex items-center justify-center flex-shrink-0">
                            <svg class="w-4 h-4 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                        </div>
                        <div>
                            <p class="text-sm font-semibold text-amber-800">Tips Keamanan</p>
                            <p class="text-xs text-amber-600 mt-0.5">Pastikan nomor telepon yang terdaftar aktif untuk menerima notifikasi penting.</p>
                        </div>
                    </div>
                </div>

            </div>
        </form>
    </div>
</div>