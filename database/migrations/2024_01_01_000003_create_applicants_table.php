// database/migrations/2024_01_01_000003_create_applicants_table.php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up()
    {
        Schema::create('applicants', function (Blueprint $table) {
            $table->id();
            $table->foreignId('job_id')->constrained()->onDelete('cascade');
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->string('status')->default('pending'); // pending, reviewed, shortlisted, rejected
            $table->text('cover_letter')->nullable();
            $table->json('answers')->nullable(); // answers to screening questions
            $table->timestamp('applied_at');
            $table->timestamp('reviewed_at')->nullable();
            $table->timestamps();
            
            $table->unique(['job_id', 'user_id']);
        });
    }

    public function down()
    {
        Schema::dropIfExists('applicants');
    }
};