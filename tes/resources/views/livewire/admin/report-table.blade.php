<div class="min-h-screen">
    {{-- Top Loading Bar --}}
    <div wire:loading.block class="fixed top-0 left-0 w-full z-50">
        <div class="h-1 bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 animate-pulse"></div>
    </div>

    {{-- Flash Messages --}}
    @if(session('success'))
        <div class="mb-6 p-4 bg-emerald-50 border border-emerald-200 text-emerald-700 rounded-2xl font-medium text-sm flex items-center gap-3 shadow-sm">
            <div class="w-8 h-8 bg-emerald-500 rounded-xl flex items-center justify-center flex-shrink-0">
                <svg class="w-4 h-4 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                </svg>
            </div>
            {{ session('success') }}
        </div>
    @endif

    {{-- Filter & Search Bar --}}
    <div class="flex flex-col lg:flex-row gap-4 mb-6 items-start lg:items-center justify-between">
        {{-- Quick Filter --}}
        <div class="flex gap-2 w-full lg:w-auto overflow-x-auto pb-2 lg:pb-0 scrollbar-hide">
            <button wire:click="setFilter('')"
                class="px-4 py-2 rounded-xl text-sm font-semibold whitespace-nowrap transition-all duration-200 {{ $statusFilter === '' ? 'bg-slate-800 text-white shadow-lg shadow-slate-300' : 'bg-white border border-slate-200 text-slate-600 hover:bg-slate-50 hover:border-slate-300' }}">
                <span class="flex items-center gap-2">
                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 10h16M4 14h16M4 18h16"></path>
                    </svg>
                    Semua
                </span>
            </button>
            <button wire:click="setFilter('pending')"
                class="px-4 py-2 rounded-xl text-sm font-semibold whitespace-nowrap transition-all duration-200 {{ $statusFilter === 'pending' ? 'bg-amber-500 text-white shadow-lg shadow-amber-200' : 'bg-white border border-slate-200 text-slate-600 hover:bg-amber-50 hover:border-amber-200 hover:text-amber-600' }}">
                <span class="flex items-center gap-2">
                    <span class="relative flex h-2 w-2">
                        <span class="animate-ping absolute inline-flex h-full w-full rounded-full bg-amber-400 opacity-75"></span>
                        <span class="relative inline-flex rounded-full h-2 w-2 bg-amber-500"></span>
                    </span>
                    Menunggu
                </span>
            </button>
            <button wire:click="setFilter('published')"
                class="px-4 py-2 rounded-xl text-sm font-semibold whitespace-nowrap transition-all duration-200 {{ $statusFilter === 'published' ? 'bg-emerald-500 text-white shadow-lg shadow-emerald-200' : 'bg-white border border-slate-200 text-slate-600 hover:bg-emerald-50 hover:border-emerald-200 hover:text-emerald-600' }}">
                <span class="flex items-center gap-2">
                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                    </svg>
                    Tayang
                </span>
            </button>
            <button wire:click="setFilter('finished')"
                class="px-4 py-2 rounded-xl text-sm font-semibold whitespace-nowrap transition-all duration-200 {{ $statusFilter === 'finished' ? 'bg-blue-500 text-white shadow-lg shadow-blue-200' : 'bg-white border border-slate-200 text-slate-600 hover:bg-blue-50 hover:border-blue-200 hover:text-blue-600' }}">
                <span class="flex items-center gap-2">
                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                    </svg>
                    Selesai
                </span>
            </button>
            <button wire:click="setFilter('rejected')"
                class="px-4 py-2 rounded-xl text-sm font-semibold whitespace-nowrap transition-all duration-200 {{ $statusFilter === 'rejected' ? 'bg-rose-500 text-white shadow-lg shadow-rose-200' : 'bg-white border border-slate-200 text-slate-600 hover:bg-rose-50 hover:border-rose-200 hover:text-rose-600' }}">
                <span class="flex items-center gap-2">
                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                    </svg>
                    Ditolak
                </span>
            </button>
        </div>

        {{-- Search Input --}}
        <div class="relative w-full lg:w-80">
            <input type="text"
                   wire:model.live.debounce.400ms="search"
                   placeholder="Cari judul, lokasi, user..."
                   class="w-full pl-11 pr-4 py-2.5 rounded-xl border border-slate-200 focus:border-blue-400 focus:ring-4 focus:ring-blue-50 transition-all outline-none text-sm bg-white shadow-sm">
            <div class="absolute left-4 top-1/2 -translate-y-1/2 text-slate-400">
                <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path>
                </svg>
            </div>
            <div wire:loading wire:target="search" class="absolute right-4 top-1/2 -translate-y-1/2">
                <svg class="animate-spin h-4 w-4 text-blue-500" fill="none" viewBox="0 0 24 24">
                    <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                    <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                </svg>
            </div>
        </div>
    </div>

    {{-- Content Table --}}
    <div class="bg-white rounded-2xl shadow-sm border border-slate-200 overflow-hidden">
        <div class="overflow-x-auto">
            <table class="w-full text-left">
                <thead>
                    <tr class="bg-gradient-to-r from-indigo-50 via-amber-50 to-emerald-50 border-b border-slate-200">
                        <th class="px-6 py-4 text-xs font-semibold text-indigo-600 uppercase tracking-wider">Informasi Barang</th>
                        <th class="px-6 py-4 text-xs font-semibold text-amber-600 uppercase tracking-wider">Kategori</th>
                        <th class="px-6 py-4 text-xs font-semibold text-emerald-600 uppercase tracking-wider text-center">Tipe & Status</th>
                        <th class="px-6 py-4 text-xs font-semibold text-slate-500 uppercase tracking-wider text-center">Aksi</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-slate-100">
                    @forelse($reports as $report)
                    <tr class="hover:bg-slate-50/50 transition-colors duration-150" wire:key="report-{{ $report->id }}">
                        {{-- Info Barang --}}
                        <td class="px-6 py-4">
                            <div class="flex items-center gap-4">
                                {{-- Images --}}
                                <div class="flex -space-x-2 flex-shrink-0">
                                    @if($report->image_path)
                                        <div class="w-12 h-12 rounded-xl overflow-hidden bg-gradient-to-br from-indigo-100 to-blue-50 ring-2 ring-white shadow-sm">
                                            <img src="{{ asset('storage/' . $report->image_path) }}" class="w-full h-full object-cover">
                                        </div>
                                    @endif
                                    @foreach($report->report_images->take(2) as $gallery)
                                        <div class="w-12 h-12 rounded-xl overflow-hidden bg-gradient-to-br from-indigo-100 to-blue-50 ring-2 ring-white shadow-sm">
                                            <img src="{{ asset('storage/' . $gallery->image_path) }}" class="w-full h-full object-cover">
                                        </div>
                                    @endforeach
                                    @if($report->report_images->count() > 2)
                                        <div class="w-12 h-12 rounded-xl bg-gradient-to-br from-indigo-500 to-blue-500 ring-2 ring-white flex items-center justify-center">
                                            <span class="text-xs font-bold text-white">+{{ $report->report_images->count() - 2 }}</span>
                                        </div>
                                    @endif
                                </div>
                                {{-- Title & User --}}
                                <div class="min-w-0">
                                    <p class="font-semibold text-slate-800 truncate max-w-[200px]">{{ $report->title }}</p>
                                    <p class="text-sm text-slate-500 flex items-center gap-1.5 mt-0.5">
                                        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path>
                                        </svg>
                                        {{ $report->user->name ?? 'Anonim' }}
                                    </p>
                                </div>
                            </div>
                        </td>

                        {{-- Kategori --}}
                        <td class="px-6 py-4">
                            <span class="inline-flex items-center px-3 py-1.5 rounded-lg text-xs font-semibold bg-gradient-to-r from-amber-50 to-orange-50 text-amber-700 border border-amber-200">
                                {{ $report->category->name }}
                            </span>
                        </td>

                        {{-- Tipe & Status --}}
                        <td class="px-6 py-4">
                            <div class="flex flex-col items-center gap-1.5">
                                <span class="inline-flex items-center px-2.5 py-1 rounded-lg text-xs font-semibold {{ $report->type == 'lost' ? 'bg-rose-100 text-rose-700' : 'bg-sky-100 text-sky-700' }}">
                                    {{ $report->type == 'lost' ? 'Hilang' : 'Ditemukan' }}
                                </span>
                                @php
                                    $statusColors = [
                                        'pending' => 'bg-amber-100 text-amber-700',
                                        'published' => 'bg-emerald-100 text-emerald-700',
                                        'finished' => 'bg-blue-100 text-blue-700',
                                        'rejected' => 'bg-rose-100 text-rose-700',
                                    ];
                                    $statusLabels = [
                                        'pending' => 'Menunggu',
                                        'published' => 'Tayang',
                                        'finished' => 'Selesai',
                                        'rejected' => 'Ditolak',
                                    ];
                                @endphp
                                <span class="inline-flex items-center px-2.5 py-1 rounded-lg text-xs font-medium {{ $statusColors[$report->status] ?? 'bg-slate-100 text-slate-700' }}">
                                    {{ $statusLabels[$report->status] ?? $report->status }}
                                </span>
                            </div>
                        </td>

                        {{-- Aksi --}}
                        <td class="px-6 py-4">
                            <div class="flex justify-center items-center gap-2">
                                {{-- Detail --}}
                                <button wire:click="openDetail({{ $report->id }})"
                                        class="p-2.5 rounded-xl bg-gradient-to-br from-indigo-50 to-blue-50 text-indigo-600 hover:from-indigo-100 hover:to-blue-100 transition-all border border-indigo-100"
                                        title="Lihat Detail">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"></path>
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"></path>
                                    </svg>
                                </button>

                                @if($report->status === 'pending')
                                    {{-- Approve --}}
                                    <button wire:click="updateStatus({{ $report->id }}, 'published')"
                                            class="px-4 py-2.5 rounded-xl bg-gradient-to-r from-emerald-500 to-green-500 text-white text-xs font-bold hover:from-emerald-600 hover:to-green-600 transition-all shadow-sm shadow-emerald-200"
                                            title="Setujui">
                                        Approve
                                    </button>

                                    {{-- Reject --}}
                                    <button wire:click="triggerReject({{ $report->id }})"
                                            class="px-4 py-2.5 rounded-xl bg-gradient-to-r from-rose-50 to-pink-50 border border-rose-200 text-rose-600 text-xs font-bold hover:from-rose-100 hover:to-pink-100 transition-all"
                                            title="Tolak">
                                        Reject
                                    </button>
                                @endif

                                {{-- Delete --}}
                                <button wire:click="deleteReport({{ $report->id }})"
                                        wire:confirm="Hapus permanen laporan ini?"
                                        class="p-2.5 rounded-xl bg-slate-100 text-slate-500 hover:bg-rose-100 hover:text-rose-600 transition-all"
                                        title="Hapus">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path>
                                    </svg>
                                </button>
                            </div>
                        </td>
                    </tr>
                    @empty
                        <tr>
                            <td colspan="4" class="px-6 py-16 text-center">
                                <div class="flex flex-col items-center">
                                    <div class="w-20 h-20 bg-gradient-to-br from-indigo-100 via-amber-50 to-emerald-100 rounded-2xl flex items-center justify-center mb-4">
                                        <svg class="w-10 h-10 text-indigo-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
                                        </svg>
                                    </div>
                                    <p class="text-slate-700 font-semibold">Tidak ada data laporan</p>
                                    <p class="text-slate-400 text-sm mt-1">Coba ubah filter atau kata kunci pencarian</p>
                                </div>
                            </td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>

    {{-- Pagination --}}
    <div class="mt-6">
        {{ $reports->links(data: ['scrollTo' => false]) }}
    </div>

    {{-- Modal Rejection --}}
    @if($showRejectionModal)
    <div class="fixed inset-0 z-50 overflow-y-auto" aria-labelledby="modal-title" role="dialog" aria-modal="true">
        {{-- Backdrop --}}
        <div class="fixed inset-0 bg-slate-900/50 backdrop-blur-sm transition-opacity" wire:click="closeRejectionModal"></div>
        
        {{-- Modal --}}
        <div class="flex items-center justify-center min-h-screen p-4">
            <div class="relative bg-white rounded-2xl shadow-xl max-w-md w-full overflow-hidden">
                {{-- Header --}}
                <div class="px-6 pt-6 pb-4 border-b border-slate-100 bg-gradient-to-r from-rose-50 to-pink-50">
                    <div class="flex items-center justify-between">
                        <div class="flex items-center gap-3">
                            <div class="w-11 h-11 bg-gradient-to-br from-rose-500 to-pink-500 rounded-xl flex items-center justify-center shadow-sm">
                                <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"></path>
                                </svg>
                            </div>
                            <h3 class="text-lg font-bold text-slate-800">Tolak Laporan</h3>
                        </div>
                        <button wire:click="closeRejectionModal" class="p-2 hover:bg-white/50 rounded-lg transition-colors">
                            <svg class="w-5 h-5 text-slate-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                            </svg>
                        </button>
                    </div>
                </div>
                
                {{-- Body --}}
                <div class="px-6 py-5">
                    <p class="text-sm text-slate-600 mb-4">Berikan alasan penolakan agar pelapor dapat memperbaiki laporannya.</p>
                    
                    {{-- Quick Reasons --}}
                    <div class="flex flex-wrap gap-2 mb-4">
                        <button type="button" wire:click="$set('rejectionReason', 'Foto tidak jelas')" 
                                class="px-3 py-1.5 text-xs font-semibold bg-gradient-to-r from-amber-50 to-orange-50 hover:from-amber-100 hover:to-orange-100 text-amber-700 rounded-lg transition-all border border-amber-200">
                            Foto tidak jelas
                        </button>
                        <button type="button" wire:click="$set('rejectionReason', 'Lokasi tidak lengkap')" 
                                class="px-3 py-1.5 text-xs font-semibold bg-gradient-to-r from-indigo-50 to-blue-50 hover:from-indigo-100 hover:to-blue-100 text-indigo-700 rounded-lg transition-all border border-indigo-200">
                            Lokasi tidak lengkap
                        </button>
                        <button type="button" wire:click="$set('rejectionReason', 'Deskripsi kurang detail')" 
                                class="px-3 py-1.5 text-xs font-semibold bg-gradient-to-r from-emerald-50 to-green-50 hover:from-emerald-100 hover:to-green-100 text-emerald-700 rounded-lg transition-all border border-emerald-200">
                            Deskripsi kurang detail
                        </button>
                    </div>
                    
                    <textarea wire:model="rejectionReason" 
                              rows="4" 
                              class="w-full px-4 py-3 rounded-xl border {{ $errors->has('rejectionReason') ? 'border-rose-300 focus:ring-rose-100 focus:border-rose-400' : 'border-slate-200 focus:ring-blue-100 focus:border-blue-400' }} outline-none text-sm transition-all focus:ring-4 resize-none"
                              placeholder="Tulis alasan penolakan..."></textarea>
                    
                    @error('rejectionReason') 
                        <p class="mt-2 text-sm text-rose-600 flex items-center gap-1.5">
                            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                            </svg>
                            {{ $message }}
                        </p>
                    @enderror
                </div>

                {{-- Footer --}}
                <div class="px-6 py-4 bg-gradient-to-r from-slate-50 to-white border-t border-slate-100 flex gap-3 justify-end">
                    <button wire:click="closeRejectionModal" 
                            type="button" 
                            class="px-5 py-2.5 bg-white border border-slate-200 text-slate-700 rounded-xl text-sm font-semibold hover:bg-slate-50 transition-all">
                        Batal
                    </button>
                    <button type="button"
                            wire:click="submitRejection" 
                            wire:loading.attr="disabled"
                            wire:target="submitRejection"
                            class="px-5 py-2.5 bg-gradient-to-r from-rose-500 to-pink-500 hover:from-rose-600 hover:to-pink-600 text-white rounded-xl text-sm font-bold disabled:opacity-50 flex items-center gap-2 transition-all shadow-sm shadow-rose-200">
                        <span wire:loading.remove wire:target="submitRejection">Kirim Penolakan</span>
                        <span wire:loading wire:target="submitRejection" class="flex items-center gap-2">
                            <svg class="animate-spin h-4 w-4" fill="none" viewBox="0 0 24 24">
                                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                            </svg>
                            Memproses...
                        </span>
                    </button>
                </div>
            </div>
        </div>
    </div>
    @endif

    {{-- Modal Detail Laporan --}}
    @if($showDetailModal && $selectedReport)
    <div x-data="{ 
            mainImage: '{{ $selectedReport->image_path ? asset('storage/' . $selectedReport->image_path) : '' }}'
         }" 
         class="fixed inset-0 z-50 overflow-y-auto">
        
        {{-- Backdrop --}}
        <div class="fixed inset-0 bg-slate-900/60 backdrop-blur-sm transition-opacity" wire:click="closeDetail"></div>
        
        {{-- Modal --}}
        <div class="flex items-center justify-center min-h-screen p-4">
            <div class="relative bg-white rounded-2xl shadow-xl max-w-4xl w-full max-h-[90vh] overflow-hidden flex flex-col lg:flex-row">
                
                {{-- Close Button --}}
                <button wire:click="closeDetail" 
                        class="absolute top-4 right-4 z-10 p-2 bg-white/90 backdrop-blur-sm rounded-lg hover:bg-white transition-colors shadow-sm">
                    <svg class="w-5 h-5 text-slate-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                    </svg>
                </button>

                {{-- Left: Image Gallery --}}
                <div class="w-full lg:w-1/2 bg-slate-100 flex flex-col">
                    {{-- Main Image --}}
                    <div class="flex-1 flex items-center justify-center p-6 min-h-[300px] lg:min-h-0">
                        <template x-if="mainImage">
                            <img :src="mainImage" class="max-w-full max-h-[400px] object-contain rounded-xl shadow-sm">
                        </template>
                        <template x-if="!mainImage">
                            <div class="text-slate-400 text-sm">Tidak ada gambar</div>
                        </template>
                    </div>

                    {{-- Thumbnails --}}
                    <div class="p-4 bg-white border-t border-slate-100 flex gap-2 overflow-x-auto">
                        @if($selectedReport->image_path)
                        <button @click="mainImage = '{{ asset('storage/' . $selectedReport->image_path) }}'"
                                :class="mainImage === '{{ asset('storage/' . $selectedReport->image_path) }}' ? 'ring-2 ring-blue-500' : 'opacity-70 hover:opacity-100'"
                                class="w-16 h-16 rounded-lg overflow-hidden flex-shrink-0 transition-all">
                            <img src="{{ asset('storage/' . $selectedReport->image_path) }}" class="w-full h-full object-cover">
                        </button>
                        @endif

                        @foreach($selectedReport->report_images as $gallery)
                        <button @click="mainImage = '{{ asset('storage/' . $gallery->image_path) }}'"
                                :class="mainImage === '{{ asset('storage/' . $gallery->image_path) }}' ? 'ring-2 ring-blue-500' : 'opacity-70 hover:opacity-100'"
                                class="w-16 h-16 rounded-lg overflow-hidden flex-shrink-0 transition-all">
                            <img src="{{ asset('storage/' . $gallery->image_path) }}" class="w-full h-full object-cover">
                        </button>
                        @endforeach
                    </div>
                </div>

                {{-- Right: Content --}}
                <div class="w-full lg:w-1/2 flex flex-col overflow-y-auto max-h-[90vh] lg:max-h-none">
                    <div class="p-6 flex-1">
                        {{-- Badges --}}
                        <div class="flex items-center gap-2 mb-4">
                            <span class="px-3 py-1 rounded-lg text-xs font-semibold {{ $selectedReport->type == 'lost' ? 'bg-rose-100 text-rose-700' : 'bg-sky-100 text-sky-700' }}">
                                {{ $selectedReport->type == 'lost' ? 'Hilang' : 'Ditemukan' }}
                            </span>
                            @php
                                $statusColors = [
                                    'pending' => 'bg-amber-100 text-amber-700',
                                    'published' => 'bg-emerald-100 text-emerald-700',
                                    'finished' => 'bg-blue-100 text-blue-700',
                                    'rejected' => 'bg-rose-100 text-rose-700',
                                ];
                                $statusLabels = [
                                    'pending' => 'Menunggu',
                                    'published' => 'Tayang',
                                    'finished' => 'Selesai',
                                    'rejected' => 'Ditolak',
                                ];
                            @endphp
                            <span class="px-3 py-1 rounded-lg text-xs font-medium {{ $statusColors[$selectedReport->status] ?? 'bg-slate-100 text-slate-700' }}">
                                {{ $statusLabels[$selectedReport->status] ?? $selectedReport->status }}
                            </span>
                        </div>

                        {{-- Title --}}
                        <h2 class="text-xl font-bold text-slate-800 mb-1">{{ $selectedReport->title }}</h2>
                        <p class="text-sm text-slate-500 mb-6">Kategori: {{ $selectedReport->category->name }}</p>

                        {{-- User Info --}}
                        <div class="flex items-center gap-3 p-4 bg-gradient-to-r from-indigo-50 to-blue-50 rounded-xl mb-6 border border-indigo-100">
                            <div class="w-11 h-11 rounded-xl bg-gradient-to-br from-indigo-500 to-blue-500 flex items-center justify-center text-white font-bold shadow-sm">
                                {{ substr($selectedReport->user->name ?? 'A', 0, 1) }}
                            </div>
                            <div>
                                <p class="text-xs text-indigo-500 font-medium">Dilaporkan oleh</p>
                                <p class="font-semibold text-slate-800">{{ $selectedReport->user->name ?? 'Anonim' }}</p>
                            </div>
                        </div>

                        {{-- Description --}}
                        <div class="mb-6">
                            <h4 class="text-xs font-semibold text-slate-500 uppercase tracking-wide mb-2">Deskripsi</h4>
                            <p class="text-sm text-slate-700 leading-relaxed whitespace-pre-line">{{ $selectedReport->description }}</p>
                        </div>

                        {{-- Location --}}
                        <div>
                            <h4 class="text-xs font-semibold text-emerald-600 uppercase tracking-wide mb-2">Lokasi Terakhir</h4>
                            <div class="flex items-start gap-3 p-4 bg-gradient-to-r from-emerald-50 to-green-50 rounded-xl border border-emerald-100">
                                <div class="p-2.5 bg-gradient-to-br from-emerald-500 to-green-500 rounded-xl text-white flex-shrink-0 shadow-sm">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z"></path>
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 11a3 3 0 11-6 0 3 3 0 016 0z"></path>
                                    </svg>
                                </div>
                                <div class="min-w-0">
                                    <p class="text-sm font-semibold text-slate-800">{{ $selectedReport->last_seen_location }}</p>
                                    <p class="text-xs text-slate-500 mt-0.5">{{ $selectedReport->latitude }}, {{ $selectedReport->longitude }}</p>
                                </div>
                            </div>

                            @if($selectedReport->latitude && $selectedReport->longitude)
                            <a href="https://www.google.com/maps/search/?api=1&query={{ $selectedReport->latitude }},{{ $selectedReport->longitude }}" 
                               target="_blank"
                               class="mt-3 flex items-center justify-center gap-2 w-full px-4 py-3 bg-gradient-to-r from-emerald-500 to-green-500 hover:from-emerald-600 hover:to-green-600 text-white rounded-xl text-sm font-semibold transition-all shadow-sm shadow-emerald-200">
                                <svg class="w-4 h-4" fill="currentColor" viewBox="0 0 24 24">
                                    <path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5c-1.38 0-2.5-1.12-2.5-2.5s1.12-2.5 2.5-2.5 2.5 1.12 2.5 2.5-1.12 2.5-2.5 2.5z"/>
                                </svg>
                                Buka di Google Maps
                            </a>
                            @endif
                        </div>
                    </div>

                    {{-- Footer Actions --}}
                    @if($selectedReport->status === 'pending')
                    <div class="p-4 border-t border-slate-100 bg-gradient-to-r from-slate-50 to-white flex gap-3">
                        <button wire:click="updateStatus({{ $selectedReport->id }}, 'published')"
                                class="flex-1 px-4 py-3 bg-gradient-to-r from-emerald-500 to-green-500 hover:from-emerald-600 hover:to-green-600 text-white rounded-xl text-sm font-bold transition-all shadow-sm shadow-emerald-200">
                            Approve
                        </button>
                        <button wire:click="triggerReject({{ $selectedReport->id }})"
                                class="flex-1 px-4 py-3 bg-gradient-to-r from-rose-50 to-pink-50 border border-rose-200 text-rose-600 hover:from-rose-100 hover:to-pink-100 rounded-xl text-sm font-bold transition-all">
                            Reject
                        </button>
                    </div>
                    @endif
                </div>
            </div>
        </div>
    </div>
    @endif
</div>

<style>
    .scrollbar-hide::-webkit-scrollbar {
        display: none;
    }
    .scrollbar-hide {
        -ms-overflow-style: none;
        scrollbar-width: none;
    }
</style>
