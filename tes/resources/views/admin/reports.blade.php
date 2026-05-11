@extends('layouts.admin')

@section('content')
<div class="container mx-auto pb-10 px-4">
    {{-- Header --}}
    <div class="flex justify-between items-center mb-8">
        <div>
            <h1 class="text-3xl font-extrabold text-slate-900 tracking-tight">Moderasi Laporan</h1>
            <p class="text-slate-500 font-medium">Kelola dan validasi laporan dari pengguna aplikasi FindMe.</p>
        </div>
    </div>

    <livewire:admin.report-table />
</div>
@endsection