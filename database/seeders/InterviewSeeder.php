<?php

namespace Database\Seeders;

use App\Models\Interview;
use App\Models\Applicant;
use Illuminate\Database\Seeder;

class InterviewSeeder extends Seeder
{
    public function run(): void
    {
        $applicants = Applicant::inRandomOrder()->take(5)->get();

        foreach ($applicants as $applicant) {
            Interview::create([
                'applicant_id' => $applicant->id,
                'type' => 'video',
                'scheduled_at' => now()->addDays(rand(1, 5)),
                'status' => 'scheduled',
                'duration_minutes' => 30,
            ]);
        }
    }
}
