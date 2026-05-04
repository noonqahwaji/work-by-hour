// database/migrations/2024_01_01_000002_create_jobs_table.php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up()
    {
        Schema::create('jobs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->onDelete('cascade');
            $table->string('title');
            $table->text('description');
            $table->string('job_type'); // full-time, part-time, contract, etc.
            $table->string('location');
            $table->decimal('salary', 10, 2)->nullable();
            $table->string('experience_level')->nullable(); // entry, mid, senior
            $table->json('requirements')->nullable();
            $table->json('benefits')->nullable();
            $table->string('status')->default('active'); // active, closed, draft
            $table->integer('applicants_count')->default(0);
            $table->integer('hired_count')->default(0);
            $table->timestamp('published_at')->nullable();
            $table->timestamp('closed_at')->nullable();
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('jobs');
    }
};