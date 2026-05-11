<?php

namespace App\Livewire\Admin;

use App\Models\Report;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Livewire\Component;

class DashboardStats extends Component
{
    public array $stats = [];
    public array $chartTrend = [];
    public array $chartCategory = [];
    public array $chartSuccess = [];

    public function mount(): void
    {
        $this->loadData();
    }

    public function loadData(): void
    {
        $this->stats = [
            'total_reports'    => Report::count(),
            'pending_reports'  => Report::where('status', 'pending')->count(),
            'finished_reports' => Report::where('status', 'finished')->count(),
            'total_users'      => User::where('role', 'user')->count(),
            'total_admins'     => User::where('role', 'admin')->count(),
            'recent_reports'   => Report::with(['user' => function($q) {
                                    // DISESUAIKAN: Menggunakan 'avatar' bukan 'image'
                                    $q->select('id', 'name', 'avatar'); 
                                  }])
                                  ->latest()
                                  ->limit(5)
                                  ->get()
                                  ->toArray(),
        ];

        // Chart Trend
        $trendData = Report::selectRaw('MONTHNAME(created_at) as month, count(*) as total')
            ->where('created_at', '>=', now()->subMonths(6))
            ->groupBy(DB::raw('MONTH(created_at)'), 'month')
            ->orderBy(DB::raw('MONTH(created_at)'), 'asc')
            ->get();

        $this->chartTrend = [
            'labels' => $trendData->pluck('month')->toArray(),
            'data'   => $trendData->pluck('total')->toArray(),
        ];

        // Chart Category
        $categoryData = Report::join('categories', 'reports.category_id', '=', 'categories.id')
            ->selectRaw('categories.name, count(*) as total')
            ->groupBy('categories.name')
            ->get();

        $this->chartCategory = [
            'labels' => $categoryData->pluck('name')->toArray(),
            'data'   => $categoryData->pluck('total')->toArray(),
        ];

        // Chart Success Ratio
        $activeReports = Report::whereIn('status', ['pending', 'published'])->count();
        $this->chartSuccess = [
            'labels' => ['Selesai', 'Proses'],
            'data'   => [$this->stats['finished_reports'], $activeReports],
        ];
    }

    public function render()
    {
        return view('livewire.admin.dashboard-stats');
    }
}
