<?php

namespace Database\Seeders;

use App\Models\Job;
use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class JobSeeder extends Seeder
{
    public function run(): void
    {
        $employer = User::where('user_type', 'employer')->first();

        if (!$employer) return;

        Job::create([
            'user_id' => $employer->id,
            'title' => 'Backend Laravel Developer',
            'description' => 'Build APIs and manage backend logic',
            'job_type' => 'full-time',
            'location' => 'Remote',
            'salary' => 3000,
            'status' => 'active',
        ]);

        Job::create([
            'user_id' => $employer->id,
            'title' => 'Flutter Developer',
            'description' => 'Build cross-platform mobile apps',
            'job_type' => 'contract',
            'location' => 'Onsite',
            'salary' => 2500,
            'status' => 'active',
        ]);
    }
}