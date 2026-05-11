@extends('layouts.admin')

@section('content')
<div class="container mx-auto pb-10 px-4">
    {{-- Header --}}
    <div class="mb-8">
        <h1 class="text-3xl font-extrabold text-slate-900 tracking-tight">Dashboard Statistik</h1>
        <p class="text-slate-500 font-medium">Pantau performa aplikasi FindMe secara real-time.</p>
    </div>

    <livewire:admin.dashboard-stats />
</div>
@endsection