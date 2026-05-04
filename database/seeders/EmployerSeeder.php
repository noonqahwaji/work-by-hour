<?php

namespace Database\Seeders;

use App\Models\User;
use App\Models\Employer;
use App\Models\JobPost;
use Illuminate\Database\Seeder;

class EmployerSeeder extends Seeder
{
    public function run(): void
    {
        // Create employer user
        $user = User::create([
            'name' => 'Ideal Cleaning Company',
            'email' => 'employer@idealcleaning.com',
            'password' => bcrypt('password123'),
            'role' => 'employer',
        ]);

        // Create employer profile
        $employer = Employer::create([
            'user_id' => $user->id,
            'company_name' => 'Ideal Cleaning Company',
            'company_description' => 'Professional cleaning services for homes and offices',
            'industry' => 'Cleaning Services',
            'employee_count' => 15,
            'location' => 'Riyadh, Saudi Arabia',
        ]);

        // Create sample job posts
        JobPost::factory(5)->create([
            'employer_id' => $employer->id,
        ]);
    }
}