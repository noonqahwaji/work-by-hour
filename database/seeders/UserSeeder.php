<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    public function run()
    {
        // Employer
        User::create([
            'name' => 'Acme Corp',
            'email' => 'employer@test.com',
            'password' => Hash::make('password'),
            'user_type' => 'employer',
            'terms_accepted' => true,
        ]);

        // Workers
        User::factory()->count(5)->create([
            'user_type' => 'worker'
        ]);
    }
}
