<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('job_posts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->onDelete('cascade');
            $table->string('title');
            $table->text('description');
            $table->string('category');
            $table->string('job_type'); // full-time, part-time, contract
            $table->string('location');
            $table->decimal('salary_min', 10, 2)->nullable();
            $table->decimal('salary_max', 10, 2)->nullable();
            $table->string('salary_type')->default('monthly'); // hourly, daily, monthly
            $table->json('requirements')->nullable();
            $table->json('benefits')->nullable();
            $table->json('skills')->nullable();
            $table->string('status')->default('draft'); // draft, active, closed, expired
            $table->integer('views')->default(0);
            $table->date('deadline')->nullable();
            $table->integer('vacancies')->default(1);
            $table->integer('experience_required')->nullable();
            $table->string('education_level')->nullable();
            $table->boolean('is_remote')->default(false);
            $table->timestamps();
            $table->softDeletes();
            
            $table->index(['status', 'deadline']);
            $table->index('user_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('job_posts');
    }
};