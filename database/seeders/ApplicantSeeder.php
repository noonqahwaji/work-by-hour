<?php

namespace Database\Seeders;
use App\Models\Applicant;
use App\Models\Job;
use App\Models\User;
use Illuminate\Database\Seeder;

class ApplicantSeeder extends Seeder
{
    public function run()
    {
        $workers = User::where('user_type', 'worker')->get();
        $jobs = Job::all();

        foreach ($workers as $worker) {
            foreach ($jobs as $job) {
                Applicant::create([
                    'job_id' => $job->id,
                    'user_id' => $worker->id,
                    'status' => ['pending', 'shortlisted', 'hired'][rand(0, 2)],
                    'applied_at' => now()->subDays(rand(1, 10)),
                ]);
            }
        }
    }
}
