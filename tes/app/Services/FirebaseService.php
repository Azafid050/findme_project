<?php

namespace App\Services;

use Google\Client;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;

class FirebaseService
{
    /**
     * Mengambil Access Token dari Google Service Account
     */
    private function getAccessToken()
    {
        $path = storage_path('app/firebase/firebase-auth.json');
        
        if (!file_exists($path)) {
            \Log::error("Firebase Service Account file not found at: $path");
            return null;
        }

        $client = new Client();
        $client->setAuthConfig($path);
        $client->addScope('https://www.googleapis.com/auth/firebase.messaging');
        
        $token = $client->fetchAccessTokenWithAssertion();
        return $token['access_token'] ?? null;
    }

    /**
     * Mengirim Notifikasi Push via FCM V1
     */
    public function sendNotification($fcmToken, $title, $body, $data = [], $silent = false)
    {
        $accessToken = $this->getAccessToken();
        
        if (!$accessToken) {
            \Log::error("Failed to get Firebase Access Token");
            return false;
        }

        // Ambil Project ID dari file JSON secara otomatis
        $authData = json_decode(file_get_contents(storage_path('app/firebase/firebase-auth.json')), true);
        $projectId = $authData['project_id'];

        $url = "https://fcm.googleapis.com/v1/projects/{$projectId}/messages:send";

        $message = [
            'token' => $fcmToken,
            'data' => array_map('strval', $data), // Pastikan semua data adalah string
        ];

        if (!$silent) {
            $message['notification'] = [
                'title' => $title,
                'body' => $body,
            ];
            $message['android'] = [
                'priority' => 'high',
                'notification' => [
                    'sound' => 'default',
                    'channel_id' => 'findme_channel',
                ],
            ];
        } else {
            // Jika muted/silent, tambahkan flag silent pada data, set prioritas normal, dan jangan sertakan objek notification
            $message['data']['silent'] = 'true';
            $message['android'] = [
                'priority' => 'normal',
            ];
        }

        $payload = [
            'message' => $message,
        ];

        $response = Http::withToken($accessToken)
            ->post($url, $payload);

        if ($response->successful()) {
            \Log::info("FCM Notification sent successfully (silent: " . ($silent ? 'true' : 'false') . ") to: $fcmToken");
            return true;
        } else {
            \Log::error("FCM Notification failed: " . $response->body());
            return false;
        }
    }
}
