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
        Schema::create('chats', function (Blueprint $table) {
            $table->id();
            
            // Pengirim dan Penerima (keduanya merujuk ke tabel users)
            $table->foreignId('sender_id')->constrained('users')->onDelete('cascade');
            $table->foreignId('receiver_id')->constrained('users')->onDelete('cascade');
            
            // Relasi ke laporan yang sedang dibahas
            $table->foreignId('report_id')->constrained()->onDelete('cascade');
            $table->text('message')->nullable();
            $table->string('image_path')->nullable(); 
            $table->string('audio_path')->nullable(); // Added
            $table->string('type')->default('text'); // text, image, audio
            $table->boolean('is_read')->default(false);
            $table->timestamp('deleted_at_sender')->nullable(); // Soft Delete
            $table->timestamp('deleted_at_receiver')->nullable(); // Soft Delete
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('chats');
    }
};