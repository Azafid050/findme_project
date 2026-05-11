@extends('layouts.admin')

@section('content')
<div class="container mx-auto pb-10 px-4">
    {{-- Header --}}
    <div class="flex flex-col md:flex-row justify-between items-center mb-8 gap-4">
        <div>
            <h1 class="text-3xl font-extrabold text-slate-900 tracking-tight">Manajemen User</h1>
            <p class="text-slate-500 font-medium">Kelola hak akses dan status pengguna FindMe.</p>
        </div>
    </div>

    <livewire:admin.user-table />
</div>
@endsection