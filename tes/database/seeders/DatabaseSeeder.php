<?php

namespace Database\Seeders;

use App\Models\User;
use App\Models\Category;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // 1. Buat User Admin (Biar bisa login Web Admin)
        User::updateOrCreate(
            ['email' => 'admin@findme.com'],
            [
                'name' => 'Admin FindMe',
                'slug' => Str::slug('Admin FindMe'),
                'password' => Hash::make('passwordadmin123'),
                'phone_number' => '081122334455',
                'role' => 'admin',
            ]
        );

        // 2. Data Kategori: Barang, Orang, Hewan
        $categories = [
            ['name' => 'Barang', 'slug' => 'barang', 'icon_path' => 'https://img.icons8.com/fluency/96/box.png'],
            ['name' => 'Orang', 'slug' => 'orang', 'icon_path' => 'https://img.icons8.com/fluency/96/user-male-circle.png'],
            ['name' => 'Hewan', 'slug' => 'hewan', 'icon_path' => 'https://img.icons8.com/fluency/96/dog.png'],
        ];

        foreach ($categories as $cat) {
            Category::updateOrCreate(
                ['slug' => $cat['slug']],
                [
                    'name' => $cat['name'],
                    'icon_path' => $cat['icon_path']
                ]
            );
        }
    }
}
