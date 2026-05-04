<?php

namespace Database\Factories;

use App\Models\Employer;
use App\Models\JobPost;
use Illuminate\Database\Eloquent\Factories\Factory;

class JobPostFactory extends Factory
{
    protected $model = JobPost::class;

    public function definition()
    {
        return [
            'employer_id' => Employer::factory(),
            'title' => $this->faker->jobTitle(),
            'description' => $this->faker->paragraphs(3, true),
            'category' => $this->faker->randomElement(['Cleaning', 'Delivery', 'Construction', 'Retail', 'Hospitality']),
            'job_type' => $this->faker->randomElement(['full-time', 'part-time', 'contract']),
            'location' => $this->faker->city(),
            'salary_min' => $this->faker->numberBetween(1000, 3000),
            'salary_max' => $this->faker->numberBetween(3000, 8000),
            'salary_type' => 'monthly',
            'requirements' => ['Experience', 'Valid ID', 'References'],
            'benefits' => ['Flexible hours', 'Training provided', 'Bonus pay'],
            'skills' => ['Communication', 'Teamwork', 'Time management'],
            'status' => $this->faker->randomElement(['draft', 'active', 'closed']),
            'views' => $this->faker->numberBetween(0, 1000),
            'deadline' => $this->faker->dateTimeBetween('+1 week', '+1 month'),
            'vacancies' => $this->faker->numberBetween(1, 5),
            'experience_required' => $this->faker->numberBetween(0, 5),
            'education_level' => $this->faker->randomElement(['High School', 'Diploma', 'Bachelor', 'Master']),
            'is_remote' => $this->faker->boolean(30),
        ];
    }
}