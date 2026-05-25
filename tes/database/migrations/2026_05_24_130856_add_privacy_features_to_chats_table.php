<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('chats', function (Blueprint $table) {
            // 1. Chat Vaults (Menandai apakah chat ini dikunci/disembunyikan)
            $table->boolean('is_vaulted')->default(false);
            $table->string('vault_pin')->nullable(); // Jika butuh PIN custom per chat

            // 2. Silent Notifications (Menandai apakah chat dibisukan)
            $table->boolean('is_muted')->default(false);

            // 3. Disappearing Messages (Menyimpan durasi masa aktif pesan dalam hitungan jam/hari)
            $table->integer('disappearing_duration')->default(0); 

            // 4. Message Deletion (Menandai apakah pesan dihapus/unsend)
            $table->boolean('is_deleted')->default(false);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('chats', function (Blueprint $table) {
            $table->dropColumn(['is_vaulted', 'vault_pin', 'is_muted', 'disappearing_duration', 'is_deleted']);
        });
    }
};
