<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\Chat;
use Illuminate\Support\Facades\Storage;

class DeleteExpiredMessages extends Command
{
    /**
     * The name and signature of the console command.
     *
     * @var string
     */
    protected $signature = 'chats:delete-expired';

    /**
     * The console command description.
     *
     * @var string
     */
    protected $description = 'Permanently delete chat messages that have exceeded their disappearing message duration';

    /**
     * Execute the console command.
     */
    public function handle()
    {
        $this->info('Checking for expired disappearing messages...');

        $chats = Chat::where('disappearing_duration', '>', 0)->get();
        $deletedCount = 0;

        foreach ($chats as $chat) {
            $expirationTime = $chat->created_at->addHours($chat->disappearing_duration);
            if (now()->greaterThanOrEqualTo($expirationTime)) {
                // Hapus file fisik
                if ($chat->image_path) {
                    Storage::disk('public')->delete($chat->image_path);
                }
                if ($chat->audio_path) {
                    Storage::disk('public')->delete($chat->audio_path);
                }
                
                // Hapus baris dari database
                $chat->delete();
                $deletedCount++;
            }
        }

        $this->info("Successfully deleted {$deletedCount} expired message(s).");
    }
}
