<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\User;
use App\Models\NotificationPreference;

class NotificationPreferencesSeeder extends Seeder
{
    public function run()
    {
        $users = User::whereHas('employerProfile')->get();
        
        $notificationTypes = [
            'new_applicant',
            'interview_scheduled',
            'interview_reminder',
            'job_status_change',
            'message_received',
            'application_status',
        ];
        
        foreach ($users as $user) {
            foreach ($notificationTypes as $type) {
                NotificationPreference::create([
                    'user_id' => $user->id,
                    'type' => $type,
                    'email' => true,
                    'push' => true,
                    'in_app' => true,
                ]);
            }
        }
    }
}