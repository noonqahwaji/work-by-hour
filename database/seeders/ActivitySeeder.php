<?php

namespace Database\Seeders;

use App\Models\Activity;
use App\Models\User;
use Illuminate\Database\Seeder;

class ActivitySeeder extends Seeder
{
    public function run()
    {
        $employer = User::where('user_type', 'employer')->first();

        Activity::create([
            'user_id' => $employer->id,
            'type' => 'job_posted',
            'title' => 'New job posted: Backend Laravel Developer',
            'description' => 'You have successfully posted a new job.',
        ]);

        Activity::create([
            'user_id' => $employer->id,
            'type' => 'application_received',
            'title' => 'New application received',
            'description' => 'A new worker applied to your job.',
        ]);
    }
}
