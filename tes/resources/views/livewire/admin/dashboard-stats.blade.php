<div>
    {{-- Top Loading Bar Progress khusus Livewire --}}
    <style>
        .livewire-progress-bar {
            background: linear-gradient(90deg, #6366f1, #f59e0b, #10b981) !important;
            height: 3px;
        }
    </style>

    {{-- Stats Grid (5 Kolom Modern) --}}
    <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-5 mb-8">
        {{-- Total Laporan --}}
        <div class="bg-gradient-to-br from-indigo-500 to-blue-600 p-5 rounded-2xl shadow-lg shadow-indigo-200 flex items-center gap-4 group hover:shadow-xl hover:shadow-indigo-300 transition-all duration-300">
            <div class="w-12 h-12 bg-white/20 backdrop-blur-sm text-white rounded-xl flex items-center justify-center">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"></path></svg>
            </div>
            <div>
                <p class="text-xs font-semibold text-indigo-100 uppercase tracking-wider">Total Laporan</p>
                <h3 class="text-2xl font-black text-white">{{ number_format($stats['total_reports']) }}</h3>
            </div>
        </div>

        {{-- Menunggu (Pending) --}}
        <div class="bg-gradient-to-br from-amber-400 to-orange-500 p-5 rounded-2xl shadow-lg shadow-amber-200 flex items-center gap-4 group hover:shadow-xl hover:shadow-amber-300 transition-all duration-300">
            <div class="w-12 h-12 bg-white/20 backdrop-blur-sm text-white rounded-xl flex items-center justify-center relative">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"></path></svg>
                @if($stats['pending_reports'] > 0)
                <span class="absolute -top-1 -right-1 w-3 h-3 bg-white rounded-full animate-ping"></span>
                <span class="absolute -top-1 -right-1 w-3 h-3 bg-white rounded-full"></span>
                @endif
            </div>
            <div>
                <p class="text-xs font-semibold text-amber-100 uppercase tracking-wider">Menunggu</p>
                <h3 class="text-2xl font-black text-white">{{ number_format($stats['pending_reports']) }}</h3>
            </div>
        </div>

        {{-- Selesai (Finished) --}}
        <div class="bg-gradient-to-br from-emerald-500 to-green-600 p-5 rounded-2xl shadow-lg shadow-emerald-200 flex items-center gap-4 group hover:shadow-xl hover:shadow-emerald-300 transition-all duration-300">
            <div class="w-12 h-12 bg-white/20 backdrop-blur-sm text-white rounded-xl flex items-center justify-center">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path></svg>
            </div>
            <div>
                <p class="text-xs font-semibold text-emerald-100 uppercase tracking-wider">Selesai</p>
                <h3 class="text-2xl font-black text-white">{{ number_format($stats['finished_reports']) }}</h3>
            </div>
        </div>

        {{-- Total Users --}}
        <div class="bg-gradient-to-br from-violet-500 to-purple-600 p-5 rounded-2xl shadow-lg shadow-violet-200 flex items-center gap-4 group hover:shadow-xl hover:shadow-violet-300 transition-all duration-300">
            <div class="w-12 h-12 bg-white/20 backdrop-blur-sm text-white rounded-xl flex items-center justify-center">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z"></path></svg>
            </div>
            <div>
                <p class="text-xs font-semibold text-violet-100 uppercase tracking-wider">Total User</p>
                <h3 class="text-2xl font-black text-white">{{ number_format($stats['total_users']) }}</h3>
            </div>
        </div>

        {{-- Total Admins --}}
        <div class="bg-gradient-to-br from-rose-500 to-pink-600 p-5 rounded-2xl shadow-lg shadow-rose-200 flex items-center gap-4 group hover:shadow-xl hover:shadow-rose-300 transition-all duration-300">
            <div class="w-12 h-12 bg-white/20 backdrop-blur-sm text-white rounded-xl flex items-center justify-center">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z"></path></svg>
            </div>
            <div>
                <p class="text-xs font-semibold text-rose-100 uppercase tracking-wider">Admin</p>
                <h3 class="text-2xl font-black text-white">{{ number_format($stats['total_admins']) }}</h3>
            </div>
        </div>
    </div>

    {{-- Charts Section --}}
    <div class="grid grid-cols-1 lg:grid-cols-3 gap-6 mb-8">
        {{-- Trend Chart --}}
        <div class="lg:col-span-2 bg-white p-6 rounded-2xl shadow-sm border border-slate-100 hover:shadow-md transition-shadow" wire:ignore>
            <div class="flex items-center justify-between mb-6">
                <h3 class="font-bold text-slate-800 flex items-center gap-3">
                    <span class="w-10 h-10 bg-gradient-to-br from-indigo-500 to-blue-500 rounded-xl flex items-center justify-center">
                        <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 12l3-3 3 3 4-4M8 21l4-4 4 4M3 4h18M4 4h16v12a1 1 0 01-1 1H5a1 1 0 01-1-1V4z"></path></svg>
                    </span>
                    Tren Laporan 6 Bulan
                </h3>
                <span class="px-3 py-1.5 bg-indigo-50 text-indigo-600 text-xs font-semibold rounded-lg">Area Chart</span>
            </div>
            <div id="chartTrend"></div>
        </div>

        {{-- Success Chart --}}
        <div class="bg-white p-6 rounded-2xl shadow-sm border border-slate-100 hover:shadow-md transition-shadow" wire:ignore>
            <div class="flex items-center justify-between mb-6">
                <h3 class="font-bold text-slate-800 flex items-center gap-3">
                    <span class="w-10 h-10 bg-gradient-to-br from-emerald-500 to-green-500 rounded-xl flex items-center justify-center">
                        <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path></svg>
                    </span>
                    Rasio Keberhasilan
                </h3>
            </div>
            <div id="chartSuccess"></div>
        </div>

        {{-- Category Chart --}}
        <div class="lg:col-span-3 bg-white p-6 rounded-2xl shadow-sm border border-slate-100 hover:shadow-md transition-shadow" wire:ignore>
            <div class="flex items-center justify-between mb-6">
                <h3 class="font-bold text-slate-800 flex items-center gap-3">
                    <span class="w-10 h-10 bg-gradient-to-br from-violet-500 to-purple-500 rounded-xl flex items-center justify-center">
                        <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 10h16M4 14h16M4 18h16"></path></svg>
                    </span>
                    Distribusi Kategori
                </h3>
                <span class="px-3 py-1.5 bg-violet-50 text-violet-600 text-xs font-semibold rounded-lg">Bar Chart</span>
            </div>
            <div id="chartCategory"></div>
        </div>
    </div>

    {{-- Recent Table --}}
    <div class="bg-white rounded-2xl shadow-sm border border-slate-100 overflow-hidden">
        <div class="p-5 border-b border-slate-100 flex justify-between items-center bg-gradient-to-r from-slate-50 to-white">
            <h3 class="font-bold text-slate-800 flex items-center gap-3">
                <span class="w-10 h-10 bg-gradient-to-br from-amber-400 to-orange-500 rounded-xl flex items-center justify-center">
                    <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"></path></svg>
                </span>
                Aktivitas Terbaru
            </h3>
            <a href="{{ route('admin.reports.index') }}" wire:navigate class="px-4 py-2 bg-gradient-to-r from-indigo-500 to-blue-500 text-white text-sm font-semibold rounded-xl hover:from-indigo-600 hover:to-blue-600 transition-all shadow-sm shadow-indigo-200 flex items-center gap-2">
                Lihat Semua
                <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 7l5 5m0 0l-5 5m5-5H6"></path></svg>
            </a>
        </div>
        <div class="overflow-x-auto">
            <table class="w-full text-left">
                <thead class="bg-gradient-to-r from-indigo-50 via-amber-50 to-emerald-50">
                    <tr>
                        <th class="px-6 py-4 text-xs font-bold text-indigo-600 uppercase tracking-wider">Judul Laporan</th>
                        <th class="px-6 py-4 text-xs font-bold text-amber-600 uppercase tracking-wider">Pelapor</th>
                        <th class="px-6 py-4 text-xs font-bold text-emerald-600 uppercase tracking-wider">Status</th>
                        <th class="px-6 py-4 text-xs font-bold text-slate-500 uppercase tracking-wider text-right">Waktu</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-slate-100">
                    @forelse($stats['recent_reports'] as $report)
                    <tr class="hover:bg-slate-50/70 transition-colors">
                        <td class="px-6 py-4">
                            <span class="font-semibold text-slate-800">{{ $report['title'] }}</span>
                        </td>
                        <td class="px-6 py-4">
                            <div class="flex items-center gap-3">
                                <div class="w-9 h-9 rounded-xl overflow-hidden bg-gradient-to-br from-indigo-500 to-blue-500 flex items-center justify-center border-2 border-white shadow-sm shrink-0">
                                    @if(isset($report['user']['avatar']) && $report['user']['avatar'])
                                        @if(str_starts_with($report['user']['avatar'], 'http://') || str_starts_with($report['user']['avatar'], 'https://'))
                                            {{-- Jika dari Google Login --}}
                                            <img src="{{ $report['user']['avatar'] }}" 
                                                 alt="{{ $report['user']['name'] }}" 
                                                 class="w-full h-full object-cover">
                                        @else
                                            {{-- Jika dari Storage Lokal --}}
                                            <img src="{{ asset('storage/' . $report['user']['avatar']) }}" 
                                                 alt="{{ $report['user']['name'] }}" 
                                                 class="w-full h-full object-cover">
                                        @endif
                                    @else
                                        {{-- Fallback Inisial Nama --}}
                                        <span class="text-white text-xs font-bold uppercase">
                                            {{ substr($report['user']['name'] ?? 'A', 0, 1) }}
                                        </span>
                                    @endif
                                </div>
                                <span class="text-sm text-slate-600 font-medium">{{ $report['user']['name'] ?? 'Anonim' }}</span>
                            </div>
                        </td>
                        <td class="px-6 py-4">
                            @php
                                $statusConfig = [
                                    'pending'   => ['bg' => 'from-amber-50 to-orange-50', 'text' => 'text-amber-700', 'border' => 'border-amber-200', 'label' => 'Menunggu'],
                                    'published' => ['bg' => 'from-emerald-50 to-green-50', 'text' => 'text-emerald-700', 'border' => 'border-emerald-200', 'label' => 'Dipublikasi'],
                                    'finished'  => ['bg' => 'from-indigo-50 to-blue-50', 'text' => 'text-indigo-700', 'border' => 'border-indigo-200', 'label' => 'Selesai'],
                                    'rejected'  => ['bg' => 'from-rose-50 to-pink-50', 'text' => 'text-rose-700', 'border' => 'border-rose-200', 'label' => 'Ditolak'],
                                ];
                                $config = $statusConfig[$report['status']] ?? ['bg' => 'from-slate-50 to-slate-100', 'text' => 'text-slate-700', 'border' => 'border-slate-200', 'label' => $report['status']];
                            @endphp
                            <span class="inline-flex px-3 py-1.5 rounded-lg text-xs font-semibold bg-gradient-to-r {{ $config['bg'] }} {{ $config['text'] }} border {{ $config['border'] }}">
                                {{ $config['label'] }}
                            </span>
                        </td>
                        <td class="px-6 py-4 text-right">
                            <span class="text-xs text-slate-400 font-medium">{{ \Carbon\Carbon::parse($report['created_at'])->diffForHumans() }}</span>
                        </td>
                    </tr>
                    @empty
                    <tr>
                        <td colspan="4" class="px-6 py-16 text-center">
                            <div class="flex flex-col items-center">
                                <div class="w-16 h-16 bg-gradient-to-br from-indigo-100 via-amber-50 to-emerald-100 rounded-2xl flex items-center justify-center mb-4">
                                    <svg class="w-8 h-8 text-indigo-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
                                    </svg>
                                </div>
                                <p class="text-slate-700 font-semibold">Belum ada laporan</p>
                                <p class="text-slate-400 text-sm mt-1">Data aktivitas akan muncul di sini</p>
                            </div>
                        </td>
                    </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
</div>

@script
<script>
    let charts = {};

    const renderCharts = () => {
        // Hancurkan instance chart lama agar tidak bertumpuk/menduplikasi memori saat SPA navigasi
        Object.values(charts).forEach(chart => {
            if (chart && typeof chart.destroy === 'function') {
                chart.destroy();
            }
        });
        charts = {};

        const commonOptions = {
            chart: { 
                toolbar: { show: false }, 
                zoom: { enabled: false }, 
                fontFamily: 'Plus Jakarta Sans, sans-serif',
                animations: { enabled: true, easing: 'easeinout', speed: 800 }
            },
            dataLabels: { enabled: false },
            stroke: { width: 3, curve: 'smooth' }
        };

        // 1. Trend Chart (Area)
        const trendEl = document.querySelector('#chartTrend');
        if (trendEl) {
            charts.trend = new ApexCharts(trendEl, {
                ...commonOptions,
                series: [{ name: 'Laporan', data: @json($chartTrend['data']) }],
                chart: { ...commonOptions.chart, type: 'area', height: 300 },
                colors: ['#6366f1'],
                fill: { type: 'gradient', gradient: { shadeIntensity: 1, opacityFrom: 0.5, opacityTo: 0.05, stops: [0, 90, 100] } },
                xaxis: { categories: @json($chartTrend['labels']), labels: { style: { colors: '#64748b', fontWeight: 500 } } },
                yaxis: { labels: { style: { colors: '#64748b', fontWeight: 500 } } },
                grid: { borderColor: '#e2e8f0', strokeDashArray: 4 }
            });
            charts.trend.render();
        }

        // 2. Success Chart (Donut)
        const successEl = document.querySelector('#chartSuccess');
        if (successEl) {
            charts.success = new ApexCharts(successEl, {
                series: @json($chartSuccess['data']),
                chart: { type: 'donut', height: 280 },
                labels: @json($chartSuccess['labels']),
                colors: ['#10b981', '#f43f5e'],
                plotOptions: { 
                    pie: { 
                        donut: { 
                            size: '70%',
                            labels: {
                                show: true,
                                total: {
                                    show: true,
                                    label: 'Total',
                                    fontWeight: 600,
                                    color: '#334155'
                                }
                            }
                        } 
                    } 
                },
                legend: { position: 'bottom', fontWeight: 500 },
                stroke: { width: 0 }
            });
            charts.success.render();
        }

        // 3. Category Chart (Bar Horizontal)
        const catEl = document.querySelector('#chartCategory');
        if (catEl) {
            charts.category = new ApexCharts(catEl, {
                series: [{ name: 'Jumlah', data: @json($chartCategory['data']) }],
                chart: { type: 'bar', height: 320, toolbar: { show: false } },
                plotOptions: { 
                    bar: { 
                        borderRadius: 8, 
                        horizontal: true, 
                        barHeight: '65%',
                        distributed: true
                    } 
                },
                colors: ['#6366f1', '#f59e0b', '#10b981', '#8b5cf6', '#f43f5e', '#06b6d4'],
                xaxis: { 
                    categories: @json($chartCategory['labels']),
                    labels: { style: { colors: '#64748b', fontWeight: 500 } }
                },
                yaxis: { labels: { style: { colors: '#334155', fontWeight: 600 } } },
                grid: { borderColor: '#e2e8f0', strokeDashArray: 4 },
                legend: { show: false },
                dataLabels: {
                    enabled: true,
                    style: { colors: ['#fff'], fontWeight: 600 }
                }
            });
            charts.category.render();
        }
    };

    // Integrasi dengan Wire Navigate agar chart ke-render ulang pas pindah halaman
    document.addEventListener('livewire:navigated', () => {
        setTimeout(renderCharts, 150); 
    });

    renderCharts();
</script>
@endscript